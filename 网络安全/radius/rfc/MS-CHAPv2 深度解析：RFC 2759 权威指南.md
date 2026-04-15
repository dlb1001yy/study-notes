## Microsoft PPP CHAP 扩展，第二版 —— 那个曾经无处不在的认证协议

---

> *“MS-CHAPv2 是 Windows  dial-up 网络和早期 Wi-Fi 认证的支柱。它首次在 PPP 认证框架中引入了互操作性，尽管如今已被认为不再安全，但理解其设计对掌握认证协议演进仍有重要意义。”*

---

## 一、MS-CHAPv2 的起源与定位

### 1.1 历史背景

上世纪 90 年代，微软需要一种比标准 CHAP 更灵活的 PPP 认证协议，以支持：
- Windows NT 域认证体系
- 密码过期后允许用户更改密码
- 未来的双向认证需求

**RFC 2759**（2000 年 1 月发布，信息性 RFC）定义了 **MS-CHAP 第二版（MS-CHAP-V2）**。它是对 RFC 2433（MS-CHAP-V1）的重大升级，两者**不兼容**。

### 1.2 与 MS-CHAP-V1 的核心差异

| 特性                 | MS-CHAP-V1            | MS-CHAP-V2                                       |
| -------------------- | --------------------- | ------------------------------------------------ |
| **LCP 算法编号**     | 0x80                  | 0x81                                             |
| **双向认证**         | 无                    | **有**（通过 Success 报文携带认证器响应）        |
| **Response 格式**    | 包含 LAN Manager 响应 | 替换为 **Peer-Challenge**（16 字节）             |
| **NT-Response 计算** | 仅基于认证器挑战      | 加入 **Peer-Challenge + 用户名**                 |
| **Failure 报文格式** | 简单错误文本          | **结构化字段**（E=错误码, R=重试标志, C=新挑战） |
| **密码更改**         | 两种版本（v1/v2）     | **单一 Change-Password 报文**                    |

---

## 二、协议流程与报文详解

### 2.1 完整认证流程（双向认证）

MS-CHAPv2 最大的特点是**在 Success 报文中携带认证器响应**，实现对客户端的认证。

```mermaid
sequenceDiagram
    participant Peer as 客户端 (Peer)
    participant Auth as 认证器 (Authenticator)

    Auth->>Peer: 1. Challenge (16字节随机数)
    Peer->>Auth: 2. Response (Peer-Challenge + NT-Response + 用户名)
    Auth->>Auth: 验证 NT-Response
    alt 验证成功
        Auth->>Peer: 3. Success (包含 Authenticator Response)
        Peer->>Peer: 验证 Authenticator Response
        alt 验证通过
            Peer->>Auth: 继续会话
        else 验证失败
            Peer->>Auth: 断开连接
        end
    else 验证失败
        Auth->>Peer: Failure (错误码+重试标志+新挑战)
        opt 允许重试
            Peer->>Auth: 新 Response (ID+1, 使用新挑战)
        end
    end
```

### 2.2 核心报文格式

#### Challenge 报文
- **与标准 CHAP 完全相同**，但 Value 字段为 **16 字节**（而非 CHAP 的可变长度）。
- 认证器应遵循随机性建议 [RFC1750] 生成挑战。

#### Response 报文（重点）

| 字段               | 长度    | 描述                                               |
| ------------------ | ------- | -------------------------------------------------- |
| **Peer-Challenge** | 16 字节 | 客户端生成的随机数                                 |
| **Reserved**       | 8 字节  | 必须为 0                                           |
| **NT-Response**    | 24 字节 | 基于挑战、Peer-Challenge、用户名和密码哈希计算得出 |
| **Flags**          | 1 字节  | 保留，必须为 0                                     |
| **Name**           | 可变    | 用户账户名（可包含域名，如 `BIGCO\johndoe`）       |

**NT-Response 计算链**：
1. `ChallengeHash(PeerChallenge, AuthChallenge, UserName)` → 8 字节 Challenge
2. `NtPasswordHash(Password)` → 16 字节 PasswordHash（MD4）
3. `ChallengeResponse(Challenge, PasswordHash)` → 24 字节 NT-Response
   - 内部将 PasswordHash 填充至 21 字节
   - 使用 DES 加密三次（每 7 字节密钥加密一次 Challenge）

#### Success 报文（携带认证器响应）

格式：`S=<40位十六进制字符串> M=<可读消息>`

- `<auth_string>` 由 `GenerateAuthenticatorResponse()` 生成，基于：
  - 密码哈希的哈希（Hash of PasswordHash）
  - NT-Response
  - Peer-Challenge、认证器挑战、用户名
  - 两个固定的“魔法常数”（Magic1 和 Magic2）
- **客户端必须验证该响应**，否则必须断开连接。

#### Failure 报文（结构化错误）

格式：`E=eeeeeeeeee R=r C=32位十六进制 V=vvvvvvvvvv M=<msg>`

| 字段  | 含义                          | 典型值                           |
| ----- | ----------------------------- | -------------------------------- |
| **E** | 错误码                        | 691（认证失败）、648（密码过期） |
| **R** | 是否允许重试                  | 1=允许，0=不允许                 |
| **C** | 新的挑战值（32 十六进制字符） | —                                |
| **V** | 密码更改协议版本              | 对于 MS-CHAPv2，应为 3           |
| **M** | 人类可读消息                  | 如 “密码已过期”                  |

> 💡 当 E=648（密码过期）时，客户端应发送 **Change-Password 报文**。

### 2.3 Change-Password 报文（Code=7）

仅在收到 `E=648` 的 Failure 后使用。长度固定 **586 字节**，包含：

- **Encrypted-Password**（516 字节）：使用旧密码哈希加密的新密码块（RC4）
- **Encrypted-Hash**（16 字节）：使用新密码哈希加密的旧密码哈希（DES）
- **Peer-Challenge**（16 字节）：新随机数
- **NT-Response**（24 字节）：基于**新密码**和 Failure 报文中的挑战计算得出

---

## 三、核心算法伪代码解读

RFC 2759 第 8 节提供了完整的伪代码实现，以下是关键函数的通俗解释。

### 3.1 ChallengeHash()

```cpp
SHA1(PeerChallenge + AuthenticatorChallenge + UserName) → 取前8字节
```

将 Peer 挑战、认证器挑战和用户名（不含域名）拼接后 SHA-1，取前 8 字节作为后续 DES 加密的 Challenge。

### 3.2 NtPasswordHash()

```cpp
MD4(Password)   // 密码为 Unicode 字符串，无终止符
```

这就是 Windows NT 的密码哈希存储格式。**注意：没有加盐**，因此极易受彩虹表攻击。

### 3.3 ChallengeResponse()

将 16 字节的 PasswordHash 用 0 填充至 21 字节，分成 3 个 7 字节的 DES 密钥，分别加密 Challenge，拼接成 24 字节响应。

### 3.4 GenerateAuthenticatorResponse()

这是 MS-CHAPv2 双向认证的核心：

```cpp
Hash = MD4(Password)                    // 密码哈希
HashHash = MD4(Hash)                    // 哈希的哈希

Digest1 = SHA1(HashHash + NTResponse + Magic1)
Challenge = ChallengeHash(PeerChallenge, AuthChallenge, UserName)
Digest2 = SHA1(Digest1 + Challenge + Magic2)

AuthenticatorResponse = "S=" + hex(Digest2)   // 40 个十六进制字符
```

- **Magic1**：`"Magic server to client signing constant"`（39 字节）
- **Magic2**：`"Pad to make it do more than one iteration"`（41 字节）

客户端收到 Success 后，用相同算法重新计算并与收到的值比较。若不一致，客户端必须断开连接。

---

## 四、安全性分析（RFC 2759 第 10 节 + 现代视角）

### 4.1 当时的设计考虑

- **重试限制**：建议认证器限制密码重试次数，防止在线暴力破解。
- **随机性**：挑战值应使用强随机数。

### 4.2 已知严重漏洞（RFC 2759 未预见）

| 漏洞                   | 描述                                      | 利用难度                      |
| ---------------------- | ----------------------------------------- | ----------------------------- |
| **无盐 MD4**           | 密码哈希可直接查彩虹表                    | 极低（预计算）                |
| **DES 密钥强度低**     | 56 位有效密钥，可暴力破解                 | 中等（专用硬件）              |
| **缺少 TLS 保护**      | 整个认证过程明文传输                      | 低（窃听即可获取挑战-响应对） |
| **离线字典攻击**       | 捕获 Challenge + NT-Response 后可离线破解 | 低（现代 GPU 每秒数亿次 MD4） |
| **MS-CHAPv2 降级攻击** | 攻击者可强制协商到 MS-CHAPv1              | 低                            |

> 🔴 **强烈警告**：MS-CHAPv2 已被证明在 2012 年（Moxie Marlinspike 的 chapcrack 工具）即可在 23 秒内破解。**不应再用于任何安全敏感环境**。

### 4.3 现代替代方案

- **EAP-TLS**（RFC 5216）：基于证书的双向认证，无密码弱点。
- **EAP-PEAPv0/MSCHAPv2**：将 MS-CHAPv2 放在 TLS 隧道内，但内层仍有风险。
- **EAP-TTLS**：类似 PEAP，但支持更广泛的内层协议。
- **任何支持“受保护的 EAP”的现代协议**。

---

## 五、实际应用与历史影响

### 5.1 曾经无处不在

- **Windows 95/98/NT/2000/XP 的拨号网络**（RAS）
- **早期 VPN 协议**（PPTP）
- **WPA-Enterprise 的第一代实现**（EAP-MSCHAPv2，常与 PEAP 配合）
- **Cisco 和许多网络设备的 AAA 配置**

### 5.2 为什么还在学习它？

1. **理解认证协议演进**：从 CHAP → MS-CHAPv1 → MS-CHAPv2 → EAP 的脉络。
2. **排查遗留系统**：仍有老旧设备或嵌入式系统在使用。
3. **认识弱密码协议的通病**：无盐哈希、弱加密算法、明文传输。
4. **为学习更安全的 EAP 方法打基础**：许多 EAP 隧道方法内部仍可承载 MS-CHAPv2。

---

## 六、总结与建议

| 方面                  | 评价                                                         |
| --------------------- | ------------------------------------------------------------ |
| **设计目的**          | 支持 Windows 域认证、密码更改、双向认证 ✅                    |
| **协议复杂度**        | 较高（多种哈希、DES、RC4、填充规则）                         |
| **安全性（2000 年）** | 优于明文 PAP 和单向 CHAP ✅                                   |
| **安全性（2026 年）** | **极差** ❌（离线破解成本极低）                               |
| **标准状态**          | 信息性（Informational），非 IETF 标准                        |
| **互操作性**          | 广泛存在于 Windows 生态，但与其他系统常有问题                |
| **现代替代**          | EAP-TLS, EAP-PEAPv0/EAP-TTLS with MSCHAPv2（但内层仍有风险） |

**最终建议**：
- **不应在新部署中使用纯 MS-CHAPv2**。
- 如果必须使用（如连接老旧 VPN），应放在 TLS 隧道内（PEAP/MSCHAPv2），并配合强密码策略。
- 学习 MS-CHAPv2 作为“反模式”案例，了解为什么现代认证需要 **证书、加盐哈希、加密通道**。

---

## 参考文献

- Zorn, G., “Microsoft PPP CHAP Extensions, Version 2”, RFC 2759, January 2000.
- Zorn, G. and Cobb, S., “Microsoft PPP CHAP Extensions”, RFC 2433, October 1998. (MS-CHAP-V1)
- Simpson, W., “PPP Challenge Handshake Authentication Protocol (CHAP)”, RFC 1994, August 1996.
- Marlinspike, M., “Defeating PPTP VPNs and MS-CHAPv2 with CloudCracker”, 2012.

---

> *MS-CHAPv2 是那个过渡时代的产物：试图在没有公钥基础设施的情况下实现双向认证，但最终败给了计算能力的增长和密码分析学的进步。它的遗产不是算法，而是教训——* **认证协议必须能够抵御离线攻击，并且不应依赖过时的加密原语。** *

---

© 2026 网络协议内参。本文遵循 CC BY-NC-SA 4.0 协议。文中提及的算法细节仅供参考，请勿用于实际系统。