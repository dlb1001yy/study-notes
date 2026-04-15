这是一个非常棘手的情况。**重启数据库就像是在案发现场打扫了一遍卫生**——所有的现场证据（如 `processlist`、锁等待、内存中的实时状态）都随着重启消失了。

在这种“死无对证”的情况下，我们要从**实时排查**转变为**事后取证（日志分析）和埋点监控**。

以下是重启后调查原因的具体步骤：

------

### 第一阶段：事后取证（挖掘残留日志）

既然现场没了，我们就只能看“录像”和“日记”。

#### 1. 检查 MySQL 错误日志 (Error Log)

这是最基础的。虽然它不一定记录每个连接的细节，但它会记录关键的系统级事件。

- **位置：** 通常在 `/var/log/mysqld.log` 或 `/var/lib/mysql/hostname.err`（具体看 `my.cnf` 配置）。
- **找什么：**
  - 搜索关键字 `max_connections`。
  - 查看在报错时间点附近是否有 `Out of memory` (OOM) 记录。有时候连接数过多会导致内存耗尽，系统自动杀掉进程，导致看起来像是连接问题。

#### 2. **关键：** 分析慢查询日志 (Slow Query Log)

这是重启后最有价值的线索。**绝大多数连接数暴涨都是因为慢 SQL 堆积造成的。** 即使数据库重启了，慢查询日志文件通常还在。

- **检查是否开启：**

  SQL

  ```
  SHOW VARIABLES LIKE 'slow_query_log';
  SHOW VARIABLES LIKE 'slow_query_log_file';
  ```

- **如果已开启，如何分析：**

  查看日志文件，关注报错时间点之前的那几分钟。寻找执行时间长且频繁出现的 SQL。

  可以使用 MySQL 自带的工具进行聚合分析：

  Bash

  ```
  # 显示访问次数最多的前 10 条慢 SQL
  mysqldumpslow -s c -t 10 /path/to/your/slow-query.log
  
  # 显示锁定时间最长的前 10 条 SQL
  mysqldumpslow -s l -t 10 /path/to/your/slow-query.log
  ```

  *如果你发现某条 SQL 在那个时间段疯狂出现且执行很慢，那它就是凶手。*

#### 3. 检查应用侧 (Client) 日志

数据库的证据没了，但连接数据库的“受害者”（Java/PHP/Go/Python 应用）还在。

- 去查看应用服务器的日志，搜索 `Connection timed out` 或 `Get connection from data source failed`。
- **重点：** 看应用日志报错的时间点。是突然全部报错（瞬间峰值），还是逐渐报错（累积效应）？这能帮你判断是**突发流量**还是**连接泄露**。

------

### 第二阶段：场景复盘（监控回溯）

如果你有部署监控系统（如 Prometheus+Grafana, Zabbix, Datadog, 或云厂商自带的 RDS 监控），现在是查看历史曲线的时候了。

**回看故障时间点的以下指标：**

1. **QPS/TPS (每秒查询数)：** 如果 QPS 没变，但连接数暴涨 -> 此时通常是数据库**锁死**或**变慢**了。
2. **CPU 使用率：**
   - CPU 飙升 + 连接数飙升 = 复杂计算或缺少索引的 SQL 进来了。
   - CPU 低 + 连接数飙升 = 严重的锁等待（Deadlock 或 Metadata Lock）。
3. **网络流量 (Network I/O)：** 是否有异常的大流量进来？

------

### 第三阶段：未雨绸缪（设下陷阱）

如果以上日志都没开，监控也没装，那这次只能算“吃一堑”。为了防止下次重启后依然“一脸懵”，你现在必须**布置陷阱**，以便下次发生时自动抓取现场。

#### 1. 开启慢查询日志（如果没开）

这是最低成本的监控。

SQL

```
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1; -- 记录超过1秒的SQL
```

#### 2. 编写“抓现场”脚本

写一个简单的 Shell 脚本，每隔几秒检查一次连接数。如果连接数超过阈值（比如 80%），自动把当前的 `processlist` 保存到文件里。

**脚本示例 (Linux Shell):**

你可以把这个脚本放在后台运行（`nohup`）。

Bash

```
#!/bin/bash
# 设定阈值：当连接数超过 800 时触发记录
THRESHOLD=800
# 数据库认证信息
MYSQL_USER="root"
MYSQL_PASS="your_password"

while true; do
    # 获取当前连接数
    CONN=$(mysql -u$MYSQL_USER -p$MYSQL_PASS -N -e "SHOW STATUS LIKE 'Threads_connected'" | awk '{print $2}')
    
    if [ "$CONN" -gt "$THRESHOLD" ]; then
        echo "High connection detected: $CONN at $(date)" >> /tmp/mysql_high_load.log
        
        # 核心：保存案发现场！
        # 1. 保存进程列表（看是谁在卡住）
        mysql -u$MYSQL_USER -p$MYSQL_PASS -e "SHOW FULL PROCESSLIST" > /tmp/processlist_$(date +%F_%H%M%S).log
        
        # 2. 保存 InnoDB 引擎状态（看有没有死锁）
        mysql -u$MYSQL_USER -p$MYSQL_PASS -e "SHOW ENGINE INNODB STATUS\G" > /tmp/innodb_status_$(date +%F_%H%M%S).log
        
        # 稍微休眠一下防止日志刷爆，或者直接退出
        sleep 60
    fi
    sleep 5
done
```

### 总结建议

因为已经重启，**现在最有效的动作是：**

1. 去翻 **Slow Query Log**（如果有）。
2. 去翻 **应用服务器的 Log**，确认故障发生的精确时间。
3. **立刻部署上面的“抓现场”脚本**或开启监控，等待下一次复现。

**你需要我帮你解释如何阅读 `mysqldumpslow` 的输出结果，或者是帮你完善这个监控脚本吗？**