这是一个非常典型的**无线网络 Portal（Captive Portal / Web Authentication）重定向响应包**。从这段十六进制内容看，终端访问某个 HTTP 目标时，被网络设备拦截并返回一个“请去认证门户登录”的页面。

### 1. IPv4 头

前 20 字节：

```text
45 00 02 0b 00 00 40 00 40 06 52 d3 db 90 52 b1
0a d7 ad 01
```

可以解析为：

| 字段                  | 值                       |
| --------------------- | ------------------------ |
| Version               | IPv4                     |
| Header Length         | 20 bytes                 |
| Total Length          | 0x020b = **523 bytes**   |
| Identification        | 0                        |
| Flags/Fragment Offset | `0x4000`，DF（禁止分片） |
| TTL                   | **64**                   |
| Protocol              | **6 = TCP**              |
| Source IP             | **219.144.82.177**       |
| Destination IP        | **10.215.173.1**         |

所以这个包的方向是：

```text
219.144.82.177:80  →  10.215.173.1:36018
```

也就是说，**内网终端 `10.215.173.1` 收到了来自 `219.144.82.177` 的 TCP/HTTP 响应**。

------

### 2. TCP 头

从 `0014` 开始：

```text
00 50 8c b2
77 eb 77 ec
13 6f 18 ff
50 18
20 00
8a 17
00 00
```

解析：

```text
Source Port      = 80
Destination Port = 0x8cb2 = 36018

Sequence Number  = 0x77eb77ec
Acknowledgement  = 0x136f18ff

Header Length    = 20 bytes
Flags            = 0x18
```

`0x18` 对应：

```text
ACK = 1
PSH = 1
```

因此这是一个正常的 **TCP PSH+ACK 数据包**，里面携带 HTTP 数据。

窗口：

```text
Window = 0x2000 = 8192
```

所以 TCP 层没有看到什么特别异常的地方。

------

### 3. HTTP 内容才是关键

TCP payload 开始：

```http
HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 418

<HTML>
<HEAD>
<TITLE> Web Authentication Redirect</TITLE>
...
```

最重要的是标题：

```text
Web Authentication Redirect
```

以及：

```html
<META http-equiv="refresh"
      content="1; URL=http://10.18.12.230/portal?...">
```

这说明：

**这不是普通网站返回的业务页面，而是网络认证系统返回的 Portal 跳转页。**

浏览器收到以后，大约 **1 秒后跳到**：

```text
http://10.18.12.230/portal
```

------

### 4. 跳转 URL 中暴露了哪些网络信息

URL 里实际上携带了 WLAN 系统识别终端所需要的参数：

```text
wlanacip=10.18.254.8
ssid=skylark_portal
wlanuserip=10.18.20.3
wlanusermac=5260e4267b96
sysname=skylark_FAC
```

解码以后大致是：

```text
AC 地址       = 10.18.254.8
SSID          = skylark_portal
用户 IP       = 10.18.20.3
用户 MAC      = 52:60:e4:26:7b:96
设备名称      = skylark_FAC
```

这里的 `%2E` 是 URL 编码的 `.`，`%5F` 是 `_`。

例如：

```text
10%2E18%2E254%2E8
```

就是：

```text
10.18.254.8
```

而：

```text
skylark%5Fportal
```

就是：

```text
skylark_portal
```

------

### 5. 为什么 Destination IP 是 `10.215.173.1`，但 Portal 又是 `10.18.12.230`？

这是这个包里比较值得注意的地方。

当前 TCP 会话：

```text
219.144.82.177:80
        ↓
10.215.173.1:36018
```

但是 HTTP 页面让客户端重新访问：

```text
10.18.12.230/portal
```

说明**当前响应很可能不是原始服务器直接返回的，而是中间的 WLAN 网关/认证设备进行了 HTTP 拦截（interception）**。

典型流程是：

```text
客户端
  │
  │ HTTP 请求
  ▼
互联网目标服务器
  │
  │
  ▼
WLAN 网关 / AC / Captive Portal
  │
  │ 发现用户尚未认证
  │
  └── 返回 HTTP 200 + Redirect 页面
              │
              ▼
       10.18.12.230/portal
              │
              ▼
         登录/认证页面
```

也就是说，这很像**酒店、校园、园区、机场、企业无线网络的 Web 认证流程**。

------

### 6. 一个很有意思的细节：HTTP 是 `200 OK`，不是 `302`

正常的网站跳转通常可能是：

```http
HTTP/1.1 302 Found
Location: ...
```

但这里使用的是：

```http
HTTP/1.1 200 OK
```

然后靠 HTML：

```html
<META http-equiv="refresh" content="1; URL=...">
```

实现跳转。

这属于比较常见的 Portal 兼容方案，因为某些认证网关希望浏览器**先成功显示一个 HTML 页面，再自动跳转认证地址**。

所以看到 `200 OK` **并不意味着没有被劫持/重定向**。

------

### 7. `Content-Length: 418` 是否正常？

这里有个值得检查的点。

IP 总长度：

```text
523 bytes
```

IP Header：

```text
20 bytes
```

TCP Header：

```text
20 bytes
```

所以 TCP Payload：

```text
523 - 20 - 20 = 483 bytes
```

而 HTTP 写的是：

```text
Content-Length: 418
```

也就是说：

```text
TCP payload ≈ 483 bytes
HTTP body    = 418 bytes
HTTP headers ≈ 65 bytes
```

这实际上是**完全合理的**。

即：

```text
TCP payload
├── HTTP headers      ≈ 65 bytes
└── HTML body          418 bytes
```

所以这里没有明显的长度异常。

------

## 8. 这个包可以得出的结论

综合起来，我会把它判断为：

> **一个未经 WLAN Web 认证的客户端访问 HTTP 服务时，被 Captive Portal / WLAN AC 拦截并返回的认证重定向响应。**

核心证据就是：

```text
HTTP/1.1 200 OK
```

配合：

```text
<TITLE> Web Authentication Redirect</TITLE>
```

以及：

```text
URL=http://10.18.12.230/portal
```

再加上：

```text
ssid=skylark_portal
wlanuserip=...
wlanusermac=...
wlanacip=...
```

这些字段几乎就是典型的**无线 Portal 上网认证参数**。

### 9. 如果这是在排查“为什么客户端打不开网页”

那么从这一个包看，最可能的问题不是 TCP 本身，而是：

```text
客户端
   ↓
能够正常建立 TCP
   ↓
能够收到 HTTP 响应
   ↓
被 WLAN 认证系统拦截
   ↓
跳转到 Portal
   ↓
需要完成 Web Authentication
```

也就是：

**“网络通了，但用户还没有通过 Portal 认证。”**

另外，这个抓包中把 **终端 MAC、内网 IP、SSID、AC IP** 都直接放进了 URL；这在排查 Portal 时很有价值，但公开分享原始抓包时建议脱敏。





以上的内容中已经看到http://10.18.12.230/portal认证页面为什么手机没有跳转到认证页面