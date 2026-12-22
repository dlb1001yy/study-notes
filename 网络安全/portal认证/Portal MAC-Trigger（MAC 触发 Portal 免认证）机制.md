在华为 WLAN 体系架构中，**Portal MAC-Trigger（MAC 触发 Portal 免认证）机制**是一种基于 Portal 2.0 协议的标准预认证流程。



它的核心思想是：**将 MAC 认证的触发时机从“被动拦截 HTTP 流量”前置到“终端 Link Up（802.11 关联成功）”阶段**，从而绕过手机探针的 HTTP 重定向时延。



### 一、 整体交互流程

整个机制分为两个阶段：**MAC 预查询阶段（无感放行）** 和 **认证降级阶段（首次弹窗）**。



#### 阶段 1：MAC 预查询与无感放行（已绑定 MAC 的老用户）

```
[手机终端]              [华为 AC]             [外置 Portal 服务/服务器]
    |                      |                            |
    |---- 1. 802.11 关联 -->|                            |
    |                      |---- 2. REQ_INFO (包含MAC) ->|  (MAC-Trigger 报文)
    |                      |                            |---- 查库校验 MAC 是否有效
    |                      |<--- 3. ACK_INFO (携带账号) -|  (确认存在绑定关系)
    |                      |                            |
    |                      |---- 4. REQ_AUTH (带用户名) ->|  (发起标准 Portal 认证)
    |                      |<--- 5. ACK_AUTH (放行 ACL) -|  (认证成功)
    |                      |---- 6. AFF_ACK_AUTH ------>|
    |<=== 7. 网络畅通 =====|                            |
```

1. **终端上线**：手机连接 SSID 并获取到 IP 地址（完成 DHCP）。
2. **AC 发起预查询（`REQ_INFO`）**：AC 检测到新 MAC 上线，**主动**向外置 Portal 服务的 50100 端口发送 Portal 2.0 的 `REQ_INFO` 报文（`type=9`），报文中带有该终端的 `MAC` 和 `IP`。
3. **Portal 查询与应答（`ACK_INFO`）**：
   - Portal 服务收到 `REQ_INFO` 后，拿终端 MAC 查询自己的数据库/Redis。
   - 如果找到绑定的账号信息，Portal 回复 `ACK_INFO` 报文（`type=10`，`ErrCode=0`），并在报文中带上绑定的 `User-Name` 和 `Password/Token`。
4. **触发标准 Portal 认证（`REQ_AUTH`）**：
   - AC 收到包含账号信息的 `ACK_INFO` 后，知道该终端合法，紧接着向 Portal 服务发送 `REQ_AUTH`（`type=3`）。
   - Portal 服务响应 `ACK_AUTH`（`type=4`），AC 立即将该 IP/MAC 的状态置为已认证，解封 ACL。
5. **极速完成**：整个过程在终端发起第一个 HTTP 探针请求之前（通常 50~100ms 内）就已全部结束，手机完全感知不到认证过程，因此**绝对不会弹窗**。

#### 阶段 2：预查询失败与降级（未绑定 MAC 的新用户）

```
[手机终端]              [华为 AC]             [外置 Portal 服务]
    |                      |                            |
    |---- 1. 802.11 关联 -->|                            |
    |                      |---- 2. REQ_INFO (包含MAC) ->|
    |                      |                            |---- 查库发现 MAC 未绑定
    |                      |<--- 3. ACK_INFO (拒绝/不存在)-| (ErrCode!=0)
    |                      |                            |
    | (AC 标记该 MAC 需要 Web 认证)                      |
    |                      |                            |
    |---- 4. HTTP 探针流量 ->|                            |
    |<--- 5. 302 重定向 ---------------------------------| (推 Portal Web 页)
    |                      |                            |
    |==== 6. 用户输入账号密码在 Web 完成首次认证 ===========| (Portal 存下 MAC 绑定)
```

1. AC 发送 `REQ_INFO` 后，Portal 服务查库发现该 MAC 是全新设备，回复 `ACK_INFO` 表示用户不存在（或超时未答复）。
2. AC 将该终端转入**待认证状态**（开启 HTTP 拦截）。
3. 当手机发起 HTTP 流量时，AC 实施 302 重定向，拉起系统 Portal 浏览器弹窗。
4. 用户完成登录后，Portal 服务将 `MAC <-> 用户` 写入数据库，**后续再次连接即命中【阶段 1】**。

### 二、 Portal 报文协议细节（Portal 2.0）

要实现 MAC-Trigger 机制，外置 Portal 服务必须能够解析和响应以下两个 Portal 2.0 报文协议类型（`Type`）：



| **报文名称**   | **Type 值** | **发送方**      | **核心字段 payload**                                    | **作用**                                                  |
| -------------- | ----------- | --------------- | ------------------------------------------------------- | --------------------------------------------------------- |
| **`REQ_INFO`** | **`9`**     | **AC** ➔ Portal | `UserIP`, `UserMAC`, `AttrType=1(Query)`                | AC 向 Portal 询问：“这个 MAC 能不能直接上线？”            |
| **`ACK_INFO`** | **`10`**    | Portal ➔ **AC** | `UserIP`, `UserMAC`, `ErrCode`, `User-Name`, `Password` | Portal 回复：“可以上线，这是他的账号和凭证” 或 “查无此人” |

*注：`ErrCode=0` 表示预查询成功（找到绑定），`ErrCode=1` 或其他非 0 值表示预查询失败（降级 Portal 弹窗）。*



### 三、 华为 AC 侧的核心配置命令

要开启此机制，需要在华为 AC 的 Portal 认证 Profile 和 MAC 绑定中开启预查询开关：



Plaintext

```
# 1. 在 Portal 模板中指定外置 Portal 服务器并开启 MAC-Trigger
portal-server skylark_portal
 ip 10.x.x.x key cipher ******
 port 50100
# 开启 MAC-Trigger 预查询功能
 mac-trigger enable

# 2. 在 mac-access-profile 中允许预校验
mac-access-profile name portal_mac
 # 配置 AC 主动发送 REQ_INFO 的重试次数和超时（建议设置短一些，如 1~2 秒）
 mac-trigger retransmit-times 2
 mac-trigger timeout 2

# 3. 绑定到 VAP 模板 / 认证 Profile
authentication-profile name portal_mac_authen_prof
 portal-access-profile skylark_portal
 mac-access-profile portal_mac
```

### 四、 与传统 RADIUS MAC 认证相比的优缺点

| **比较维度** | **Portal MAC-Trigger 机制**                                  | **传统 RADIUS MAC 认证**                   |
| ------------ | ------------------------------------------------------------ | ------------------------------------------ |
| **通信协议** | UDP / Portal 2.0 协议 (50100 端口)                           | UDP / RADIUS 协议 (1812/1813 端口)         |
| **底层要求** | Portal 服务**必须实现** `Type=9/10` 报文的编解码             | 需要部署/对接 RADIUS 服务（如 FreeRADIUS） |
| **安全性**   | 账号密码在 `ACK_INFO` 中传输（依赖 Portal Key 加密）         | 采用 RADIUS 标准加密机制，更加规范         |
| **改造成本** | **极低**：如果既有系统本身就是纯 Java/Go 自研的 Portal 服务，只需在 UDP 监听服务中增加对 `Type=9/10` 报文的分发处理即可，不需要额外搭建 RADIUS 架构。 | **中等**：需要引入或实现 RADIUS 协议栈。   |

**总结**：如果你的后端是以 **自研 Portal 服务（UDP 报文通信）** 为主，不想引入额外的 RADIUS 服务，那么实现 **Portal MAC-Trigger 机制** 是消除手机弹窗延时、提升无感认证成功率最直接有效的方式。只要在 Portal 服务代码中实现对 `Type=9 (REQ_INFO)` 报文的接收并应答 `Type=10 (ACK_INFO)` 即可。