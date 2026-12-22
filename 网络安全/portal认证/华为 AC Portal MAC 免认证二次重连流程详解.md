# 华为 AC Portal MAC 免认证二次重连流程详解

> 作者：XXX  
> 分类：网络技术 / 华为无线 / Portal 认证  
> 标签：华为 AC、Portal、MAC 免认证、RADIUS、DHCP、AC6003  
> 环境：AC6003，VRP V200R019C00SPC500，Portal 外置，RADIUS 外置，DHCP 可由 AC 内置或外部服务器提供  
> 时间：2026-09-16

---

## 一、前言

在华为 AC 的 Portal 认证场景中，如果 Portal 服务器支持 MAC 免认证，那么用户第一次连接 Wi-Fi 时输入用户名和密码登录成功后，Portal 服务器会保存 `手机 MAC -> 用户名/授权/有效期` 的绑定关系。

当手机第二次重新连接同一个 SSID 时，认证凭据就从“用户名 + 密码”变成了“手机 MAC 地址”。此时手机基本无感，AC 和 Portal 会自动完成免认证，RADIUS 可能仍参与认证，也可能只参与计费，具体取决于现场方案。

本文主要说明第二次重连时，手机、AC、Portal 服务、RADIUS 服务、DHCP 服务分别做了什么，以及它们之间的关联关系。

---

## 二、第二次重连总体时序

```mermaid
sequenceDiagram
    autonumber
    participant Phone as 手机
    participant AP as AP
    participant AC as AC6003
    participant DHCP as DHCP服务
    participant Portal as Portal服务
    participant RADIUS as RADIUS服务

    Phone->>AP: 自动连接之前保存的SSID
    AP->>AC: CAPWAP上报用户上线/MAC信息
    AC-->>Phone: 用户先进入Portal预认证域

    Phone->>DHCP: DHCP Discover/Request
    DHCP-->>Phone: DHCP Offer/ACK，分配IP
    Note over AC: AC学习 IP+MAC，预认证ACL放行DHCP/DNS/Portal

    alt AC已配置MAC优先/无感知Portal
        AC->>Portal: 主动发起MAC免认证请求，携带MAC/IP/AP信息
        Portal->>Portal: 查询MAC绑定关系
        Portal-->>AC: 返回认证成功，无需用户输入
    else 仅Portal服务器支持MAC免认证
        Phone->>AC: 手机系统CNA/浏览器发起HTTP探测
        AC-->>Phone: HTTP 302重定向到Portal
        Phone->>Portal: 访问Portal页面
        Portal->>Portal: 识别MAC已绑定
        Portal->>AC: Portal协议自动发起认证，如REQ_AUTH
        AC->>RADIUS: 可选：RADIUS Access-Request
        RADIUS-->>AC: 可选：Access-Accept
        AC-->>Portal: ACK_AUTH认证成功
    end

    AC->>RADIUS: Accounting-Request Start计费开始
    RADIUS-->>AC: Accounting-Response
    AC-->>Phone: 用户切换到认证后域，放行网络
    Phone->>AC: 正常上网，用户无感
```

---

## 三、第二次重连时各角色做了什么

### 1. 手机

1. 自动连接之前保存的 Wi-Fi SSID。
2. 发起 DHCP，获取 IP 地址、网关、DNS。
3. 可能发起系统 CNA/浏览器 HTTP 探测，例如苹果、安卓的连通性检测。
4. 如果 AC 已配置 MAC 优先，手机可能连 Portal 页面都不需要打开。
5. 如果 AC 未配置 MAC 优先，手机可能被重定向到 Portal，但 Portal 识别 MAC 后自动认证，手机不会要求输入用户名密码。
6. 最终无感上网。

### 2. AC6003

1. 管理 AP，接收手机无线接入，建立用户表项，拿到手机 MAC。
2. 用户初始仍进入 **Portal 预认证域**。
3. 预认证 ACL 放行 DHCP、DNS、Portal 服务器地址，其他流量限制或重定向。
4. 通过 DHCP 或 ARP 学习到手机 IP + MAC。
5. 如果配置了 **MAC 优先的 Portal 认证**：
   - AC 检测到该 MAC 已有绑定或 MAC 优先表项。
   - AC 主动向 Portal 服务器发起 MAC 免认证请求。
   - 收到 Portal 成功响应后，把用户切换到认证后域。
6. 如果未配置 MAC 优先：
   - AC 仍可能把手机 HTTP 请求 302 重定向到 Portal。
   - Portal 自动识别 MAC 并自动向 AC 发起 Portal 认证。
   - AC 可能再向 RADIUS 发 `Access-Request`，也可能直接接受 Portal 结果。
7. 认证通过后，AC 下发授权策略，如 VLAN、ACL、QoS、带宽等。
8. AC 向 RADIUS 发计费开始报文，用户上线。
9. 用户流量正常转发。

### 3. Portal 服务

1. 第一次认证成功后，Portal 已经保存了 `手机 MAC -> 用户名/授权/有效期` 的绑定关系。
2. 第二次重连时：
   - 如果 AC 主动请求 MAC 免认证，Portal 直接查绑定关系。
   - 如果手机被重定向到 Portal，Portal 通过 URL 参数或 Portal 协议获取手机 MAC。
3. 查到有效绑定后，Portal 不再要求用户输入账号密码。
4. Portal 自动向 AC 发起 Portal 认证，或直接返回认证成功。
5. 如果绑定过期、账号被禁用、MAC 不匹配，Portal 会回退到正常登录页面，要求用户重新输入用户名密码。
6. Portal 可能记录免认证登录日志。

### 4. RADIUS 服务

第二次重连时，RADIUS 是否参与分两种情况：

- **参与认证**：Portal 自动用原账号或 MAC 向 AC 发起认证，AC 再向 RADIUS 发 `Access-Request`，RADIUS 返回 `Access-Accept`。
- **不参与认证**：Portal 根据 MAC 绑定直接放行，AC 信任 Portal 结果，不向 RADIUS 做认证。
- **通常仍参与计费**：无论是否重新做 RADIUS 认证，AC 一般仍会发 `Accounting-Request Start`，用于计费、审计、在线用户记录。
- 如果账号过期、被禁用、在线数超限，RADIUS 可能返回拒绝，导致免认证失败，回退到 Portal 登录。

### 5. DHCP 服务

1. 第二次重连仍然要正常获取 IP。
2. 如果 DHCP 在 AC 内置，AC 直接分配。
3. 如果 DHCP 外部部署，AC 作为 DHCP Relay 中继。
4. IP 可能和上次相同，也可能不同。
5. MAC 免认证主要依赖 MAC，不依赖 IP，所以 IP 变化一般不影响免认证。
6. 但 AC 和 Portal 需要更新新的 IP + MAC 表项。

---

## 四、与第一次认证的关键区别

| 项目     | 第一次连接                    | 第二次重连                |
| -------- | ----------------------------- | ------------------------- |
| 手机     | 输入用户名密码                | 不输入，无感              |
| AC       | 重定向 Portal，向 RADIUS 认证 | 识别 MAC，触发 MAC 免认证 |
| Portal   | 展示登录页，提交账号密码      | 查 MAC 绑定，自动认证     |
| RADIUS   | 认证 + 计费                   | 可能只计费，也可能仍认证  |
| DHCP     | 分配 IP                       | 仍分配 IP                 |
| 用户感受 | 需要登录                      | 自动上网                  |

---

## 五、服务关联关系

```text
手机
 ├─ 802.11无线 ─ AP ─ CAPWAP ─ AC6003
 ├─ DHCP ────── AP/AC ────── DHCP服务
 ├─ HTTP ────── AC ──302重定向── Portal服务
 ├─ HTTP/HTTPS ─ Portal服务
 │
AC6003
 ├─ Portal协议 ── Portal服务
 ├─ RADIUS协议 ── RADIUS服务
 ├─ 预认证域/认证后域策略执行
 └─ 用户流量转发与ACL控制
```

第二次重连时：

- **AC 是执行点**：负责无线接入、预认证域、重定向、Portal 协议、RADIUS 客户端、策略下发。
- **Portal 是 MAC 绑定判断点**：负责保存和查询 MAC 绑定关系，决定是否免认证。
- **RADIUS 是后端认证/计费点**：可能参与认证授权，通常仍参与计费。
- **DHCP 只负责发地址**：但 AC 和 Portal 需要 IP + MAC 来识别用户。
- **手机与 RADIUS 之间没有直接交互**。

---

## 六、注意事项

1. **手机随机 MAC 会导致免认证失败**  
   现在很多手机默认开启“私有 Wi-Fi 地址/随机 MAC”，每次连接 MAC 可能变化。Portal 找不到绑定，就会回退到输入用户名密码。需要关闭随机 MAC，或 Portal 支持其他绑定方式。

2. **MAC 绑定有有效期**  
   过期后需要重新登录。

3. **AC 是否配置 MAC 优先很关键**  
   只靠 Portal 支持 MAC 免认证，可能仍会被重定向一次；AC 也配置 MAC 优先后，体验更无感。

4. **RADIUS 计费通常不会跳过**  
   免认证不等于免计费，AC 一般仍会发计费开始/停止。

5. **Portal 服务器故障会回退**  
   Portal 不可达时，手机可能一直停留在预认证域，无法上网。

---

## 七、总结

Portal 支持 MAC 免认证后，第二次连接 Wi-Fi 的核心变化是：**认证凭据从“用户名 + 密码”变成“手机 MAC 地址”**。

整个过程中：

- 手机：自动连接、DHCP、无感上网；
- AC：识别 MAC、触发免认证、切换认证后域、下发策略、发起计费；
- Portal：查询 MAC 绑定，自动完成认证，不再要求输入账号密码；
- RADIUS：可能参与认证，通常参与计费；
- DHCP：正常分配 IP，保证用户有地址可用。

最终效果就是：用户第一次登录后，后续重连同一 SSID 时基本无感，自动完成 Portal 认证并上网。

