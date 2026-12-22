我看了你上传的 PCAP，而且这段抓包非常有价值。**结论先说：Portal 本身是正常工作的，手机也确实发起了 Captive Portal 检测；问题更像是 Android/Vivo 的网络检测最终把网络判定成了“可用”，所以没有进入系统 Portal 登录弹窗。**

### 1. 你贴出的这段确实是 Portal 劫持

IP 层：

```text
源：10.215.173.1
目的：220.181.159.123:80
```

TCP Payload：

```http
HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 418
```

然后返回：

```html
<TITLE> Web Authentication Redirect</TITLE>
```

并且：

```html
<META http-equiv="refresh"
 content="1; URL=http://10.18.12.230/portal?...">
```

这里已经可以确认：

**未认证用户访问普通 HTTP 网站时，被 AC/Portal 网关劫持，并返回 Portal 地址。**

Portal 参数也很完整：

```text
wlanacip=10.18.254.8
ssid=skylark_portal
wlanuserip=10.18.20.3
wlanusermac=5260e4267b96
sysname=skylark_AC
```

所以单从 Portal 重定向机制来看，没有明显异常。

------

## 2. 更关键的是：手机确实进行了 Captive Portal 检测

我进一步看了你整个 pcap，发现非常关键的一条：

```http
GET /generate_204_ecbfd04b-95d6-41a0-b2b7-ce5e975b4656 HTTP/1.1
Host: connectivitycheck.vivo.com.cn
User-Agent: Dalvik/2.1.0 (Linux; U; Android 16; ...)
```

也就是说，这不是普通 App 流量。

这是 **Vivo/Android 的网络连通性检测**。

而这个请求第一次被 Portal 拦截后返回：

```http
HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 418
```

以及：

```html
Web Authentication Redirect
```

所以：

> **手机已经“看见”Portal了。**

这点非常重要。

------

# 3. 但是后面出现了一个非常关键的异常

同一个检测 URL：

```text
/generate_204_ecbfd04b-95d6-41a0-b2b7-ce5e975b4656
```

前面连续几次得到的是：

```text
HTTP/1.1 200 OK
```

Portal HTML。

但是后面出现了一次：

```http
HTTP/1.1 204 No Content
Server: Tengine
...
```

也就是说：

### 前面

```text
手机
 ↓
connectivitycheck.vivo.com.cn
 ↓
Portal
 ↓
HTTP 200 + Portal HTML
```

### 后面

```text
手机
 ↓
connectivitycheck.vivo.com.cn
 ↓
HTTP 204 No Content
```

而 **204 No Content 正是 Android 网络连通性检测非常重要的“网络正常”信号。**

这很可能就是为什么你看到：

> Portal 页面存在，但是手机没有弹出认证页面。

------

# 4. 我认为最值得怀疑的是“Portal 劫持不是持续一致的”

你的抓包表现实际上是：

```text
第一次检测       → 200 Portal
第二次检测       → 200 Portal
第三次检测       → 200 Portal
第四次检测       → 204 正常网络
```

这就比较危险了。

对于 Android 来说，它可能经历类似：

```text
检测网络
   ↓
发现不是 204
   ↓
认为可能存在 Captive Portal
   ↓
再次检测
   ↓
得到 204
   ↓
认为网络已经正常
   ↓
不启动 CaptivePortalLogin
```

具体到 Vivo 的 Android 16，还存在 OEM 对 AOSP Captive Portal 检测逻辑进行修改的可能，所以不能简单认为“出现 HTTP 200 HTML 就一定弹窗”。

------

# 5. 还有一个非常有意思的证据：VivoBrowser 已经访问 Portal API

抓包中紧接着出现：

```http
POST /api/portal/verifyUserExists
Host: 10.18.12.230
```

以及：

```http
POST /api/portal/getPortal
Host: 10.18.12.230
```

User-Agent：

```text
Mozilla/5.0 (Linux; Android 16; V2463A)
...
VivoBrowser/30.6.3.1
```

这说明：

**Portal 页面实际上已经被 VivoBrowser 访问了。**

也就是说，整个链路不是：

> AC 没有跳转 → 手机没收到 Portal

而更像：

> AC 已经返回 Portal → 手机检测到了 → 某个浏览器/Portal WebView 已经访问 Portal → 但系统级 Captive Portal UI 没有按照你预期弹出来。

------

# 6. 另外一个很重要的问题：你的 Portal 是“HTML Meta Refresh”，不是 HTTP 302

现在 AC 返回的是：

```http
HTTP/1.1 200 OK
```

然后：

```html
<META http-equiv="refresh"
      content="1; URL=http://10.18.12.230/portal?...">
```

而不是：

```http
HTTP/1.1 302 Found
Location: http://10.18.12.230/portal?...
```

这两个机制完全不同。

你现在实际上是：

```text
HTTP Request
     ↓
AC
     ↓
HTTP 200
     ↓
HTML
     ↓
<meta refresh>
     ↓
Browser 再访问 Portal
```

而标准 HTTP 重定向是：

```text
HTTP Request
     ↓
AC
     ↓
HTTP 302
Location: http://10.18.12.230/portal
     ↓
客户端跟随 Location
```

对于**系统 Captive Portal 探测器**而言，Meta Refresh 并不是最可靠的信号。

------

# 7. 我建议你首先修改 AC 的返回方式

如果这是你们自己控制的 AC/Portal，建议把：

```http
HTTP/1.1 200 OK
Content-Type: text/html

<HTML>
...
<META http-equiv="refresh" content="1; URL=http://10.18.12.230/portal?...">
...
</HTML>
```

改成：

```http
HTTP/1.1 302 Found
Location: http://10.18.12.230/portal?...
Content-Length: 0
Connection: close
```

或者：

```http
HTTP/1.1 307 Temporary Redirect
Location: http://10.18.12.230/portal?...
```

**不要依赖 Meta Refresh 来触发系统 Captive Portal。**

------

# 8. 还有一个问题：不要让 Captive Portal 检测 URL 偶尔返回 204

这是我认为目前最需要排查的地方。

你的：

```text
connectivitycheck.vivo.com.cn
/generate_204_...
```

同一个检测过程中，既出现：

```text
200 Portal
```

又出现：

```text
204 No Content
```

如果：

```text
/generate_204...
```

没有认证时应该始终被 Portal 拦截，那么它应该稳定地得到：

```text
200/30x → Portal
```

而不能：

```text
200 → Portal
200 → Portal
200 → Portal
204 → Internet OK
```

否则 Android 很容易得出：

```text
网络可用
```

而不是：

```text
需要 Captive Portal 登录
```

------

# 9. 你的抓包可以画成这样

```text
                    ┌─────────────────────┐
                    │   Android 16/Vivo   │
                    │    10.215.173.1     │
                    └──────────┬──────────┘
                               │
                 Captive Portal Probe
                               │
                               ▼
             connectivitycheck.vivo.com.cn
                               │
                               ▼
                    ┌──────────────────┐
                    │   AC / Portal    │
                    │  10.18.254.8     │
                    └────────┬─────────┘
                             │
               未认证 HTTP 劫持
                             │
                             ▼
                  HTTP 200 Portal HTML
                             │
                             │ Meta Refresh
                             ▼
                    10.18.12.230/portal
                             │
                             ▼
                    VivoBrowser访问
                             │
                             ▼
                 /api/portal/getPortal
```

但是另外一条路出现：

```text
Android
   │
   ▼
connectivitycheck.vivo.com.cn
   │
   ▼
HTTP 204
   │
   ▼
Android认为网络正常
   │
   X
不启动系统Portal登录
```

------

## 10. 所以我目前的故障判断优先级

| 优先级 | 怀疑点                                         | 判断                         |
| ------ | ---------------------------------------------- | ---------------------------- |
| ★★★★★  | Captive Portal 探测 URL 后续返回了 204         | **最值得查**                 |
| ★★★★☆  | Portal 使用 200 + Meta Refresh，而不是 302/307 | 很值得修改                   |
| ★★★☆☆  | Vivo Android 16 对 Captive Portal 的 OEM 行为  | 有可能                       |
| ★★☆☆☆  | HTTPS 探测导致无法劫持                         | 当前 pcap 证据不足以作为主因 |
| ★★☆☆☆  | Portal 页面本身有问题                          | 目前不像                     |
| ★☆☆☆☆  | AC 没有正确识别用户                            | 参数看起来是完整的           |

### 最关键的一句话：

**从这个 pcap 看，不是“手机没有检测到 Portal”，而是“手机检测到了 Portal，但检测过程中又拿到了 HTTP 204，因此很可能最终把网络状态判定为已联网；同时你的 Portal 又采用了 HTTP 200 + Meta Refresh，这对系统级 Captive Portal 拉起并不理想”。**

如果你愿意，我还可以继续**直接把这个 pcap 按 Android Captive Portal 流程逐包分析**，把 `generate_204`、DNS、Portal 302/200、TCP、以及 **Android 最终为什么没有拉起 CaptivePortalLogin** 的完整时序整理出来，并给你列出应该在 AC 上修改的具体配置。

**给我列出应该在 AC 上修改的具体配置**

可以。基于你这份抓包，我建议 AC 侧按下面顺序改。**最重要的是第 1、2、3 项。**

### AC 侧建议配置

| 项目                       | 当前现象                                     | 建议修改                                                     |
| -------------------------- | -------------------------------------------- | ------------------------------------------------------------ |
| 1. 未认证用户的探测 URL    | `generate_204` 有机会返回 `204`              | **未认证状态下禁止返回 204**，统一导向 Portal                |
| 2. Portal 重定向           | `HTTP 200 + Meta Refresh`                    | 改成 **HTTP 302/307 + Location**                             |
| 3. Captive Portal 检测域名 | `connectivitycheck.vivo.com.cn` 被处理不一致 | 对该域名/URL 做稳定、统一的 Portal 劫持                      |
| 4. HTTP 80 未认证策略      | 部分请求可能直接放行                         | 未认证用户 HTTP 80 **统一 redirect 到 Portal**               |
| 5. HTTPS 443               | 不能简单做 HTTPS 内容劫持                    | **不要伪造 HTTPS 证书**；允许系统探测失败后走 Captive Portal 流程 |
| 6. Portal IP               | `10.18.12.230`                               | 加入 Portal/Walled Garden，确保未认证用户始终能访问          |
| 7. Portal API              | `/api/portal/*`                              | Portal 页面、JS、API、DNS 等全部加入免认证白名单             |
| 8. DNS                     | 需确认                                       | 未认证用户 DNS 必须稳定解析，不能时好时坏                    |
| 9. 认证成功状态            | 认证前后状态可能混杂                         | MAC/IP/session 状态切换必须原子化                            |
| 10. 缓存                   | 探测 URL 有缓存风险                          | 对 Portal 重定向增加 `Cache-Control: no-cache, no-store`     |

------

## ① 第一优先级：禁止未认证状态返回 204

你这个问题里，我最建议 AC 厂商先查这个。

对于：

```text
/generate_204
```

或者：

```text
connectivitycheck.vivo.com.cn
```

未认证用户应该得到：

```text
HTTP 302
Location: http://10.18.12.230/portal/...
```

而不是：

```text
HTTP/1.1 204 No Content
```

建议逻辑：

```text
if user == UNAUTHENTICATED:
    intercept HTTP
    redirect to Portal
else:
    allow Internet
```

而不是：

```text
if request == generate_204:
    return 204
```

**这一条非常关键。**

------

# ② 把 200 + Meta Refresh 改成 302

你现在：

```http
HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 418

<HTML>
...
<META http-equiv="refresh"
      content="1; URL=http://10.18.12.230/portal?...">
</HTML>
```

建议改成：

```http
HTTP/1.1 302 Found
Location: http://10.18.12.230/portal?wlancip=...&ssid=...&wlanuserip=...&wlanusermac=...
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Content-Length: 0
Connection: close
```

或者：

```http
HTTP/1.1 307 Temporary Redirect
Location: http://10.18.12.230/portal?...
```

### 推荐优先级

```text
302 > 307 > 200 + Meta Refresh
```

**不要再依赖 Meta Refresh 作为主要跳转机制。**

------

# ③ Portal 地址加入 Walled Garden

你现在 Portal：

```text
10.18.12.230
```

建议 AC 配置成：

```text
UNAUTH user
       │
       ├── DNS             ALLOW
       │
       ├── 10.18.12.230    ALLOW
       │
       ├── Portal HTTP     ALLOW
       │
       ├── Portal HTTPS    ALLOW（如果使用）
       │
       ├── Portal API      ALLOW
       │
       └── Internet        DENY / REDIRECT
```

尤其是：

```text
10.18.12.230/portal
10.18.12.230/api/portal/*
```

不能被 Portal ACL 自己再次拦截。

否则很容易出现：

```text
检测
 ↓
Portal
 ↓
Portal 页面
 ↓
JS/API
 ↓
又被 AC 拦截
 ↓
Portal 页面异常
```

------

# ④ Portal 页面依赖的资源全部放行

从你抓包可以看到：

```text
POST /api/portal/verifyUserExists
POST /api/portal/getPortal
```

所以至少要确保：

```text
10.18.12.230
```

下面这些路径能够直接访问：

```text
/portal/*
/api/portal/*
```

如果 Portal 页面还有：

```text
/static/*
/css/*
/js/*
/images/*
/favicon.ico
```

也要允许。

如果这些资源放在 CDN 或其他服务器，则这些域名/IP 也必须加入 Walled Garden。

------

# ⑤ HTTP 80 的未认证策略建议统一

建议 AC 的未认证策略明确成：

```text
                    UNAUTH
                       │
               ┌───────┴────────┐
               │                │
          Portal/Walled      Other HTTP
             Garden              │
               │                 │
             ALLOW             REDIRECT
                                 │
                                 ▼
                              Portal
```

不要出现：

```text
某些 HTTP → Portal
某些 HTTP → 直接 Internet
某些 HTTP → 204
```

这种不一致行为。

------

# ⑥ 不建议 AC 做 HTTPS 内容劫持

这一点特别重要。

不要配置成：

```text
HTTPS request
   ↓
AC伪造证书
   ↓
Portal
```

现代 Android 对 HTTPS 证书校验非常严格，这样容易出现：

```text
SSL_ERROR
CERTIFICATE_ERROR
```

甚至直接让 Captive Portal 检测失败。

正确思路应该是：

```text
HTTP 探测
   ↓
发现 Captive Portal
   ↓
启动 Portal
```

HTTPS 探测失败本身并不等于 AC 应该 MITM HTTPS。

------

# ⑦ DNS 建议这样处理

未认证用户：

```text
DNS → 正常可用
```

例如：

```text
connectivitycheck.vivo.com.cn
        ↓
正常 DNS response
```

然后：

```text
HTTP GET
        ↓
AC intercept
        ↓
302 Portal
```

**不要通过 DNS 把所有域名都解析成 `10.18.12.230`。**

也就是不建议：

```text
*.com → 10.18.12.230
```

这种方案对 Android、HTTPS 和 App 都非常容易产生副作用。

------

# ⑧ Captive Portal 探测请求不要做“特殊放行”

你们 AC 很可能有类似：

```text
Captive Portal Detection URL
```

或者：

```text
Network Detection Whitelist
```

之类的配置。

需要重点检查有没有类似：

```text
connectivitycheck.*
generate_204
clients3.google.com
connectivitycheck.android.com
connectivitycheck.gstatic.com
```

被加入：

```text
ALLOW / BYPASS AUTH
```

如果被 bypass：

```text
Android
  ↓
generate_204
  ↓
Internet
  ↓
204
```

Android 就认为：

```text
Internet Available
```

而不会认为：

```text
Captive Portal
```

所以：

### 检测 URL 应该经过“未认证策略”，而不是绕过认证。

------

# ⑨ 认证成功后再放行

建议状态机明确：

```text
             ┌──────────────┐
             │ UNAUTH       │
             └──────┬───────┘
                    │
              HTTP request
                    │
                    ▼
              Portal redirect
                    │
                    ▼
             Portal Login
                    │
              authentication
                    │
                    ▼
             ┌──────────────┐
             │ AUTH         │
             └──────┬───────┘
                    │
                    ▼
             Internet ALLOW
```

不要出现：

```text
UNAUTH
  ↓
部分 Internet ALLOW
  ↓
generate_204
  ↓
204
```

------

# ⑩ 重定向响应不要缓存

建议：

```http
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Expires: 0
```

尤其是 Portal redirect。

否则可能出现：

```text
第一次：
generate_204 → Portal

第二次：
浏览器缓存 → 204/旧页面
```

从而造成非常难排查的“偶现”。

------

# 我建议你让 AC 厂商重点检查这 5 个配置项

直接可以把下面这段给厂商：

请重点检查 Captive Portal 对 Android/Vivo 网络探测的处理：

1. 未认证用户访问 connectivitycheck.vivo.com.cn 的 /generate_204_* 请求时，禁止直接返回 HTTP 204，必须按照 Captive Portal 未认证策略处理。

2. 当前 Portal 重定向是 HTTP 200 + HTML Meta Refresh：

   请改为标准 HTTP 302/307 Redirect，并通过 Location Header 指向 Portal。

3. 确认 connectivitycheck.vivo.com.cn、generate_204 等网络连通性检测请求没有被加入“认证检测白名单/免认证放行列表”。未认证状态下这些请求必须能够被 AC 识别为 Captive Portal。

4. 将 Portal 服务器 10.18.12.230 及 /portal/*、/api/portal/* 等 Portal 页面/API 资源加入 Walled Garden，确保未认证用户能够直接访问，不再次被 Captive Portal 策略拦截。

5. 检查未认证用户的 HTTP 80 策略是否一致：除 Walled Garden 外，HTTP 请求统一执行 Captive Portal Redirect，不允许部分请求直接访问 Internet 并返回 204。

抓包中已经观察到同一个 Vivo connectivity check 请求既出现 HTTP 200 Portal，又出现 HTTP 204，因此请重点排查 AC 上是否存在“未认证检测请求被 bypass/放行”的策略。

------

### 最后给你一个判断标准

改完以后，用手机未认证状态抓包，访问/触发网络检测，理想结果应该是：

```text
手机
 ↓
GET /generate_204_*
 ↓
AC
 ↓
HTTP/1.1 302 Found
Location: http://10.18.12.230/portal?...
 ↓
GET /portal
 ↓
HTTP 200 OK
 ↓
Portal 页面
```

而**绝对不要再出现**：

```text
GET /generate_204_*
        ↓
HTTP/1.1 204 No Content
```

在用户尚未认证的情况下。

如果你告诉我**这个 AC 的具体品牌/型号（例如 H3C、华为、锐捷、深信服、Aruba、Cisco、华三等）以及 AC 软件版本**，我可以进一步给你整理成**对应厂商的具体 CLI/Web 配置命令**。

**AC 的具体品牌/型号  Huawei Versatile Routing Platform Software**
**VRP (R) software, Version 5.170 (AC6003 V200R019C00SPC500)**
**Copyright (C) 2011-2020 HUAWEI TECH CO., LTD**
**Huawei AC6003-8 Router uptime is 0 week, 6 days, 2 hours, 8 minutes**

**MPU 0(Master) : uptime is 0 week, 6 days, 2 hours, 8 minutes**
**SDRAM Memory Size    : 2048    M bytes**
**Flash Memory Size    : 16      M bytes**
**SD Card  Memory Size : 1923    M bytes**
**MPU version information :** 
1. **PCB      Version  : H85D2H08M000 VER.A**
2. **MAB      Version  : 0**
3. **Board    Type     : AC6003-8**
4. **CPLD0    Version  : 0**
5. **BootROM  Version  : 626**

有了这个型号和版本，基本可以把排查范围收窄了。你的设备是 **Huawei AC6003-8，VRP V200R019C00SPC500**。我查了华为 V200R019 相关 Portal 配置资料，**这个版本本身支持 Portal 重定向以及 302 重定向相关能力**。([华为支持中心](https://info.support.huawei.com/hedex/api/pages/EDOC1100334321/AEM1020X/06/resources/dc/dc_cfg_nac_0031p.html?utm_source=chatgpt.com))

不过我先纠正前面一个关键点：**不能直接根据抓包里的 `HTTP 200 + Meta Refresh` 就断定是 AC 原生行为。** 从你抓包看，返回页面很可能是 AC/Portal 联动产生的“Web Authentication Redirect”页面。因此，修改前最好先把 AC 当前 Portal 配置完整拿出来。

## 一、先不要改配置，先执行这组命令

请在 AC 上执行下面命令，把**完整输出原样发给我**：

display current-configuration | include web-auth-server
display current-configuration | include url-template
display current-configuration | include free-rule
display current-configuration | include portal
display current-configuration | include authentication-profile
display web-auth-server configuration
display url-template
display authentication-profile
display free-rule-template

如果某些命令提示参数不完整或不支持，不要紧，把报错也贴出来。

另外再执行：

display version
display current-configuration

`display current-configuration` 内容可能比较长，可以分几次发。

------

# 二、针对你的 AC6003 V200R019，我最关注这几个配置

### 1. 检查 `portal redirect-302`

华为的 V200R019 Portal 文档里明确存在：

```text
portal redirect-302 enable
```

这个功能就是让 Portal 认证使用 **HTTP 302 状态码重定向**；默认情况下该功能是关闭的。([华为支持中心](https://info.support.huawei.com/hedex/api/pages/EDOC1100334321/AEM1020X/06/resources/dc/dc_cfg_nac_0031p.html?utm_source=chatgpt.com))

因此你的 AC 上我首先会检查：

```text
display current-configuration | include redirect-302
```

如果没有：

```text
portal redirect-302 enable
```

那么可以考虑启用。

**但我不建议你现在直接改。**

因为要先确认你当前 Portal 的实现方式，否则可能改变现网 Portal 行为。

------

# 三、你的 AC 上应该重点检查 `url-template`

你抓包里的 Portal URL 是：

```text
http://10.18.12.230/portal?
    wlanacip=10.18.254.8
    &ssid=skylark_portal
    &wlanuserip=10.18.20.3
    &wlanusermac=5260e4267b96
    &sysname=skylark_AC
```

这非常像 Huawei AC 的 URL Template 机制。

华为的配置方式类似：

```text
[AC] url-template name portal
[AC-url-template-portal] url http://10.18.12.230/portal
[AC-url-template-portal] url-parameter ...
```

华为文档也说明，URL Template 可以把 **AC IP、用户 IP、用户 MAC、SSID、原始 URL 等信息**作为参数传给 Portal。([华为支持中心](https://info.support.huawei.com/network/ptmngsys/Web/tsrev_wlan/en/content/wlan/17_edesk_sta_extra_portal_cdx/edesk_sta_extra_portal_cdx_edesk004.html?utm_source=chatgpt.com))

所以你的 AC 很可能存在类似：

```text
url-template name xxx
    url http://10.18.12.230/portal
    url-parameter ...
```

这一块尤其值得检查。

------

# 四、`web-auth-server` 也要核对

华为的标准配置结构大致是：

```text
web-auth-server portal
    server-ip 10.18.12.230
    port xxxx
    url-template xxx
```

或者直接：

```text
web-auth-server portal
    server-ip 10.18.12.230
    url http://10.18.12.230/portal
```

华为官方的排障文档也建议通过：

```text
display web-auth-server configuration
```

检查：

- Portal Server IP
- URL
- Shared Key
- Port
- URL Template
- Redirection
- Bound VLAN/interface

等参数。([华为支持中心](https://info.support.huawei.com/network/ptmngsys/Web/tsrev_s/cn/content/s/34_edesk_Portal_Authentication_Fails/edesk_Portal_Authentication_Fails_edesk003.html?utm_source=chatgpt.com))

你的环境里我尤其想确认：

```text
Redirection : Enable
```

以及：

```text
URL Template :
```

到底是什么。

------

# 五、还有一个非常重要的地方：Free Rule

这个和你之前抓包里的：

```text
HTTP 204
```

问题直接相关。

请重点找：

```text
free-rule-template
```

以及：

```text
free-rule
```

因为如果你们为了让 Portal 工作配置了类似：

```text
free-rule 0 destination ip 10.18.12.230
free-rule 1 destination ip DNS
free-rule 2 destination domain connectivitycheck.vivo.com.cn
```

那么就需要特别检查：

> **有没有把 Vivo 的 connectivity check 也放进了免认证放行规则。**

如果存在类似：

```text
free-rule ... destination ...
```

我会优先检查它。

------

# 六、特别注意：不要简单地把 Vivo 域名加入 Walled Garden

这里我要修正一下前面建议的一个容易产生误解的地方。

### Portal Server：

```text
10.18.12.230
```

应该允许未认证用户访问。

### DNS：

应该允许。

但是：

```text
connectivitycheck.vivo.com.cn
```

**不应该简单地作为“Internet 白名单”放行。**

否则可能产生：

```text
Android
   ↓
connectivitycheck.vivo.com.cn
   ↓
Free Rule
   ↓
真正访问外网
   ↓
服务器返回 204
   ↓
Android
   ↓
Internet Available
```

这恰恰可能解释你抓包里出现的：

```text
HTTP/1.1 204 No Content
```

------

# 七、我目前最怀疑的 AC 配置结构

结合你的抓包，我现在优先怀疑是：

```text
              AC6003
                 │
       ┌─────────┴─────────┐
       │                   │
  Portal Redirect       Free Rule
       │                   │
       ▼                   ▼
10.18.12.230        connectivity check
       │                   │
       ▼                   ▼
 Portal HTML              204
```

也就是：

**同一个未认证用户，同时存在“Portal 重定向”和“某些连通性检测流量免认证”的路径。**

这才比较容易解释为什么：

```text
第一次检测 → Portal
第二次检测 → Portal
后续检测 → 204
```

------

# 八、如果确认 `redirect-302` 没开

如果你把配置发给我之后确认：

```text
portal redirect-302
```

没有启用，那么我会建议测试：

```text
system-view
portal redirect-302 enable
```

然后：

```text
save
```

但这里有一个问题：

**我不建议直接在生产 AC 上盲目执行。**

因为你这个 AC 上很可能还有现有 Portal Server、认证策略、URL Template 和 Free Rule 相互配合。应该先看完整配置，再决定在哪个视图启用。

------

# 九、还有一个版本相关的问题

你的版本：

```text
V200R019C00SPC500
```

比较老。

华为后续版本的 Portal 功能已经增加/完善了 HTTPS Redirect、302 Redirect、JS Redirect 等能力。例如华为文档中明确列出了：

```text
portal redirect-302 enable
portal redirect js enable
authentication https-redirect enable
```

等功能。([华为支持中心](https://info.support.huawei.com/hedex/api/pages/EDOC1100334321/AEM1020X/06/resources/dc/dc_cfg_nac_0031p.html?utm_source=chatgpt.com))

所以如果最终确认：

```text
AC配置正常
Portal服务器正常
Free Rule正常
HTTP 302正常
```

但 **Vivo Android 16 仍然不弹 Portal**，那我会进一步怀疑：

> **V200R019 的 Portal Redirect 行为与 Android 16/Vivo Captive Portal 检测之间存在兼容性问题。**

这时候再考虑升级 AC 软件版本，而不是现在就升级。

------

## 你现在最应该做的事情

**先不要改 AC。**

把下面 8 条命令的结果发给我：

```text
display version

display web-auth-server configuration

display url-template

display authentication-profile

display free-rule-template

display current-configuration | include web-auth-server

display current-configuration | include url-template

display current-configuration | include free-rule
```

我拿到以后可以直接按照你这台 **AC6003 V200R019C00SPC500** 的实际配置，给你标出来：

**① 哪一行导致 204 → ② 哪一行负责 Portal Redirect → ③ 哪一行需要改成 302 → ④ Free Rule 哪条要删/改 → ⑤ 给你一套可以直接复制到 AC CLI 执行的修改命令。**

而且我会尽量采用**最小改动方案**，避免把现有 Portal 认证搞坏。