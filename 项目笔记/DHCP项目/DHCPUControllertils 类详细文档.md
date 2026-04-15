# 一、类概述

类名: DHCPUControllertils 包路径: com.spring.boot.dhcp.handler.v4.business 功能定位: DHCPv4 协议中 IP 地址分配策略的核心业务处理工具类

## 1.1 核心职责

该类负责处理 DHCP 请求的完整业务流程，包括：
VLAN 类型识别与处理（受控 VLAN / 开放 VLAN）
IP 地址分配策略执行
租期管理
多重验证机制（设备合法性、指纹认证、地址段校验等）
支持业务模式和逃生模式双模式运行

## 1.2 依赖组件

- RedisUtils: Redis 缓存操作工具
- VlanService: VLAN 数据服务
- VerifyUtils: 验证工具类
- RestFullUtils: HTTP 请求工具
- AccessNetworkService: 接入网络服务
- IpUtil: IP 地址工具类
- PropertyUtils: 配置属性工具
- VlanIpresourceService: VLAN IP 资源服务

# 二、核心方法详解

## 2.1 undercontrolVlan - 受控 VLAN 处理

方法签名:

```Java
public ResponseResult undercontrolVlan(TypeUtils vlanType, TypeUtils packetType, 
    VlanEntity vlanEntity, String mac, JSONObject json, String giaddr, 
    boolean relay, String uuid)

```

参数说明: 

| 参数 | 类型 | 说明 |
| ---- | ---- | ---- |
| vlanType | TypeUtils | VLAN 类型（0=受控，1=开放） |
| packetType | TypeUtils | 数据包类型（1=Discover，2=Request） |
| vlanEntity | VlanEntity | VLAN 实体对象（包含 IP、网关、DNS 等） |
| mac  | String | 客户端 MAC 地址 |
| json | JSONObject | DHCP 请求报文解析后的 JSON 对象 |
| giaddr | String | DHCP 中继网关地址 |
| relay | boolean | 是否为中继模式（true=非 0，false=0） |
| uuid | String | 请求唯一标识符 |

处理流程:

### 步骤 1: 获取租期配置

```Java
// 从 Redis 获取保留用户租期配置（格式：天;小时;分钟）
String renttime = redisUtils.getField("DHCPParameter:baoliurenttime", "baoliurenttime");
// 转换为秒数
int time = d * 24 * 60 * 60 + h * 60 * 60 + m * 60;

```

### 步骤 2: 获取 IP 地址信息

调用 getIPinfo() 方法按优先级获取 IP：
保留地址 (baoliu) - 绑定给特定 MAC 的 IP
租用地址 (zuyong) - 之前已分配的 IP
空闲地址 (kongxian) - 可用 IP 池

### 步骤 3: Discover/Request差异化处理

```Java
if (packetType == TypeUtils.Request) {
    // Request 报文：无 IP 时返回 NAK（success=false）
    if (ObjectUtils.isEmpty(jsonObject)) {
        return ResponseResult.SUCCESS("不下发 IP 地址", false);
    }
} else {
    // Discover 报文：无 IP 时不响应（直接返回 FAILED）
    if (ObjectUtils.isEmpty(jsonObject)) {
        return ResponseResult.FAILED("无 IP 地址信息");
    }
}

```

### 步骤 4: 组装响应数据

```Java
result.put("mac", mac);                    // MAC 地址
result.put("vipaddress", vipaddress);      // VLAN IP 地址
result.put("ipaddress", ipaddress);        // 分配的 IP
result.put("mask", vmask);                 // 子网掩码
result.put("gateway", vgateway);           // 网关
result.put("dns", vdns);                   // DNS
result.put("type", type);                  // IP 状态类型
result.put("vlanType", vlanType.getCode());// VLAN 类型
result.put("hostname", hostname);          // 终端名称

// 如果是租用类型，设置租期时间
if (TypeUtils.LEASE.getCode() == type) {
    result.put("starttime", new Date());
    result.put("leasetime", nowTime.getTime());
}

```

### 步骤 5: 执行验证

调用 verify() 方法进行多层验证：

- 设备合法性校验
- 指纹认证
- 地址段一致性检查
- 续租地址校验

返回值:

- ResponseResult.SUCCESS() - 验证通过，可下发 IP
- ResponseResult.FAILED() - 验证失败，拒绝分配

## 2.2 openVlan - 开放 VLAN 处理

方法签名:

```Java
public ResponseResult openVlan(TypeUtils vlanType, TypeUtils packetType, 
    VlanEntity vlanEntity, String mac, JSONObject json, String giaddr, 
    boolean relay, String uuid)

```

与受控 VLAN 的区别:
| 特性 | 受控 VLAN | 开放 VLAN |
| ---- | --------- | --------- |
|租期配置|baoliurenttime|renttime|
|租期设置|仅 LEASE 类型设置|所有类型都设置|
|Redis 存储|不存储租用关系|存储到 zuyong:|
|空闲地址分配|不支持|支持（从空闲池获取）|

关键代码差异:

```Java
// 开放 VLAN 会将租用关系存入 Redis
redisUtils.setMap("zuyong:" + vipaddress, mac, jsonObject.toJSONString());

// 开放 VLAN 始终设置租期时间
result.put("starttime", new Date());
result.put("leasetime", nowTime.getTime());

```

## 2.3 verify - 综合验证方法

验证流程:

### 阶段 1: 逃生模式判断

```Java
String isEscape = redisUtils.getField("DHCPServiceModel:isEscape", "isEscape");
if ("1".equals(value)) {
    return null; // 逃生模式跳过所有验证
}
```

### 阶段 2: 非法设备校验

```Java
boolean isIllegaldevice = verifyUtils.Illegaldevice(json);
if (!isIllegaldevice) {
    return ResponseResult.FAILED("非法设备");
}
```

### 阶段 3: 指纹认证

```Java
String isFingerprintValue = redisUtils.getField("DHCPParameter:isFingerprint", "isFingerprint");
if ("ON".equals(isFingerprintValue)) {
    // 调用外部指纹验证接口
    String response = restFullUtils.POST_FORM(url, json);
    JSONObject object = JSONObject.parseObject(response);
    if (!object.getBooleanValue("success")) {
        if (packetType == TypeUtils.Request) {
            return ResponseResult.SUCCESS("指纹认证失败", false); // 返回 NAK
        } else {
            return ResponseResult.FAILED("指纹认证失败"); // Discover 不响应
        }
    }
}
```

### 阶段 4: Request 报文专项验证

#### 4.1 全局地址段检查

```Java
JSONObject isenableJsonObje = JSONObject.parseObject(
    redisUtils.getField("DHCPParameter:isenable", "isenable")
);
if (isenableJsonObje.getIntValue("value") == 2) {
    return ResponseResult.SUCCESS("全局地址段禁用", false);
}

```

#### 4.2 网关地址段存在性验证

```Java
long iptolong = ipUtil.ipToLong(giaddr);
VlanIpresourceEntity entity = new VlanIpresourceEntity();
entity.setLongip(String.valueOf(iptolong));
int count = vlanIpresourceService.selectVlanIpresourceByLongIp(entity);
if (count == 0) {
    return ResponseResult.SUCCESS("不存在包含网关的地址段", false);
}

```

#### 4.3 续租地址一致性校验

##### 场景 A: 直连模式（relay=false）

```java
if (!relay) {
    if (vlanType == TypeUtils.UNDERCONTROLVLAN) {
        // 检查是否同一地址段
        JSONObject jsonObject = addressField(mac, addressfield);
        if (!jsonObject.getBooleanValue("isaddressField")) {
            return ResponseResult.SUCCESS("分配地址段与请求地址段不一致", false);
        }
        
        // 检查续租地址与分配地址是否相同
        String ciaddr = json.getString("ciaddr");
        if (!ciaddr.equals(ipaddress)) {
            return ResponseResult.SUCCESS("续租地址与分配地址不一致", false);
        }
    }
}

```

##### 场景 B: 中继模式（relay=true）

```Java
if (relay) {
    // 获取 Option 50（请求的 IP 地址）
    JSONObject option50 = optionsjson.getJSONObject("50");
    String clientipAddress = option50.getString("ipAddress");
    
    String ciaddr = json.getString("ciaddr");
    if ("0.0.0.0".equals(ciaddr) || ObjectUtils.isEmpty(ciaddr)) {
        if (!ipaddress.equals(clientipAddress)) {
            return ResponseResult.SUCCESS("续租地址与分配地址不一致", false);
        }
    }
}

```

## 2.4 getIPinfo - IP 地址获取策略

方法签名:

```Java
public JSONObject getIPinfo(TypeUtils vlanType, String vipaddress, 
    String mac, String vgateway, String vdns, String uuid)

```

IP 分配优先级:

┌─────────────────────────────────────┐
│   1. 保留地址 (baoliu:vipaddress)   │ ← 最高优先级
│      状态：BINDING (2)              │
└─────────────────────────────────────┘
                ↓ 未找到
┌─────────────────────────────────────┐
│   2. 租用地址 (zuyong:vipaddress)   │ ← 续租场景
│      状态：LEASE (4)                │
└─────────────────────────────────────┘
                ↓ 未找到（仅开放 VLAN）
┌─────────────────────────────────────┐
│   3. 空闲地址 (kongxian:vipaddress) │ ← 首次分配
│      状态：LEASE (4)                │
│      操作：lPop 弹出第一个元素       │
└─────────────────────────────────────┘

逃生模式特殊处理:

```Java
String isEscape = redisUtils.getField("DHCPServiceModel:isEscape", "isEscape");
if ("1".equals(value)) {
    // 逃生模式只从保留地址分配
    if (ObjectUtils.isEmpty(ipinfo)) {
        return null; // 无绑定 IP 则不分配
    }
    return result;
}

```

Redis 数据结构:

- baoliu:{vlanIP} - Hash 结构，存储 MAC→IP 绑定关系
- zuyong:{vlanIP} - Hash 结构，存储 MAC→租用 IP 关系
- kongxian:{vlanIP} - List 结构，存储可用 IP 列表

## 2.5 addressField - 地址段一致性校验

功能: 验证终端请求的网关地址段与分配的 IP 地址是否在同一个网段
处理逻辑:

```Java
public JSONObject addressField(String mac, String addressfield) {
    // addressfield 格式示例："192.168.1.0/24"
    
    // 查询终端是否已入网
    AccessNetworkEntity entity = new AccessNetworkEntity();
    entity.setMac(mac);
    entity.setAddressfield(addressfield);
    int count = accessNetworkService.getAccessNetWorkCountByMac(entity);
    
    if (count > 0) {
        // 已入网，查询该 MAC 在此地址段的 IP
        Map<String, Object> mapObj = accessNetworkService.getIpAddressByMac(parameter);
        if (!ObjectUtils.isEmpty(mapObj)) {
            jsonObject.put("ipaddress", mapObj.get("ipaddress"));
            // isaddressField 默认为 true
        } else {
            jsonObject.put("isaddressField", false);
        }
    }
    return jsonObject;
}

```

应用场景:

- 受控 VLAN 续租时防止跨网段分配
- 确保终端始终在同一 subnet 内获取 IP

## 2.6 checkmacOffer - IP 地址下发验证

功能: 调用外部接口确认是否应该给该 MAC 地址分配 IP
配置项:

- DHCPParameter:ischeckmacoffer - 开关配置（ON/OFF）
- 支持两种接口类型：anyi（安易）或 nccs（吴海龙）

调用方式:

```Java
if ("anyi".equals(type)) {
    checkMacOfferResult = restFullUtils.POST_FORM(url, json);
} else {
    checkMacOfferResult = restFullUtils.POST_JSON(url, json);
}

```

返回结果:

```
{
    "success": true/false,
    "msg": "说明信息"
}

```

## 2.7 getVlanIp - 网关转 VLAN IP

功能: 将网关地址转换为 VLAN 网络地址（最后一段置为 0）
示例:

```
Input:  "192.168.1.100"
Output: "192.168.1.0"
```

实现原理:

```
String[] giaddrArr = giaddr.split("\\.");
stringBuffer.append(giaddrArr[0]);  // 192
stringBuffer.append(".");
stringBuffer.append(giaddrArr[1]);  // 168
stringBuffer.append(".");
stringBuffer.append(giaddrArr[2]);  // 1
stringBuffer.append(".");
stringBuffer.append("0");           // 0
```

# 三、IP 地址状态类型

系统定义了 7 种 IP 地址状态（TypeUtils 枚举）:
| Code | 常量名 | 说明 | 使用场景 |
| ---- | ------ | ---- | -------- |
|0|GATEWAY|网关|VLAN 网关地址|
|1|EXCLUDE|排除|排除在分配范围外的地址|
|2|BINDING|绑定|MAC 地址绑定的保留 IP|
|3|LEISURE|空闲|待分配的可用 IP|
|4|LEASE|租用|已分配给终端的 IP|
|5|BADADDRESS|冲突|检测到地址冲突|
|6|OTHER|其他|其他特殊情况|

# 四、业务模式与逃生模式

## 4.1 业务模式（默认）

配置: DHCPServiceModel:isEscape = "0"
特点:

- ✅ 全流程验证
- ✅ 设备合法性检查
- ✅ 指纹认证
- ✅ 地址段一致性校验
- ✅ 续租地址验证

## 4.2 逃生模式

配置: DHCPServiceModel:isEscape = "1"
特点:

- ⚡ 简化验证流程
- ⚡ 仅从保留地址分配 IP
- ⚡ 跳过指纹认证
- ⚡ 跳过地址段校验
- ⚡ 快速恢复 DHCP 服务

应用场景:

- 外部认证服务不可用时
- 网络故障需要紧急恢复时
- 系统性能优化需求

# 五、Redis 键值设计

## 5.1 配置类

| Key  | 说明 | 值格式 |
| ---- | ---- | ------ |
|DHCPParameter:baoliurenttime|保留用户租期|{value: "天;小时;分钟"}|
|DHCPParameter:renttime|普通用户租期|{value: "天;小时;分钟"}|
|DHCPParameter:isFingerprint|指纹开关|{value: "ON/OFF"}|
|DHCPParameter:ischeckmacoffer|下发验证开关|{value: "ON/OFF"}|
|DHCPServiceModel:isEscape|服务模式|{value: "0/1"}|

## 5.2 数据类

| Key  | 类型 | 说明 |
| ---- | ---- | ---- |
|baoliu:{vlanIP}|Hash|MAC → 保留 IP 映射|
|zuyong:{vlanIP}|Hash|MAC → 租用 IP 映射|
|decline:{vlanIP}|Hash|冲突 IP 记录|
|kongxian:{vlanIP}|List|空闲 IP 列表|

# 六、典型业务流程

## 6.1 Discover 报文处理流程

客户端发送 Discover
    ↓
BaseV4.handler() 解析报文
    ↓
提取 MAC、giaddr、Options
    ↓
DHCPBaseHandler.dispatcher() 分发
    ↓
DiscoverProcessorHandler 处理
    ↓
判断 VLAN 类型
    ├─ 受控 VLAN → undercontrolVlan()
    └─ 开放 VLAN → openVlan()
    ↓
获取 IP 地址（保留 > 租用 > 空闲）
    ↓
验证流程（设备/指纹/地址段）
    ↓
成功 → ResponseDiscoverHandler 构建 Offer
失败 → 丢弃或不响应

## 6.2 Request 报文处理流程

客户端发送 Request
    ↓
BaseV4.handler() 解析报文
    ↓
DHCPBaseHandler.dispatcher() 分发
    ↓
RequestProcessorHandler 处理
    ↓
判断 VLAN 类型并处理
    ↓
获取 IP 地址
    ↓
验证流程
    ├─ 逃生模式 → 跳过验证
    ├─ 设备合法性 → 失败返回 NAK
    ├─ 指纹认证 → 失败返回 NAK
    ├─ 全局地址段 → 禁用返回 NAK
    ├─ 地址段一致性 → 不一致返回 NAK
    └─ 续租地址校验 → 不一致返回 NAK
    ↓
成功 → ResponseRequestHandler 构建 ACK
失败 → 构建 NAK

# 七、异常处理机制

## 7.1 IP 地址冲突处理

```
// 检查 decline 表中的冲突记录
String ipinfo = redisUtils.getField("decline:" + vipaddress, mac);
if (!ObjectUtils.isEmpty(ipinfo)) {
    return ResponseResult.FAILED("IP 地址《" + ipaddress + "》冲突");
}

```

## 7.2 无可用 IP 处理

```
if (ObjectUtils.isEmpty(getIPinfo)) {
    // Discover: 不响应
    return ResponseResult.FAILED("无 IP 地址信息");
    
    // Request: 返回 NAK
    return ResponseResult.SUCCESS("不下发 IP 地址", false);
}

```

## 7.3 验证失败分级处理

- Discover 阶段: 直接丢弃，不响应
- Request 阶段: 返回 NAK 报文，告知客户端重新申请

# 八、性能优化点

## 8.1 Redis 缓存策略

- 使用 Hash 结构存储 MAC-IP 映射，O(1) 查询
- 使用 List 结构管理空闲 IP 池，支持快速分配
- 配置参数集中缓存，减少数据库查询

## 8.2 差异化处理

- Discover 阶段进行预验证，提前过滤非法请求
- Request 阶段进行完整验证，确保分配准确性
- 逃生模式降级服务，保障基本功能

## 8.3 日志追踪

- 使用 UUID 标识每个请求链路
- 关键节点记录详细日志
- 支持 debug/info 级别切换

# 九、扩展性与维护

## 9.1 新增验证规则

在 verify() 方法中添加新的验证逻辑：

```
// 新增验证点
ResponseResult newVerify = newValidator.validate(json);
if (newVerify != null) {
    return newVerify;
}

```

## 9.2 支持新 VLAN 类型

1. 在 TypeUtils 枚举中添加新类型
2. 新增对应的处理方法（如 hybridVlan()）
3. 在处理器中根据类型路由到新方法

## 9.3 外部接口适配

- 通过 propertyUtils.getFingerprintType() 选择接口类型
- 支持 FORM/JSON 两种提交方式
- 统一的响应结果解析

# 十、总结

DHCPUControllertils 是 DHCPv4 地址分配的核心业务类，实现了：
✅ 完整的 DHCP 协议支持: Discover/Offer/Request/ACK/NAK

✅ 灵活的 VLAN 管理: 受控/开放双模式 

✅ 智能 IP 分配: 保留 > 租用 > 空闲三级策略 

✅ 多重安全验证: 设备/指纹/地址段多层防护 

✅ 高可用设计: 业务/逃生双模式切换 

✅ 可扩展架构: 模块化验证、可插拔接口
该类的设计体现了企业级 DHCP 服务器的核心能力：安全性、可靠性、灵活性。
