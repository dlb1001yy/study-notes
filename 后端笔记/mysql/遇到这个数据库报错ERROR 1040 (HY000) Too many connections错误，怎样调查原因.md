遇到 **"Too many connections"** 错误时，需要进行系统性调查。以下是详细的排查流程：

## 一、立即诊断（紧急状态）

### 1.1 强制连接以查看状态
```bash
# 使用 root 账户强制连接（跳过连接数限制）
mysql -uroot -p --skip-grant-tables

# 或使用更高的连接优先级
mysql -uroot -p --connect-timeout=30 --protocol=tcp
```

### 1.2 查看当前连接状态
```sql
-- 1. 查看当前连接数（最关键的指标）
SHOW STATUS LIKE 'Threads_connected';
SHOW STATUS LIKE 'Max_used_connections';

-- 2. 查看所有活动连接详情
SHOW PROCESSLIST;
-- 或更详细的版本
SELECT 
    id,
    USER,
    HOST,
    db,
    COMMAND,
    TIME,
    STATE,
    INFO,
    LEFT(INFO, 100) as short_query
FROM information_schema.PROCESSLIST 
ORDER BY TIME DESC
LIMIT 50;

-- 3. 按用户统计连接数
SELECT 
    USER,
    COUNT(*) as connections,
    GROUP_CONCAT(HOST SEPARATOR ', ') as hosts
FROM information_schema.PROCESSLIST 
GROUP BY USER 
ORDER BY connections DESC;

-- 4. 按状态统计连接
SELECT 
    COMMAND,
    COUNT(*) as count,
    AVG(TIME) as avg_time,
    MAX(TIME) as max_time
FROM information_schema.PROCESSLIST 
GROUP BY COMMAND 
ORDER BY count DESC;
```

## 二、根本原因调查

### 2.1 连接泄漏检测
```sql
-- 1. 检查长时间空闲的连接（可能泄漏）
SELECT 
    COUNT(*) as idle_connections,
    AVG(TIME) as avg_idle_time,
    MAX(TIME) as max_idle_time
FROM information_schema.PROCESSLIST 
WHERE COMMAND = 'Sleep' 
AND TIME > 300;  -- 超过5分钟的空闲连接

-- 2. 检查特定应用的连接
SELECT 
    HOST,
    COUNT(*) as connections,
    GROUP_CONCAT(COMMAND) as commands
FROM information_schema.PROCESSLIST 
WHERE USER = 'app_user'  -- 替换为实际应用用户名
GROUP BY HOST;

-- 3. 查找相同来源的大量连接
SELECT 
    SUBSTRING_INDEX(HOST, ':', 1) as client_ip,
    COUNT(*) as connections,
    GROUP_CONCAT(DISTINCT USER) as users
FROM information_schema.PROCESSLIST 
GROUP BY client_ip 
HAVING connections > 10 
ORDER BY connections DESC;
```

### 2.2 检查数据库配置
```sql
-- 1. 查看当前连接限制
SHOW VARIABLES LIKE 'max_connections';
SHOW VARIABLES LIKE 'max_user_connections';
SHOW VARIABLES LIKE 'max_connect_errors';

-- 2. 查看连接超时设置
SHOW VARIABLES LIKE 'wait_timeout';
SHOW VARIABLES LIKE 'interactive_timeout';

-- 3. 查看连接相关状态
SHOW GLOBAL STATUS LIKE '%onn%connections%';
-- 重点关注：
-- Max_used_connections：历史最大连接数
-- Threads_connected：当前连接数
-- Connections：尝试连接总数
-- Aborted_connects：失败的连接尝试
```

### 2.3 生成连接分析报告
```sql
-- 创建连接分析临时表
CREATE TEMPORARY TABLE connection_analysis AS
SELECT 
    NOW() as analysis_time,
    @@max_connections as max_connections,
    (SELECT COUNT(*) FROM information_schema.PROCESSLIST) as current_connections,
    (SELECT VARIABLE_VALUE FROM information_schema.GLOBAL_STATUS 
     WHERE VARIABLE_NAME = 'Max_used_connections') as peak_connections,
    (SELECT COUNT(*) FROM information_schema.PROCESSLIST 
     WHERE COMMAND = 'Sleep') as idle_connections,
    (SELECT COUNT(*) FROM information_schema.PROCESSLIST 
     WHERE COMMAND != 'Sleep' AND TIME > 10) as long_running_connections,
    (SELECT COUNT(*) FROM information_schema.PROCESSLIST 
     WHERE USER NOT IN ('system user', 'event_scheduler')) as user_connections;

-- 查看分析结果
SELECT * FROM connection_analysis;

-- 计算连接使用率
SELECT 
    CONCAT(ROUND(current_connections * 100 / max_connections, 2), '%') as connection_usage,
    CONCAT(ROUND(idle_connections * 100 / current_connections, 2), '%') as idle_percentage
FROM connection_analysis;
```

## 三、应用层调查

### 3.1 连接池配置检查
```bash
# 1. 检查应用配置文件
# 查看 application.properties 或 application.yml
grep -i "datasource\|connection\|pool" application.properties

# 2. 检查 Druid 连接池配置（如果使用）
# 查找 maxActive、minIdle、maxWait 等参数

# 3. 常见的配置问题
# - maxActive 设置过高
# - 没有设置 testWhileIdle 或 testOnBorrow
# - 没有配置 removeAbandoned
```

### 3.2 代码层面检查
```java
// 1. 检查是否有连接未关闭
// 错误示例：没有关闭连接
Connection conn = dataSource.getConnection();
Statement stmt = conn.createStatement();
ResultSet rs = stmt.executeQuery("SELECT * FROM table");
// 缺少 rs.close(); stmt.close(); conn.close();

// 2. 正确示例：使用try-with-resources
try (Connection conn = dataSource.getConnection();
     PreparedStatement pstmt = conn.prepareStatement(sql);
     ResultSet rs = pstmt.executeQuery()) {
    // 处理结果
}

// 3. 检查是否在循环中创建连接
// 错误：每次循环都创建新连接
for (int i = 0; i < 1000; i++) {
    Connection conn = dataSource.getConnection();  // 每次都会获取新连接
    // ...
}
```

### 3.3 监控应用连接池
```java
// 1. 添加连接池监控端点（Spring Boot）
@RestController
@RequestMapping("/monitor")
public class ConnectionMonitorController {
    
    @Autowired
    private DataSource dataSource;
    
    @GetMapping("/connections")
    public Map<String, Object> getConnectionStats() {
        if (dataSource instanceof DruidDataSource) {
            DruidDataSource druidDataSource = (DruidDataSource) dataSource;
            Map<String, Object> stats = new HashMap<>();
            stats.put("activeCount", druidDataSource.getActiveCount());
            stats.put("poolingCount", druidDataSource.getPoolingCount());
            stats.put("maxActive", druidDataSource.getMaxActive());
            stats.put("waitCount", druidDataSource.getWaitCount());
            return stats;
        }
        return Collections.emptyMap();
    }
}
```

## 四、系统层面调查

### 4.1 查看系统资源
```bash
# 1. 检查MySQL进程和内存使用
top -p $(pgrep mysqld)
# 或
ps aux | grep mysqld

# 2. 检查打开文件数限制
ulimit -n
cat /proc/$(pgrep mysqld)/limits | grep open

# 3. 查看网络连接
netstat -an | grep :3306 | wc -l
# 按状态统计
netstat -an | grep :3306 | awk '{print $6}' | sort | uniq -c
```

### 4.2 分析MySQL错误日志
```bash
# 1. 查找错误日志位置
mysql -e "SHOW VARIABLES LIKE 'log_error';"

# 2. 查看最近错误
tail -100 /var/log/mysql/error.log
# 或
grep -i "too many connections\|connection" /var/log/mysql/error.log | tail -50

# 3. 查看慢查询日志（可能有连接占用）
tail -50 /var/log/mysql/slow.log
```

## 五、自动化监控脚本

### 5.1 创建连接监控脚本
```bash
#!/bin/bash
# connection_monitor.sh

MYSQL_USER="root"
MYSQL_PASS="your_password"
THRESHOLD=80  # 报警阈值百分比

# 获取当前连接数和最大连接数
CURRENT_CONN=$(mysql -u$MYSQL_USER -p$MYSQL_PASS -e "SHOW STATUS LIKE 'Threads_connected';" -sN | awk '{print $2}')
MAX_CONN=$(mysql -u$MYSQL_USER -p$MYSQL_PASS -e "SHOW VARIABLES LIKE 'max_connections';" -sN | awk '{print $2}')

# 计算使用率
USAGE_PERCENT=$((CURRENT_CONN * 100 / MAX_CONN))

echo "=== MySQL Connection Report ==="
echo "Time: $(date)"
echo "Current connections: $CURRENT_CONN"
echo "Max connections: $MAX_CONN"
echo "Usage: $USAGE_PERCENT%"

# 如果超过阈值，生成详细报告
if [ $USAGE_PERCENT -gt $THRESHOLD ]; then
    echo "WARNING: Connection usage over $THRESHOLD%!"
    
    # 生成详细报告
    mysql -u$MYSQL_USER -p$MYSQL_PASS <<EOF
    -- 按用户统计
    SELECT 
        USER,
        COUNT(*) as conn_count,
        GROUP_CONCAT(DISTINCT HOST) as hosts
    FROM information_schema.PROCESSLIST 
    GROUP BY USER 
    ORDER BY conn_count DESC;
    
    -- 前10个最老的连接
    SELECT 
        id,
        USER,
        HOST,
        TIME,
        COMMAND,
        LEFT(INFO, 100) as query
    FROM information_schema.PROCESSLIST 
    WHERE COMMAND != 'Sleep' OR TIME > 60
    ORDER BY TIME DESC 
    LIMIT 10;
EOF
fi
```

## 六、常见问题模式识别

### 6.1 识别特定模式
```sql
-- 模式1：应用重启导致的连接峰值
-- 检查是否有大量相同来源的连接同时创建
SELECT 
    HOST,
    COUNT(*) as connections,
    MIN(TIME) as oldest,
    MAX(TIME) as newest
FROM information_schema.PROCESSLIST 
GROUP BY HOST 
HAVING connections > 20;

-- 模式2：连接池配置错误
-- 检查是否有大量空闲连接
SELECT 
    SUM(IF(COMMAND='Sleep' AND TIME>60, 1, 0)) as long_idle,
    SUM(IF(COMMAND='Sleep' AND TIME<=60, 1, 0)) as short_idle,
    SUM(IF(COMMAND!='Sleep', 1, 0)) as active
FROM information_schema.PROCESSLIST;

-- 模式3：慢查询阻塞
-- 检查长时间运行的查询
SELECT 
    id,
    USER,
    TIME,
    STATE,
    LEFT(INFO, 200) as query
FROM information_schema.PROCESSLIST 
WHERE TIME > 30 
ORDER BY TIME DESC;
```

## 七、预防和优化建议

### 7.1 立即缓解措施
```sql
-- 1. 清理无用连接（谨慎操作）
-- 先查看，再决定是否清理
SELECT 
    GROUP_CONCAT(id) as ids_to_kill
FROM information_schema.PROCESSLIST 
WHERE COMMAND = 'Sleep' 
AND TIME > 300 
AND USER = 'app_user';

-- 2. 临时增加连接数
SET GLOBAL max_connections = 2000;
SET GLOBAL max_user_connections = 1000;

-- 3. 优化等待线程
SET GLOBAL thread_cache_size = 100;
```

### 7.2 长期解决方案
1. **优化连接池配置**：
   - 设置合理的 maxActive（通常20-100）
   - 启用连接验证 testWhileIdle
   - 配置连接超时 removeAbandoned

2. **实施连接限制**：
   ```sql
   -- 限制应用用户的最大连接数
   ALTER USER 'app_user'@'%' WITH MAX_USER_CONNECTIONS 50;
   
   -- 限制特定主机的连接数
   -- 需要通过防火墙或代理实现
   ```

3. **实施监控告警**：
   - 当连接数超过80%时发送告警
   - 监控连接增长趋势

## 八、调查结果汇总模板

```markdown
# MySQL连接数超限调查报告

## 基本情况
- 发生时间：YYYY-MM-DD HH:MM:SS
- 当前连接数：XXX/XXX (使用率：XX%)
- 历史峰值：XXX

## 主要发现
1. **连接分布**：
   - 应用用户连接数：XX
   - 系统用户连接数：XX
   - 空闲连接数：XX（超过5分钟：XX）

2. **问题源头**：
   - 主要来源IP：XXX.XXX.XXX.XXX（XX个连接）
   - 主要用户：app_user（XX个连接）
   - 最长运行查询：[查询内容]，运行时间：XXX秒

3. **配置问题**：
   - max_connections：XXX（建议调整为XXX）
   - wait_timeout：XXX秒（建议调整为XXX）

## 根本原因
[填写具体原因，如：应用连接池未正确配置，导致连接泄漏]

## 解决措施
1. 立即措施：[已执行的操作]
2. 短期措施：[未来24小时计划]
3. 长期措施：[永久解决方案]
```

通过以上系统性调查，你可以准确定位连接数超限的根本原因，并采取针对性措施解决。