# RADIUS协议学习

<cite>
**本文引用的文件**
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)
</cite>

## 目录
1. [引言](#引言)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考量](#性能考量)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)

## 引言
本技术文档围绕RADIUS（Remote Authentication Dial-In User Service）协议展开，系统梳理其工作原理、消息格式、认证流程与安全特性，并结合RFC 2865、RFC 3748与RFC 2759权威规范，深入解析MS-CHAPv2认证机制与EAP（Extensible Authentication Protocol）的集成方式。文档还覆盖RADIUS服务器与客户端的配置要点、认证策略设置、常见问题排查以及在VPN接入、无线网络认证与企业网络访问控制中的实际部署案例，强调协议安全性、性能优化与最佳实践。

## 项目结构
本仓库中与RADIUS学习相关的资料主要集中在网络安全/radius/rfc目录，包含：
- RADIUS（RFC 2865）权威解读与实战示例
- MS-CHAPv2（RFC 2759）深度解析
- EAP（RFC 3748）权威指南与在RADIUS中的应用

```mermaid
graph TB
subgraph "网络安全/radius/rfc"
A["RADIUSRFC 2865：至今仍在运行你网络接入的协议.md"]
B["rfc2865.txt"]
C["MS-CHAPv2 深度解析：RFC 2759 权威指南.md"]
D["可扩展身份验证协议EAP深度解析：RFC 3748 权威指南.md"]
end
A --> B
A --> C
A --> D
C --> B
D --> B
```

图表来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

## 核心组件
- RADIUS客户端（NAS）：负责收集用户凭证、封装Access-Request并发送至RADIUS服务器，依据服务器返回的Access-Accept/Reject/Challenge执行接入控制与配置下发。
- RADIUS服务器：负责验证客户端合法性、查询用户数据库、执行认证与授权策略、生成响应报文（Access-Accept/Reject/Challenge）。
- 属性系统（Attributes）：采用TLV（类型-长度-值）结构，承载认证、授权与配置信息，如User-Name、User-Password、NAS-IP-Address、Framed-IP-Address、Session-Timeout等。
- 认证机制：支持PAP、CHAP、MS-CHAPv2等，亦可通过EAP在RADIUS中承载，实现更丰富的认证方法与安全特性。
- 传输与安全：默认使用UDP端口1812（认证/授权），响应端口1813（计费，RFC 2866）。响应认证字（Response Authenticator）与请求认证字（Request Authenticator）用于完整性与防重放保护。

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

## 架构总览
RADIUS采用客户端-服务器模型，NAS作为客户端，RADIUS服务器作为认证与授权中心。在现代部署中，EAP常通过RADIUS承载，形成“EAP在下、RADIUS在中、后端服务器在上”的三层协作。

```mermaid
graph TB
subgraph "接入层"
U["用户/设备"]
NAS["NAS接入设备"]
end
subgraph "认证与授权层"
R["RADIUS服务器"]
E["后端认证服务器可选"]
end
subgraph "策略与数据层"
DB["用户数据库/策略库"]
end
U --> NAS
NAS --> |"Access-Request"| R
R --> |"查询/验证"| DB
R --> |"Access-Accept/Reject/Challenge"| NAS
NAS --> U
%% EAP承载
NAS -. "EAP报文封装在RADIUS属性中" .-> R
R -. "可转发至后端服务器" .-> E
```

图表来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)

## 详细组件分析

### RADIUS报文与属性系统
- 报文头部：包含Code（报文类型）、Identifier（匹配请求/响应）、Length（总长度）、Authenticator（请求时为16字节随机数，响应时为MD5哈希）。
- 属性系统：采用TLV结构，支持字符串、地址、整数、时间等多种数据类型；属性可重复，顺序在同类型内需保持。
- 核心属性：User-Name、User-Password、NAS-IP-Address、NAS-Port、Service-Type、Framed-Protocol、Framed-IP-Address、Framed-MTU、Reply-Message、Session-Timeout、Idle-Timeout、CHAP-Challenge、NAS-Port-Type等。

```mermaid
classDiagram
class RadiusPacket {
+byte Code
+byte Identifier
+ushort Length
+byte[16] Authenticator
+Attribute[] Attributes
}
class Attribute {
+byte Type
+byte Length
+Value Value
}
RadiusPacket --> Attribute : "包含多个"
```

图表来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

### 认证流程（PAP/CHAP/MS-CHAPv2）
- PAP：NAS将用户名与加密后的密码放入Access-Request，服务器验证后返回Access-Accept/Reject。
- CHAP：NAS生成挑战，用户侧生成响应，NAS将CHAP ID与响应放入Access-Request，服务器验证后返回Access-Accept/Reject/Challenge。
- MS-CHAPv2：双向认证，服务器在Success报文中携带认证器响应，客户端验证后继续会话；Failure报文包含结构化错误码与重试标志，支持密码更改流程。

```mermaid
sequenceDiagram
participant U as 用户/设备
participant NAS as NAS
participant R as RADIUS服务器
U->>NAS : 提交用户名/密码
NAS->>R : Access-Request(User-Name, User-Password/NAS-Port, ...)
R->>R : 验证共享密钥与用户凭证
alt 成功
R-->>NAS : Access-Accept(Framed-IP-Address, Session-Timeout, ...)
NAS-->>U : 允许接入
else 失败
R-->>NAS : Access-Reject(Reply-Message)
NAS-->>U : 拒绝接入
else 需要挑战
R-->>NAS : Access-Challenge(State, Reply-Message)
NAS-->>U : 显示挑战并等待响应
U->>NAS : 新Access-Request(含State与响应)
NAS->>R : 新Access-Request(含State与响应)
R-->>NAS : Access-Accept/Reject
NAS-->>U : 结果反馈
end
```

图表来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

### MS-CHAPv2认证机制
- 双向认证：服务器在Success报文中携带认证器响应，客户端验证后继续会话。
- 报文格式：Challenge（16字节）、Response（Peer-Challenge + NT-Response + 用户名）、Success（包含认证器响应）、Failure（结构化字段E/R/C/V/M）。
- 核心算法：ChallengeHash、NtPasswordHash（MD4）、ChallengeResponse（DES三次）、GenerateAuthenticatorResponse（MD4哈希+SHA1+魔术常数）。
- 安全性：存在无盐MD4、DES密钥强度低、明文传输等已知漏洞，不应用于安全敏感环境。

```mermaid
sequenceDiagram
participant Peer as 客户端
participant Auth as 认证器
Auth->>Peer : Challenge (16字节)
Peer->>Auth : Response (Peer-Challenge + NT-Response + Name)
Auth->>Auth : 验证 NT-Response
alt 验证成功
Auth->>Peer : Success (包含 Authenticator Response)
Peer->>Peer : 验证 Authenticator Response
alt 验证通过
Peer->>Auth : 继续会话
else 验证失败
Peer->>Auth : 断开连接
end
else 验证失败
Auth->>Peer : Failure (E/R/C/V/M)
opt 允许重试
Peer->>Auth : 新 Response (ID+1, 使用新挑战)
end
end
```

图表来源
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)

章节来源
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)

### EAP与RADIUS的集成
- EAP是认证框架，定义Request/Response/Success/Failure四种报文与Identifier匹配规则；具体安全方法由Type指定（如EAP-TLS、EAP-PEAP、EAP-TTLS等）。
- 在RADIUS中，EAP报文封装在EAP-Message属性中，通过Access-Request/Access-Challenge/Access-Accept/Access-Reject往返传递。
- 透传模式：Authenticator仅转发EAP报文，认证逻辑由后端服务器完成，便于集中策略管理与方法升级。

```mermaid
sequenceDiagram
participant Peer as Peer
participant Auth as Authenticator
participant R as RADIUS服务器
Auth->>Peer : EAP-Request (Identity)
Peer->>Auth : EAP-Response (Identity)
Auth->>R : RADIUS Access-Request (EAP-Response)
R-->>Auth : RADIUS Access-Challenge (EAP-Request-MD5)
Auth->>Peer : EAP-Request (MD5-Challenge)
Peer->>Auth : EAP-Response (MD5)
Auth->>R : RADIUS Access-Request (EAP-Response)
R-->>Auth : RADIUS Access-Accept (EAP-Success)
Auth->>Peer : EAP-Success
```

图表来源
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)

章节来源
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)

### RADIUS服务器与客户端配置要点
- 端口与协议：认证/授权使用UDP 1812；计费使用UDP 1813（RFC 2866）。
- 共享密钥：必须在NAS与RADIUS服务器两端一致配置，密钥强度直接影响安全性。
- 属性策略：根据服务类型（Service-Type）、封装协议（Framed-Protocol）、IP分配（Framed-IP-Address）、会话超时（Session-Timeout）、空闲超时（Idle-Timeout）等下发授权与配置。
- 重传与超时：默认重试3次，超时3–5秒；建议结合网络状况调整。
- 安全加固：优先采用IPsec或RadSec（RADIUS over TLS，RFC 6614）保护RADIUS传输；避免明文密码与弱加密。

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [rfc2865.txt](file://网络安全/radius/rfc/rfc2865.txt)

### 实际部署案例
- VPN接入：NAS（VPN网关）作为RADIUS客户端，将EAP报文封装在RADIUS中转发至服务器，服务器验证后返回MSK等密钥材料，用于建立IPsec或SSL会话。
- 无线网络认证（WPA2/WPA3-Enterprise）：802.1X触发EAP认证，AP（Authenticator）将EAP消息封装进RADIUS，服务器完成认证后返回MSK，AP派生PMK并完成4次握手。
- 企业网络访问控制：有线802.1X端口安全，交换机端口初始仅允许EAPOL帧，认证通过后开放数据转发；RADIUS服务器集中策略与计费。

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)

## 依赖关系分析
- RADIUS与EAP：EAP作为认证方法容器，通过RADIUS属性承载，实现NAS与后端服务器的解耦。
- RADIUS与MS-CHAPv2：MS-CHAPv2可作为EAP方法之一在RADIUS中运行，但因其固有安全缺陷，不建议在新部署中使用。
- RADIUS与计费：RFC 2866定义计费消息，与认证/授权消息共同构成AAA闭环。
- RADIUS与后端：可对接LDAP/Active Directory、数据库等后端，集中管理用户与策略。

```mermaid
graph LR
EAP["EAPRFC 3748"] --> RADIUS["RADIUSRFC 2865"]
MSCHAPv2["MS-CHAPv2RFC 2759"] --> EAP
RADIUS --> Backend["后端认证/策略/计费"]
RADIUS --> NAS["NAS接入设备"]
```

图表来源
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)

## 性能考量
- 传输层：UDP无拥塞控制，可靠性由应用层重传保障；建议合理设置重试次数与超时，避免网络拥塞放大。
- 服务器并发：早期单线程服务器难以应对高并发，多线程/多进程可提升吞吐；建议结合后端数据库/目录服务的性能瓶颈进行优化。
- 属性与MTU：EAP在RADIUS中承载时，需考虑最小EAP MTU（1020字节）与后端服务器的Framed-MTU属性，避免分片与丢包。
- 安全通道：启用IPsec或RadSec可降低中间人风险与重放攻击，但会增加CPU开销；需权衡安全与性能。

[本节为通用指导，无需特定文件来源]

## 故障排除指南
- 共享密钥不匹配：检查NAS与RADIUS服务器两端配置一致性；响应认证字（Response Authenticator）用于验证报文完整性与来源。
- 缺少必要属性：如Access-Accept中缺少Framed-IP-Address、Session-Timeout等，可能导致会话无法建立或提前断开。
- 重放攻击与超时：若出现频繁重传或超时，检查网络路径、防火墙策略与重传参数；避免使用Keep-Alives（RFC 2865明确不推荐）。
- EAP方法协商：若出现Nak或方法降级，检查Authenticator的透传配置与后端服务器支持的方法列表。
- MS-CHAPv2问题：若出现双向认证失败或密码过期，检查Failure报文中的错误码与重试标志，必要时执行Change-Password流程。

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)

## 结论
RADIUS作为经典的AAA协议，凭借简洁的客户端-服务器模型与可扩展的属性系统，在企业Wi-Fi、VPN、802.1X与计费等领域长期发挥重要作用。结合EAP，RADIUS实现了认证方法的解耦与集中管理；MS-CHAPv2虽曾广泛使用，但因固有安全缺陷，不建议在新环境中使用。现代部署应优先采用EAP-TLS、EAP-PEAP/TLS隧道等安全方法，并通过IPsec或RadSec保护RADIUS传输，以兼顾安全与性能。

[本节为总结性内容，无需特定文件来源]

## 附录
- 参考资料与进一步阅读
  - RFC 2865：RADIUS协议权威规范
  - RFC 3748：EAP权威框架
  - RFC 2759：MS-CHAPv2规范
  - RFC 2866：RADIUS计费
  - RFC 6614：RadSec（RADIUS over TLS）
  - RFC 3579：RADIUS对EAP的支持
  - IEEE 802.1X：端口级接入控制

章节来源
- [RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md](file://网络安全/radius/rfc/RADIUS（RFC 2865）：至今仍在运行你网络接入的协议.md)
- [可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md](file://网络安全/radius/rfc/可扩展身份验证协议（EAP）深度解析：RFC 3748 权威指南.md)
- [MS-CHAPv2 深度解析：RFC 2759 权威指南.md](file://网络安全/radius/rfc/MS-CHAPv2 深度解析：RFC 2759 权威指南.md)