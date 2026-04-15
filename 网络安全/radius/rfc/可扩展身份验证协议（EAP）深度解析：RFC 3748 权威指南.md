## 网络接入认证的“万能钥匙”

*作者：网络协议内参*
*发布日期：2026 年 4 月 14 日*

📖 **阅读时长：10 分钟** · 🔖 **网络安全** · 🏷️ **EAP, RFC 3748, 认证框架**

---

> *“EAP 不是一个身份验证方法，而是一个让身份验证方法能够安全运行的‘容器’——它解耦了认证机制与承载链路，成为现代网络接入认证的基石。”*

---

## 一、EAP 的起源：为何需要可扩展性？

在 EAP 出现之前，PPP 链路只能在 LCP 阶段协商一个固定的认证方式（如 PAP 或 CHAP）。这带来了两个问题：
- **僵化**：每增加一种新认证方法，所有 NAS 设备都要升级。
- **低效**：认证器必须理解每一种认证方法，无法卸载到后端服务器。

**RFC 3748**（2004 年 6 月发布，淘汰 RFC 2284）定义了 **Extensible Authentication Protocol（EAP）** —— 一个**认证框架**而非单一方法。它最大的贡献是：
- 将认证机制与传输载体（PPP、802.1X、RADIUS 等）分离
- 支持“透传”模式，让 NAS 仅转发报文，认证逻辑由后端 AAA 服务器完成
- 为无线网络（802.11i/WPA2-Enterprise）和有线 802.1X 提供了统一的认证底座

---

## 二、EAP 架构与核心概念

### 2.1 角色定义（RFC 3748 术语）

| 角色                              | 描述                                                     | 典型设备                       |
| --------------------------------- | -------------------------------------------------------- | ------------------------------ |
| **Peer**                          | 请求接入的客户端，响应认证请求                           | 手机、笔记本                   |
| **Authenticator**                 | 链路末端，发起 EAP 认证并决定是否放行                    | 交换机、AP、VPN 网关           |
| **Backend Authentication Server** | 后端认证服务器，实际执行 EAP 方法                        | RADIUS 服务器、Diameter 服务器 |
| **EAP Server**                    | 逻辑上终止 EAP 方法的实体（可能在 Authenticator 或后端） | —                              |

> 📌 **关键点**：Authenticator 可以工作在 **透传模式（Pass-Through）**—— 它不解析 EAP 方法的内容，仅将 Peer 的 Response 封装进 AAA 协议（如 RADIUS）转发给后端服务器，再根据服务器返回的 Accept/Reject 决定接入。

### 2.2 EAP 的“锁步”协议模型

EAP 是一个 **lock-step** 协议：一次只有一个 Request 未完成，收到对应的 Response 后才能发送下一个 Request。

```mermaid
sequenceDiagram
    participant Peer
    participant Authenticator
    participant Backend as Backend Server

    Authenticator->>Peer: EAP-Request (Identity)
    Peer->>Authenticator: EAP-Response (Identity)
    Authenticator->>Backend: RADIUS Access-Request (EAP-Response)
    Backend->>Authenticator: RADIUS Access-Challenge (EAP-Request-MD5)
    Authenticator->>Peer: EAP-Request (MD5-Challenge)
    Peer->>Authenticator: EAP-Response (MD5)
    Authenticator->>Backend: RADIUS Access-Request (EAP-Response)
    Backend->>Authenticator: RADIUS Access-Accept (EAP-Success)
    Authenticator->>Peer: EAP-Success
```

**优势**：
- 支持多种认证方法，无需预协商单一方法。
- Authenticator 可以不理解具体方法（透传），简化实现。
- 后端服务器集中管理凭证和策略。

**劣势**：
- 不支持 EAP 层分片（方法需自己支持）。
- 依赖下层保证顺序（乱序会导致认证失败）。
- 一个 EAP 会话只允许一个认证方法（隧道内的方法除外）。

---

## 三、EAP 报文格式详解

### 3.1 通用头部（所有 EAP 报文）

```
    0                   1                   2                   3
    0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8 9 0 1
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |     Code      |  Identifier   |            Length             |
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |    Data ...
   +-+-+-+-+
```

| 字段           | 长度 | 含义                                        |
| -------------- | ---- | ------------------------------------------- |
| **Code**       | 1    | 1=Request, 2=Response, 3=Success, 4=Failure |
| **Identifier** | 1    | 匹配 Request 与 Response；重传时保持不变    |
| **Length**     | 2    | 整个 EAP 报文字节数（含头部）               |
| **Data**       | 可变 | 根据 Code 不同而不同                        |

### 3.2 Request / Response 格式（Code=1 或 2）

```
    0                   1                   2                   3
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |     Code      |  Identifier   |            Length             |
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
   |     Type      |  Type-Data ...
   +-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
```

- **Type**（1 字节）：指示请求/响应的类型（见下表）。
- **Type-Data**：该类型的具体数据。

### 3.3 Success / Failure 格式（Code=3 或 4）

Success 和 Failure 报文**没有 Type 字段**，Length 固定为 4。它们是对整个认证方法的最终结论，**不被确认、不被重传**。因此下层需要提供可靠的传输或成功/失败指示（见 Section 3.4）。

---

## 四、初始 EAP 方法类型（RFC 3748 定义）

| Type | 名称                         | 用途                                                    | 安全等级           |
| ---- | ---------------------------- | ------------------------------------------------------- | ------------------ |
| 1    | **Identity**                 | 请求/响应 Peer 的身份标识（明文）                       | 无保护             |
| 2    | **Notification**             | 传递可显示消息（如“密码即将过期”），Response 仅确认收到 | 无保护             |
| 3    | **Nak (Legacy)**             | 对不支持的 Request 类型表示拒绝，并可选建议替代类型     | 无保护             |
| 4    | **MD5-Challenge**            | 类似 CHAP，基于共享密钥的挑战-响应                      | 易受字典攻击       |
| 5    | **One-Time Password (OTP)**  | 一次性密码                                              | 防重放但无双向认证 |
| 6    | **Generic Token Card (GTC)** | 通用令牌卡（如 SecurID）                                | 依赖令牌本身       |
| 254  | **Expanded Nak**             | 扩展的 Nak，支持 32 位厂商代码和类型                    | 无保护             |
| 254+ | **Expanded Types**           | 允许使用 32 位类型空间，避免标准类型耗尽                | 由具体方法定义     |

> 🔐 **重要限制**：RFC 3748 定义的这些方法（Type 1-6）大多不提供双向认证、密钥导出或完整性保护。真正安全的 EAP 方法（如 EAP-TLS、EAP-PEAP、EAP-TTLS）定义在其他 RFC 中。

---

## 五、EAP 的关键行为规则

### 5.1 一个会话只能有一个认证方法

- **Rule**：一旦 Peer 对某个 Type（≥4）发送了非 Nak 的 Response，Authenticator **不能**再改变 Type。
- **例外**：隧道方法（如 PEAP 内部运行 MSCHAPv2）被视为一个方法。
- **原因**：防止中间人攻击（攻击者可以降级到弱方法）。

### 5.2 Nak 与协商

- Peer 收到不支持的 Type 时，应返回 **Nak（Type=3）** 或 **Expanded Nak（Type=254）**，并在 Type-Data 中列出建议的替代类型。
- Authenticator 可以选择下一个建议的类型重新发起 Request。
- **禁止**：在已经发送非 Nak 响应后再发送 Nak。

### 5.3 重传与超时

- **Authenticator** 负责重传 Request（使用相同 Identifier），直到收到 Response 或重试次数耗尽。
- **Peer** 从不重传 Response；收到重复的 Request 时，重新发送保存的原 Response。
- **Success/Failure** 不重传。Peer 可以依赖下层的成功指示（如 802.1X 的 EAP-Success 帧）推断认证结果。

### 5.4 分片与 MTU

- **EAP 本身不支持分片**。方法（如 EAP-TLS）需要自己实现。
- 最小 EAP MTU 为 **1020 字节**。如果方法负载可能超过此值，**必须**实现分片。
- 透传模式下，后端服务器通过 Framed-MTU 属性从 Authenticator 获知 MTU。

---

## 六、安全性分析（RFC 3748 第 7 章）

### 6.1 威胁模型

EAP 自身只提供框架，不提供：
- 报文机密性
- 完整性保护（除非方法包含 MIC）
- 防重放（依赖 Identifier 和下层）

因此，EAP **必须**运行在提供错误检测的下层（如 PPP 的 FCS、802.11 的 CRC）之上，否则认证可能被篡改。

### 6.2 关键安全缺陷

| 攻击类型         | EAP 基础方法（Type 1-6）           | 隧道方法（EAP-TLS 等）    |
| ---------------- | ---------------------------------- | ------------------------- |
| **字典攻击**     | 易受攻击（MD5-Challenge 离线破解） | 防护良好（使用 TLS 密钥） |
| **中间人攻击**   | 无法防御（无服务器认证）           | 双向证书认证可防御        |
| **降级攻击**     | 攻击者可将方法强制降为 Identity    | 隧道内协商防止降级        |
| **明文身份暴露** | Identity 请求/响应总是明文         | 可在隧道内保护身份        |

### 6.3 密钥导出与加密绑定

- **MSK（Master Session Key）**：至少 64 字节，由 EAP 方法导出，传给 Authenticator 用于派生链路层加密密钥（如 WPA 的 PMK）。
- **EMSK（Extended Master Session Key）**：同样 64 字节，但**不**给 Authenticator，预留给未来用途（如信道绑定）。
- 要求：MSK 和 EMSK 必须**密码学分离**。

### 6.4 结果指示（Result Indications）

方法应支持结果指示：
- Peer 知道它是否认证了服务器，以及服务器是否认证了它。
- 服务器知道它是否认证了 Peer，以及 Peer 是否认证了它。

这防止了“截获 Success 报文”的简单攻击。

---

## 七、EAP 在下层的封装

### 7.1 在 PPP 中

- PPP LCP 阶段协商认证协议为 `C227`（EAP）。
- 每个 EAP 报文封装在一个 PPP 帧中（协议字段 = 0xC227）。
- PPP 提供顺序交付，但不提供可靠性（EAP 自己重传）。

### 7.2 在 IEEE 802（有线/无线）中

- 由 **IEEE 802.1X** 定义 EAP over LAN（EAPOL）封装。
- 不支持链路层协商（无法回退到 PAP/CHAP）。
- 常用于 802.11i（WPA2-Enterprise）：EAP 认证完成后导出 PMK，用于 4 次握手生成临时密钥。

### 7.3 在 AAA 协议（RADIUS/Diameter）中

- RADIUS 通过 **RFC 3579** 支持 EAP：EAP 报文封装在 RADIUS 的 EAP-Message 属性中。
- 透传 Authenticator 将 EAP-Response 放入 Access-Request，服务器回复 Access-Challenge（含 EAP-Request）或 Access-Accept/Reject（含 EAP-Success/Failure）。
- **关键**：RADIUS 服务器只能作为 EAP 服务器（不能作为透传 Peer）。

---

## 八、实际应用场景

### 8.1 企业 Wi-Fi（WPA2/WPA3-Enterprise）

1. Peer 关联 AP，触发 802.1X 认证。
2. AP（Authenticator）发送 EAP-Request/Identity。
3. Peer 回复 Identity，AP 封装进 RADIUS 转发到 AAA 服务器。
4. 服务器选择 EAP-TLS/PEAP 等方法，通过多次 EAP 往返完成认证。
5. 认证成功，服务器返回 MSK 给 AP，AP 使用 MSK 派生 PMK，完成 4 次握手。
6. 后续数据帧使用临时密钥加密。

### 8.2 VPN 接入

- VPN 网关作为 Authenticator，通过 EAP 与客户端（Peer）交互。
- 网关将 EAP 报文透传至 RADIUS 服务器，服务器验证后返回 MSK。
- 网关使用 MSK 派生 IPsec 或 SSL 会话密钥。

### 8.3 有线 802.1X

- 交换机端口初始只允许 EAPOL 帧。
- 交换机与工作站完成 EAP 认证后，交换机才打开该端口的数据转发。

---

## 九、与其他 RFC 的关系

| RFC                 | 关系   | 内容                                                         |
| ------------------- | ------ | ------------------------------------------------------------ |
| **RFC 2284**        | 被淘汰 | EAP 的原始定义（2000 年以前）                                |
| **RFC 3579**        | 补充   | RADIUS 对 EAP 的支持                                         |
| **RFC 2716**        | 扩展   | EAP-TLS 方法（证书双向认证）                                 |
| **RFC 5281**        | 扩展   | EAP-TTLS（隧道 TLS）                                         |
| **RFC 3748 附录 A** | 本文档 | 详细列出了与 RFC 2284 的差异（如不支持多方法、新增 Expanded Nak 等） |

---

## 十、总结与学习建议

- **EAP 是框架，不是方法**。它定义了 Request/Response/Success/Failure 四种报文和一个简单的 Identifier 匹配规则。
- **安全依赖于具体方法**。避免使用 MD5-Challenge、OTP、GTC 等弱方法；优先使用 EAP-TLS、EAP-PEAPv0/v1、EAP-TTLS。
- **透传模式是 EAP 的核心价值**。它让 NAS 变得简单，让认证策略集中到后端服务器。
- **记住 EAP 的限制**：不分片、无序不支持、单一方法、无内置加密。

**进一步阅读**：
- RFC 3748 第 7 章（Security Considerations）—— 必读
- RFC 3579（RADIUS EAP）—— 了解实际部署
- IEEE 802.1X-2020 —— 了解 EAPOL 细节
- EAP-TLS（RFC 5216，更新 RFC 2716）—— 最安全的 EAP 方法

**动手实验**：
- 部署 FreeRADIUS + 802.1X 交换机，抓包观察 EAPOL 与 RADIUS 封装。
- 对比 EAP-MD5 与 EAP-TLS 的抓包差异（注意明文 vs 加密）。

---

> *EAP 的美在于它的简单性：四个报文类型、一个 Identifier、一个 Type 字段，就支撑起了整个网络接入认证生态。无论你是在排查 Wi-Fi 认证问题，还是设计新的认证方法，理解 RFC 3748 都是第一步。*

---

**参考文献**
- Aboba, B., et al. "Extensible Authentication Protocol (EAP)", RFC 3748, June 2004.
- [RFC 3579 - RADIUS Support for EAP](https://datatracker.ietf.org/doc/html/rfc3579)
- [IEEE 802.1X-2020 - Port-Based Network Access Control](https://1.ieee802.org/security/802-1x/)

---

*如果你喜欢这篇深度解读，请关注我，获取更多网络协议解析。下期预告：**EAP-TLS —— 基于证书的强认证是如何工作的？** *

---

© 2026 网络协议内参。本文遵循 CC BY-NC-SA 4.0 协议。