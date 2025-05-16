# Java问题记录

## Illegal key size or default parameters

java.security.InvalidKeyException: Illegal key size or default parameters

使用AES加密时，当密钥大于128时，代码会抛出java.security.InvalidKeyException: Illegal key size or default parameters

Illegal key size or default parameters是指密钥长度是受限制的，java运行时环境读到的是受限的policy文件。文件位于${java_home}/jre/lib/security

这种限制是因为美国对软件出口的控制。

解决办法：

去掉这种限制需要下载Java Cryptography Extension (JCE) Unlimited Strength Jurisdiction Policy Files.

下载包的readme.txt 有安装说明。就是替换${java_home}/jre/lib/security/ 下面的local_policy.jar和US_export_policy.jar

https://www.oracle.com/technetwork/java/javase/downloads/jce-all-download-5170447.html

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2041294-20221118154954618-742396840.png)

### java 获取客户端的真实ip

在Java中获取客户端的真实IP地址通常涉及到处理HTTP请求。由于HTTP请求在通过网络传输时可能会经过多个代理服务器，直接从HTTP请求头中获取到的IP地址可能是最后一个代理服务器的IP地址，而不是用户的原始IP地址。为了获取用户的真实IP地址，你可以采用以下几种方法：

### 1. 使用HTTP请求头

大多数情况下，你可以从HTTP请求头中获取到用户的原始IP地址。这通常是通过`X-Forwarded-For`（XFF）头实现的，这个头可以被中间代理服务器添加，用以标识原始请求者的IP地址。你可以通过以下方式获取这个头：

```java
import javax.servlet.http.HttpServletRequest;
 
public String getClientIp(HttpServletRequest request) {
    String ipAddress = request.getHeader("X-Forwarded-For");
    if (ipAddress == null || ipAddress.isEmpty() || "unknown".equalsIgnoreCase(ipAddress)) {
        ipAddress = request.getHeader("Proxy-Client-IP");
    }
    if (ipAddress == null || ipAddress.isEmpty() || "unknown".equalsIgnoreCase(ipAddress)) {
        ipAddress = request.getHeader("WL-Proxy-Client-IP");
    }
    if (ipAddress == null || ipAddress.isEmpty() || "unknown".equalsIgnoreCase(ipAddress)) {
        ipAddress = request.getRemoteAddr();
    }
    return ipAddress;
}
```

### 2. 配置反向代理服务器

如果你使用的是反向代理（如Nginx或Apache），你可以在代理服务器上配置将真实客户端的IP地址传递给后端应用。例如，在Nginx中，你可以在配置文件中添加如下指令：

```conf
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
```

这样，`X-Real-IP`头将包含原始请求者的IP地址。你可以像处理`X-Forwarded-For`头一样处理这个头。

### 3. 直接从`X-Real-IP`头获取

如果配置了`X-Real-IP`头，你可以直接从请求中获取这个头：

```java
String ipAddress = request.getHeader("X-Real-IP");
if (ipAddress == null || ipAddress.isEmpty() || "unknown".equalsIgnoreCase(ipAddress)) {    
	ipAddress = request.getRemoteAddr(); // 备用方案
}
```

### 注意事项：

1. **安全性**：直接信任`X-Forwarded-For`或类似头可能导致安全风险，因为这些头可以被伪造。确保你的应用在信任这些头之前进行了适当的验证。例如，你可以检查这些头的值是否在你的预期网络范围内。

2. **配置检查**：确保你的网络配置（包括任何中间代理服务器）正确配置了传递这些头。错误的配置可能导致无法正确获取真实的客户端IP。

3. **多级代理**：如果存在多级代理，`X-Forwarded-For`头可能包含多个IP地址，它们之间用逗号分隔。你可能需要解析这个头以获取第一个（最接近客户端的）IP地址。例如：

   `String forwardedIps = request.getHeader("X-Forwarded-For");if (forwardedIps != null) {    return forwardedIps.split(",")[0]; // 获取第一个IP地址}`

通过上述方法，你可以较为准确地获取到客户端的真实IP地址。

## 使用Druid连接池获取mysql数据库连接时报GetConnectionTimeoutException的解决方法

### **错误日志如下：**

```
nested exception is org.apache.ibatis.exceptions.PersistenceException: 
### Error querying database. Cause: org.springframework.jdbc.CannotGetJdbcConnectionException: Failed to obtain JDBC Connection; nested exception is com.alibaba.druid.pool.GetConnectionTimeoutException: wait millis 3000, active 9, maxActive 200, creating 1, createElapseMillis 2866, createErrorCount 2737
### The error may exist in com/xxx/sass/mapper/LoginMapper.java (best guess)
### The error may involve com./xxx/sass/mapper/LoginMapper.queryUserByNo
### The error occurred while executing a query
### Cause: org.springframework.jdbc.CannotGetJdbcConnectionException: Failed to obtain JDBC Connection; nested exception is com.alibaba.druid.pool.GetConnectionTimeoutException: wait millis 3000, active 9, maxActive 200, creating 1, createElapseMillis 2866, createErrorCount 2737
```

### **错误日志分析及解决方案**

### **错误摘要**

- **异常类型**: JDBC 连接超时（`GetConnectionTimeoutException`）
- **关键信息**:
  - `wait millis 3000`: 获取连接等待超时时间为 3 秒
  - `active 9`: 当前活跃连接数 9
  - `maxActive 200`: 连接池最大允许 200 个连接
  - `createElapseMillis 2866`: 创建单个连接耗时约 2.8 秒
  - `createErrorCount 2737`: 连接创建失败次数高达 2737 次
- **根因**: 应用从 Druid 连接池获取数据库连接时超时，且创建新连接耗时过长，导致连接池无法及时分配可用连接。
- - *

#### **可能原因及排查方向**

##### **1. 数据库连接池配置不当**

- 数据库服务可能未启动或者出现故障，导致无法建立连接。

```
sudo systemctl status mysql  # 查看 MySQL 服务状态
sudo systemctl start mysql   # 若未启动，启动 MySQL 服务
```

##### **2. 数据库连接池配置不当**

- **问题表现**:

  - 连接池初始化连接数（`initialSize`）过小，突发流量时来不及创建新连接。
  - 连接池最大等待时间（`maxWait`）设置过短（默认 -1 表示无限等待，但日志显示配置为 3000ms）。
  - 连接泄漏导致活跃连接未释放，耗尽连接池资源。

- **检查项**:

  ```
  # Druid 连接池关键配置示例
  spring.datasource.druid.initialSize=10      # 初始连接数
  spring.datasource.druid.minIdle=10          # 最小空闲连接
  spring.datasource.druid.maxActive=200       # 最大连接数
  spring.datasource.druid.maxWait=3000        # 获取连接最大等待时间（日志中触发此处超时）
  spring.datasource.druid.validationQuery=SELECT 1  # 连接有效性检查 SQL
  ```

- **优化建议**:

  - **增大初始连接数**:

    ```
    spring.datasource.druid.initialSize=20
    spring.datasource.druid.minIdle=20
    ```

  - **延长等待时间**:

    ```
    spring.datasource.druid.maxWait=10000  # 调整为 10 秒（生产环境慎用过长等待）
    ```

  - **启用泄漏检测**:

    ```
    spring.datasource.druid.removeAbandoned=true          # 自动回收泄漏连接
    spring.datasource.druid.removeAbandonedTimeout=300    # 连接超过 300 秒未关闭则回收
    spring.datasource.druid.logAbandoned=true             # 记录泄漏日志
    ```

- - *

##### **3. 数据库服务器性能瓶颈**

- **问题表现**:

  - 创建连接耗时过长（`createElapseMillis 2866`），可能因数据库 CPU、内存、磁盘 I/O 过载。
  - 数据库网络延迟高或防火墙策略限制。

- **排查步骤**:

  1. **监控数据库资源使用率**:

     ```
     # Linux 系统检查 CPU、内存、磁盘
     top -c          # 实时资源占用
     iostat -dx 1    # 磁盘 I/O
     netstat -ant | grep <数据库端口>  # 连接数统计
     ```

  2. **检查数据库最大连接数限制**:

     ```
     -- MySQL 查看最大连接数
     SHOW VARIABLES LIKE 'max_connections';
     ```

     确保 `max_connections` > Druid 的 `maxActive`。

  3. **测试数据库网络延迟**:

     ```
     telnet <数据库IP> 3306      # 检查端口连通性
     traceroute <数据库IP>       # 跟踪路由延迟
     ```

- **优化建议**:

  - 升级数据库硬件或优化慢查询。
  - 调整数据库连接参数（如 MySQL 的 `wait_timeout`）。
  - 确保数据库与应用服务器位于同一内网，减少网络延迟。

- - *

##### **4. 连接泄漏（未正确关闭连接）**

- **问题表现**:

  - 应用代码中未在 finally 块关闭 `Connection`、`Statement`、`ResultSet`。
  - 异常分支未处理连接释放。

- **排查方法**:

  1. **启用 Druid 监控页面**:

     ```
     spring.datasource.druid.stat-view-servlet.enabled=true
     spring.datasource.druid.stat-view-servlet.url-pattern=/druid/*
     ```

     访问 `http://<应用IP>:<端口>/druid`，查看 **连接池** 和 **SQL 监控** 页签，分析活跃连接堆栈。

  2. **日志分析**:   启用连接泄漏日志后，检查是否有 `abandoned connection` 警告。

- **修复方案**:

  - **代码审查**: 确保所有数据库操作均使用 `try-with-resources` 或 `finally` 块关闭资源。

    ```
    try (Connection conn = dataSource.getConnection();
         PreparedStatement stmt = conn.prepareStatement(sql);
         ResultSet rs = stmt.executeQuery()) {
        // 业务逻辑
    }  // 自动关闭资源
    ```

  - **增加连接池回收策略**: 如上述 `removeAbandoned` 配置。

- - *

##### **5. 其他可能原因**

- **数据库驱动不兼容**:   检查驱动版本是否与数据库版本匹配（如 MySQL 8.x 需使用 `com.mysql.cj.jdbc.Driver`）。
- **防火墙或安全组拦截**:   确保数据库端口（如 3306）在安全组中放行。
- **DNS 解析延迟**:   若数据库地址使用域名，尝试改用 IP 或检查 DNS 配置。
- - *

#### **紧急恢复措施**

1. **重启应用**: 临时释放连接池资源。
2. **数据库重启**: 若数据库僵死，立即重启并检查日志（如 MySQL 错误日志 `/var/log/mysql/error.log`）。
3. **限流降级**: 使用 Sentinel 或 Hystrix 对数据库访问限流，避免雪崩。

#### **总结建议**

1. **优化连接池配置**: 调整 `initialSize`、`minIdle`、`maxWait`，启用泄漏检测。
2. **数据库性能调优**: 监控资源使用率，优化慢查询。
3. **代码审查**: 确保所有数据库连接正确关闭。
4. **网络排查**: 确保低延迟、高带宽的内网通信。

通过以上方法，应该能够定位并解决 Failed to obtain JDBC Connection 异常。如果问题仍然存在，建议查看[数据库服务器](https://so.csdn.net/so/search?q=数据库服务器&spm=1001.2101.3001.7020)的日志文件，以获取更多的错误信息。
