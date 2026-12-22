#!/usr/bin/env python3
"""study-notes 外部图片本地化（第一档：现存外部图片，不含搬运合集）。

在 Gitee 本地仓库根目录运行（Windows / macOS / Linux 均可，Python 3.8+）：
    python study-notes-localize-images.py --dry-run   # 只统计，不下载不修改
    python study-notes-localize-images.py --limit 20  # 先试跑 20 张验证效果
    python study-notes-localize-images.py             # 全量

行为：
- 扫描所有 .md 里的外部图片（Markdown 图片 + <img src>），下载到 Typora-Images/external/
- 文件名 = URL 的 sha1 前 16 位 + 扩展名（.awebp 改 .webp），天然去重、不重名
- 下载成功的才把笔记里的链接改成相对路径；失败的保留原链接，清单写入 image-localize-failures.md
- 断点续传：已下载的图片和映射表 Typora-Images/external/map.json 会跳过，重复运行安全
- 排除 pdai.tech / zh-hans.react.dev / donnemartin 合集图片（第二档，不本地化）
改完 git diff 检查后提交推送 Gitee，GitHub 自动同步。
"""
import argparse, concurrent.futures, hashlib, json, os, pathlib, re, ssl, sys
import urllib.parse, urllib.request

ROOT = pathlib.Path.cwd()
assert (ROOT / "_sidebar.md").exists(), "请在 study-notes 仓库根目录运行"
IMG_DIR = ROOT / "Typora-Images" / "external"
MAP_FILE = IMG_DIR / "map.json"
FAIL_FILE = ROOT / "image-localize-failures.md"
EXCLUDE_HOSTS = {"pdai.tech", "zh-hans.react.dev"}
EXCLUDE_SUBSTR = ("donnemartin/system-design-primer",)
UA = ("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
      "(KHTML, like Gecko) Chrome/120.0 Safari/537.36")
IMG_RE = re.compile(r'!\[[^\]]*\]\(\s*(<https?://[^>]+>|https?://[^)\s]+)')
HTML_RE = re.compile(r'<img[^>]+src=["\'](https?://[^"\']+)["\']', re.I)
MAGIC = [(b"\x89PNG", ".png"), (b"\xff\xd8\xff", ".jpg"), (b"GIF8", ".gif"),
         (b"RIFF", ".webp"), (b"<svg", ".svg"), (b"<?xml", ".svg")]

def scan():
    refs = {}  # url -> set(md files)
    for p in ROOT.rglob("*.md"):
        if ".git" in p.parts:
            continue
        text = p.read_text(encoding="utf-8", errors="ignore")
        text = re.sub(r"```.*?```", "", text, flags=re.S)
        for regex in (IMG_RE, HTML_RE):
            for m in regex.finditer(text):
                url = m.group(1).strip("<>")
                if urllib.parse.urlparse(url).netloc in EXCLUDE_HOSTS:
                    continue
                if any(s in url for s in EXCLUDE_SUBSTR):
                    continue
                refs.setdefault(url, set()).add(p.relative_to(ROOT).as_posix())
    return refs

def ext_for(url, data=b"", ctype=""):
    path = urllib.parse.urlparse(url).path
    ext = os.path.splitext(path)[1].lower()
    ext = re.sub(r"[^.a-z0-9]", "", ext)
    if ext == ".awebp":
        ext = ".webp"
    if ext in (".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg", ".bmp"):
        return ".jpg" if ext == ".jpeg" else ext
    for magic, e in MAGIC:
        if data.startswith(magic):
            return e
    if "png" in ctype: return ".png"
    if "jpeg" in ctype or "jpg" in ctype: return ".jpg"
    if "gif" in ctype: return ".gif"
    if "webp" in ctype: return ".webp"
    if "svg" in ctype: return ".svg"
    return ".png"

def download(url):
    host = urllib.parse.urlparse(url).netloc
    referer = f"https://{host}/"
    if "csdnimg" in host: referer = "https://blog.csdn.net/"
    if "hdslb" in host: referer = "https://www.bilibili.com/"
    if "zhimg" in host: referer = "https://www.zhihu.com/"
    if "cnblogs" in host: referer = "https://www.cnblogs.com/"
    if "alicdn" in host: referer = "https://www.yuque.com/"
    if "360doc" in host: referer = "https://www.360doc.com/"
    # URL 里有中文等非 ASCII 字符时先编码
    quoted = urllib.parse.quote(url, safe=":/?#[]@!$&'()*+,;=~%")
    # 多策略重试：(地址, Referer, 是否跳过证书校验)
    strategies = [
        (quoted, referer, False),
        (quoted, "", False),                 # 无 Referer（部分防盗链吃这套）
        (quoted, referer, True),             # 证书过期站点（如 sike.skjava.com）
    ]
    if quoted.startswith("http://"):
        strategies.append(("https://" + quoted[7:], referer, True))
        strategies.append(("https://" + quoted[7:], "", True))
    last = ""
    for addr, ref, insecure in strategies:
        try:
            headers = {"User-Agent": UA, "Accept": "image/avif,image/webp,image/*,*/*;q=0.8"}
            if ref:
                headers["Referer"] = ref
            req = urllib.request.Request(addr, headers=headers)
            ctx = ssl._create_unverified_context() if insecure else ssl.create_default_context()
            with urllib.request.urlopen(req, timeout=25, context=ctx) as r:
                ctype = r.headers.get("Content-Type", "")
                try:
                    data = r.read()
                except Exception as e:  # IncompleteRead 等：拿到大半且是图片就收下
                    data = getattr(e, "partial", b"") or b""
                    if len(data) < 10240:
                        raise
            if len(data) < 100:
                raise ValueError(f"文件过小({len(data)}B)，疑似拦截页")
            if "text/html" in ctype:
                raise ValueError("返回的是网页而非图片，疑似防盗链拦截")
            name = hashlib.sha1(url.encode()).hexdigest()[:16] + ext_for(url, data, ctype)
            (IMG_DIR / name).write_bytes(data)
            return url, name, ""
        except Exception as e:
            last = f"{type(e).__name__}: {e}"[:150]
            if "404" in last or "410" in last:
                break  # 真失效，不再重试
    return url, "", last

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args()

    refs = scan()
    urls = sorted(refs)
    print(f"外部图片: {len(urls)} 张（去重），涉及 {len(set().union(*refs.values())) if refs else 0} 篇笔记")
    if args.dry_run:
        import collections
        for host, n in collections.Counter(urllib.parse.urlparse(u).netloc for u in urls).most_common(15):
            print(f"  {n:5d}  {host}")
        return

    IMG_DIR.mkdir(parents=True, exist_ok=True)
    mapping = json.loads(MAP_FILE.read_text(encoding="utf-8")) if MAP_FILE.exists() else {}
    todo = [u for u in urls if u not in mapping or not (IMG_DIR / mapping[u]).exists()]
    # 自己的图床优先下载，试跑和中断时先保住大头
    todo.sort(key=lambda u: (0 if "gitee.com" in u else 1, u))
    skipped = len(urls) - len(todo)
    if args.limit:
        todo = todo[:args.limit]
    print(f"已本地化跳过 {skipped} 张，本次下载 {len(todo)} 张...")

    failures = {}
    done = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
        for url, name, err in ex.map(download, todo):
            done += 1
            if name:
                mapping[url] = name
            else:
                failures[url] = err
            if done % 100 == 0:
                print(f"  {done}/{len(todo)}")
                MAP_FILE.write_text(json.dumps(mapping, ensure_ascii=False, indent=1), encoding="utf-8")
    MAP_FILE.write_text(json.dumps(mapping, ensure_ascii=False, indent=1), encoding="utf-8")

    # 改写链接：只改下载成功的
    changed_files = changed_refs = 0
    by_file = {}
    for url, files in refs.items():
        if url in mapping:
            for f in files:
                by_file.setdefault(f, []).append(url)
    for rel, file_urls in by_file.items():
        p = ROOT / rel
        text = p.read_text(encoding="utf-8", errors="ignore")
        orig = text
        for url in file_urls:
            target = IMG_DIR / mapping[url]
            rel_path = os.path.relpath(target, p.parent).replace(os.sep, "/")
            n = text.count(url)
            if n:
                text = text.replace(url, rel_path)
                changed_refs += n
        if text != orig:
            p.write_text(text, encoding="utf-8")
            changed_files += 1

    if failures:
        lines = ["# 图片本地化失败清单（保留原外链，可稍后重跑脚本重试）", ""]
        for url, err in sorted(failures.items()):
            lines.append(f"- {url}\n  - 原因：{err}")
            for f in sorted(refs[url]):
                lines.append(f"  - 出处：`{f}`")
        FAIL_FILE.write_text("\n".join(lines), encoding="utf-8")

    total_mb = sum((IMG_DIR / n).stat().st_size for n in set(mapping.values())
                   if (IMG_DIR / n).exists()) / 1e6
    print(f"完成：成功 {len(todo) - len(failures)}，失败 {len(failures)}"
          f"（清单见 image-localize-failures.md）" if failures else
          f"完成：成功 {len(todo)}，失败 0")
    print(f"改写 {changed_refs} 处引用 / {changed_files} 篇笔记；本地图片共 {total_mb:.0f} MB")
    print("下一步：git status 检查，抽查几篇笔记图片显示，提交推送 Gitee。")

if __name__ == "__main__":
    sys.exit(main())
