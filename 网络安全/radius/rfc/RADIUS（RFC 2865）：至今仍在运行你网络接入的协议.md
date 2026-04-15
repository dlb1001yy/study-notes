# RADIUS（RFC 2865）：至今仍在运行你网络接入的协议

**深入解读远程认证拨号用户服务 —— AAA 领域默默奉献的英雄**

---

*作者：网络协议内参*  
*发布日期：2026 年 4 月 14 日*

📖 **阅读时长：8 分钟** · 🔖 **网络技术** · 🏷️ **RADIUS, AAA, RFC**

---

> *“认证、授权和计费 —— 访问控制的三大支柱。RADIUS 将它们构建成一个简单、轻量的协议，历经数十年的技术变迁依然屹立不倒。”*

---

## RADIUS 之前的问题

上世纪 90 年代，互联网服务提供商和企业面临着一片混乱。每台拨号服务器、终端服务器或网络交换机都必须维护自己的用户数据库。每增加一个新用户，就需要修改数十台设备。更糟糕的是，没有标准的方法来强制执行会话超时、动态分配 IP 地址或记录使用量用于计费。

**于是 RADIUS 诞生了** —— *Remote Authentication Dial In User Service*（远程认证拨号用户服务），最早于 1997 年以 RFC 2058 发布，后在 2000 年 6 月修订为 **RFC 2865**。它引入了一种集中式的 **AAA**（认证、授权、计费）模型，将网络接入设备（NAS）与决策服务器分离开来。

如今，RADIUS 无处不在：企业 Wi-Fi（WPA2-Enterprise）、VPN 集中器、802.1X 端口安全、LTE 漫游，甚至部分 IoT 认证场景。

---

## RADIUS 工作原理：整体视图

RADIUS 遵循简单的 **客户端‑服务器** 模型，基于 **UDP** 传输。默认端口：
- **认证与授权**：端口 `1812`
- **计费**：端口 `1813`（由 RFC 2866 定义）

**NAS**（交换机、AP、VPN 网关）充当 RADIUS 客户端。当用户尝试接入时，NAS 将用户凭证打包成 **Access-Request** 报文发送给 RADIUS 服务器。服务器回复以下三种消息之一：

| Code | 含义               | 描述                                   |
| ---- | ------------------ | -------------------------------------- |
| 2    | `Access-Accept`    | 认证通过 + 携带授权属性                |
| 3    | `Access-Reject`    | 拒绝接入（密码错误、用户未知等）       |
| 11   | `Access-Challenge` | 要求用户提供额外信息（如双因素、令牌） |

以下是 PAP 认证的典型流程：

```mermaid
sequenceDiagram
    participant User as 用户
    participant NAS
    participant RADIUS as RADIUS 服务器

    User->>NAS: 用户名 / 密码
    NAS->>RADIUS: Access-Request<br/>（User-Name， User-Password， NAS-Identifier， Port）
    RADIUS->>RADIUS: 验证凭证和策略
    alt 成功
        RADIUS->>NAS: Access-Accept<br/>（Framed-IP-Address， Session-Timeout 等）
        NAS->>User: 允许接入
    else 失败
        RADIUS->>NAS: Access-Reject
        NAS->>User: 拒绝接入
    end
```

> 💡 RADIUS 使用 UDP，因此可靠性由应用层重传保证。默认重试 3 次，超时时间 3‑5 秒。

---

## RADIUS 报文内部结构（RFC 2865）

每个 RADIUS 报文有一个 **20 字节的固定头部**，后面跟随零个或多个 **属性**（TLV 格式，类型‑长度‑值）。

### 头部格式

```
    0                   1                   2                   3
    0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |     Code      |  Identifier   |            Length             |
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |                         Authenticator                         |
   |                                                               |
   |                                                               |
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |  Attributes ...
   +-+-+-+-+-+-+-+-+-+-+-+-+-
```

| 字段              | 字节数 | 描述                                                         |
| ----------------- | ------ | ------------------------------------------------------------ |
| **Code**          | 1      | 报文类型：1=Access-Request, 2=Access-Accept, 3=Access-Reject, 4=Accounting-Request, 5=Accounting-Response, 11=Access-Challenge |
| **Identifier**    | 1      | 匹配请求与响应，每次新请求递增                               |
| **Length**        | 2      | 报文总长度（头部 + 属性）                                    |
| **Authenticator** | 16     | 请求时为 16 字节随机数；响应时为请求 Authenticator 的 MD5 哈希（用于完整性校验） |
| **Attributes**    | 可变   | TLV 列表（单个属性最大 253 字节）                            |

### 属性 TLV 格式

```
    0                   1                   2
    0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |     Type      |    Length     |  Value ...
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
```

- **Type** – 数字编号（1‑255），标识属性类型。
- **Length** – Type + Length + Value 的总字节数（最小为 2）。
- **Value** – 实际数据（字符串、整数、IP 地址等）。

---

## 你必须了解的核心属性

RFC 2865 定义了数十种属性。下面这些属性你 95% 的情况下都会遇到：

| Type | 名称                | 用途                                       | 出现位置（请求/接受） |
| ---- | ------------------- | ------------------------------------------ | --------------------- |
| 1    | `User-Name`         | 用户标识（字符串）                         | 请求                  |
| 2    | `User-Password`     | 加密后的密码（PAP）                        | 请求                  |
| 4    | `NAS-IP-Address`    | NAS 的 IP 地址                             | 请求                  |
| 5    | `NAS-Port`          | NAS 上的物理端口号                         | 请求                  |
| 6    | `Service-Type`      | 服务类型：1=Login, 2=Framed, 5=Outbound 等 | 请求/接受             |
| 7    | `Framed-Protocol`   | 封装协议：1=PPP, 2=SLIP, 7=GPRS            | 请求/接受             |
| 8    | `Framed-IP-Address` | 分配给用户的 IP 地址                       | 接受                  |
| 12   | `Framed-MTU`        | 最大传输单元（字节）                       | 接受                  |
| 13   | `Reply-Message`     | 可读文本（欢迎词、错误信息）               | 接受/拒绝             |
| 27   | `Session-Timeout`   | 会话最大存活时间（秒）                     | 接受                  |
| 28   | `Idle-Timeout`      | 空闲超时（秒）                             | 接受                  |
| 60   | `CHAP-Challenge`    | CHAP 认证的 8 字节挑战值                   | 请求                  |
| 61   | `NAS-Port-Type`     | 端口类型：15=以太网, 17=WLAN, 19=VPN       | 请求                  |

> 🔐 **密码加密（PAP）**：  
> `User-Password` **不是**明文发送。NAS 计算：  
> `密文 = 明文密码 XOR MD5(共享密钥 + 请求 Authenticator)`  
> 服务器知道共享密钥，通过逆向 XOR 恢复密码。

---

## 安全性：RADIUS 保护了什么，没保护什么

### ✅ 优点
- 密码永远不以明文传输（得益于 XOR+MD5 混淆）。
- **响应认证字（Response Authenticator）** 字段防止盲注报文注入：它是整个报文加上共享密钥的 MD5 哈希。
- 请求认证字（随机数）可以抵御简单的重放攻击。

### ⚠️ 局限性（按现代标准）
- **只有密码字段被加密** — 其他所有属性（用户名、NAS IP、端口，甚至分配的 IP）都以明文传输。
- 依赖 **MD5**，该算法在抗碰撞性方面已被攻破（但如果共享密钥足够强，逆向提取密码仍然困难）。
- **共享密钥**必须在两端手动配置。弱密钥很常见。
- 没有内建 TLS 或证书支持 — 不过 **RadSec**（RADIUS over TLS，RFC 6614）解决了这一问题。
- UDP 传输缺乏拥塞控制；可靠性依赖应用层重传。

> 🚀 对于现代部署，请通过 **IPsec** 运行 RADIUS，或使用 **RadSec**（TLS，端口 2083）。对于 4G/5G 核心网，**Diameter**（RFC 6733）是功能更丰富的后继者，但 RADIUS 在企业及 Wi‑Fi 领域依然占据主导地位。

---

## Wireshark 实战示例（真实抓包）

假设使用 PAP 认证，共享密钥为 `testing123`。在 Wireshark 中过滤 `radius`。

### Access-Request（Code=1）

- **Identifier**: 42
- **Authenticator**: `b9c8a7...`（16 字节随机数）
- **Attributes**:
  - `User-Name: alice`
  - `User-Password:` *16 字节密文*
  - `NAS-IP-Address: 10.0.0.1`
  - `Service-Type: Framed (2)`
  - `NAS-Port-Type: Wireless - IEEE 802.11 (17)`

### Access-Accept（Code=2）

- **Identifier**: 42（与请求匹配）
- **Authenticator**: `f3e2d1...` = `MD5(Code=2, ID=42, Length, RequestAuth, Attributes, Secret)`
- **Attributes**:
  - `Framed-IP-Address: 192.168.100.50`
  - `Session-Timeout: 3600`
  - `Reply-Message: "Welcome to the secure network"`

> 💡 **响应认证字**确保报文确实来自真正的服务器，且中途未被篡改。

---

## 如今 RADIUS 的实际应用

你会在各种地方发现 RADIUS 的身影，它常常隐藏在熟悉的技术背后：

- **WPA2/WPA3-Enterprise（802.1X）** – 你的手机或笔记本将 EAP 消息封装在 RADIUS 报文中，对服务器（FreeRADIUS、Cisco ISE、Aruba ClearPass）进行认证。
- **VPN 认证** – 许多 VPN 集中器（Palo Alto、Fortinet、OpenVPN）使用 RADIUS 查询 Active Directory 或 LDAP。
- **网络交换机端口安全** – 有线网络中的 802.1X 使用 RADIUS 来允许/拒绝每个端口上的设备。
- **ISP 宽带接入** – PPPoE 会话通常通过 RADIUS 认证，并分配 IP 地址池和限速策略。
- **漫游（eduroam、WBA）** – RADIUS 代理在机构之间转发认证请求。

---

## 学习资源与下一步

如果你想深入了解更多 RFC 2865 之外的内容：

- **RFC 2866** – RADIUS 计费（如何使用日志记录流量）
- **RFC 3579** – RADIUS 对 EAP 的支持（扩展 RADIUS 以承载 802.1X EAP 消息）
- **RFC 6614** – RadSec（RADIUS over TLS）
- **FreeRADIUS** – 最流行的开源 RADIUS 服务器。非常适合实验室实验。

自己动手尝试：在 Linux 虚拟机上安装 FreeRADIUS，将无线路由器配置为 RADIUS 客户端，然后用 `tcpdump -i any port 1812 -vv -X` 观察报文。

---

## 最后的话

RADIUS 并不耀眼。它没有 BGP 或 QUIC 那样的热度。但二十多年来，它一直可靠地履行职责：阻止未经授权的用户进入网络，同时让授权用户获得正确的权限并保持连接。

RFC 2865 是一份简短、易读的文档（仅 76 页）。如果你从事网络接入相关工作，完整阅读一遍所节省的排错时间将带来十倍回报。

*你遇到过奇怪的 RADIUS 问题吗 —— 比如共享密钥不匹配或缺少 Framed-IP-Address？欢迎在评论区分享你的战斗故事！*

---

**参考文献**  
- [RFC 2865 – RADIUS](https://datatracker.ietf.org/doc/html/rfc2865)  
- [RFC 6614 – RadSec](https://datatracker.ietf.org/doc/html/rfc6614)  
- Wireshark RADIUS 解析器文档

---

*如果你喜欢这篇深度解读，请关注我，获取更多网络协议解析。下期预告：**RADIUS 计费（RFC 2866）—— 如何追踪每一个字节和每一秒。** *

---

© 2026 网络协议内参。保留部分权利。本文 **不能** 替代阅读真实的 RFC。一切请以原始 RFC 为准。