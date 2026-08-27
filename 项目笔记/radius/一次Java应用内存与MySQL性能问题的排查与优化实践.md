# 一次 Java 应用内存与 MySQL 性能问题的排查与优化实践

## 背景

某系统运行过程中发现 JVM 堆内存中积累了大量的 JDBC 绑定参数对象（`NativeQueryBindValue`、`JdbcParameterString` 等），同时数据库响应缓慢，频繁出现锁等待和死锁。本文记录了完整的排查过程，包括 JVM 堆分析、数据库监控、慢 SQL 定位以及最终的优化方案。

---

## 一、问题现象

### 1. JVM 堆内存异常

通过 `jcmd` 查看堆直方图，发现以下对象数量异常庞大：

```text
 num     #instances         #bytes  class name
----------------------------------------------
   2:        827034       66162720  com.mysql.cj.NativeQueryBindValue
   9:        575487        9207792  com.alibaba.druid.proxy.jdbc.JdbcParameterString
  11:            80        4963736  [Lcom.alibaba.druid.proxy.jdbc.JdbcParameter;
  13:            83        3311448  [[B
```

进程 RSS 约 5.2 GB，但通过 `jstat -gcutil` 发现堆使用率并不高（老年代仅 9%），说明这些对象是缓存或堆积而非内存泄漏。

### 2. 数据库响应缓慢

应用频繁出现卡顿，`SHOW ENGINE INNODB STATUS` 显示存在死锁和长事务，`SHOW FULL PROCESSLIST` 观察到大量 `Sleep` 连接，部分连接空闲时间长达数小时。

---

## 二、排查过程

### 1. JVM 堆分析

- 堆直方图显示大量 MySQL 驱动和 Druid 代理的绑定参数对象，且存在超大数组（单个数组约 60KB，可能包含上千个参数）。
- 结合 Druid 配置，发现开启了 `poolPreparedStatements=true`，且 `max-pool-prepared-statement-per-connection-size=20`，导致大参数列表的 `PreparedStatement` 被缓存。
- 通过 InnoDB Monitor 和 Performance Schema 确认应用存在超大批量插入（`INSERT INTO ... VALUES (...), (...), ...` 一次插入数百行），进一步印证了绑定参数对象堆积的来源。

### 2. 数据库监控与慢查询分析

使用 MySQL 自带的 `performance_schema` 和 `sys` 库定位慢 SQL：

#### 2.1 执行时间最长的 SQL

```sql
SELECT SCHEMA_NAME, DIGEST_TEXT, COUNT_STAR,
       ROUND(AVG_TIMER_WAIT/1000000000,2) AS AVG_MS,
       ROUND(MAX_TIMER_WAIT/1000000000,2) AS MAX_MS
FROM performance_schema.events_statements_summary_by_digest
ORDER BY MAX_TIMER_WAIT DESC LIMIT 10;
```

结果展示：

| SQL 摘要                                                    | 执行次数 | 平均耗时 | 最大耗时 | 总耗时 |
| ----------------------------------------------------------- | -------: | -------: | -------: | -----: |
| `DELETE FROM loginfo WHERE logtime < ...`                   |   30,084 |   45.09s |  460.59s | 2.24周 |
| `DELETE FROM radiuslog WHERE DATE < ?`                      |   11,965 | 941.20ms |  755.42s |  3.13h |
| `SELECT SQL_NO_CACHE * FROM loginfo`                        |        9 |   56.22s |   72.92s |  8.43m |
| `SELECT a.*, b.vlan_id ... FROM IPResource a LEFT JOIN ...` |  350,407 | 807.22ms |   11.22s |  3.27d |

#### 2.2 全表扫描最多的 SQL

```sql
SELECT * FROM sys.statements_with_full_table_scans;
```

重点对象：
- `macfactor` 表按 `mac_str` 查询，执行 962 万次，全部全表扫描，累计检查 3796 亿行。
- `IPResource`、`SwitchPort` 等表在 JOIN 时缺少索引，导致全表扫描。
- 每日定时全量导出（`SELECT SQL_NO_CACHE * FROM ...`）扫描千万行数据，加剧 I/O 压力。

#### 2.3 锁等待与死锁

InnoDB Monitor 捕获到死锁实例，两个事务分别执行：
- `DELETE FROM checklogreleday WHERE checkLog_id NOT IN (SELECT ...)`
- `DELETE FROM checklogday WHERE mac='...' AND log_time < ...`

死锁原因是两个事务互相等待对方持有的行锁。此外，一个超大 `INSERT INTO authenticationuser` 事务持有 1106 个行锁，导致其他写操作阻塞。

---

## 三、根因分析

### 1. JVM 绑定参数对象堆积

- **Druid PSCache 缓存了超大参数列表的 PreparedStatement**  
  配置 `pool-prepared-statements=true` 且 `max-pool-prepared-statement-per-connection-size=20`，使得包含数千个 `?` 的 SQL 语句（例如批量插入或大 `IN` 查询）被缓存，其内部的 `JdbcParameter[]`、`BindValue[]` 等数组长期驻留内存。

- **应用代码使用超大批量操作**  
  从 InnoDB Monitor 看到单条 `INSERT` 语句包含数百甚至上千个 `VALUES`，这正是 `NativeQueryBindValue` 和 `JdbcParameterString` 实例数量巨大的直接原因。

### 2. 数据库性能瓶颈

- **关键索引缺失**  
  `macfactor.mac_str`、`loginfo.logtime`、`radiuslog.DATE` 以及多个 JOIN 字段（如 `IPResource.vlan_id`、`SwitchPort.switch_id`）均无索引，导致全表扫描和大量行锁。

- **大删除操作未拆分**  
  `DELETE FROM loginfo` 一次删除数百万行，长时间持有大量行锁，造成锁等待和死锁，同时产生大量 undo 日志。

- **连接池管理不善**  
  Druid 未开启 `removeAbandoned`，且部分连接长期空闲（`Sleep` 状态超过 6 小时），疑似连接泄漏。实际 `max-active=20` 但 `SHOW PROCESSLIST` 显示 57 个连接，说明存在多个数据源的连接池累加，且回收不及时。

- **定时全量导出任务**  
  每天凌晨执行 `SELECT SQL_NO_CACHE * FROM 大表`，扫描数千万行数据，占用大量 I/O 和 CPU。

---

## 四、优化方案与实施

### 1. 数据库索引优化（最高优先级）

立即添加以下索引：

```sql
-- macfactor 表
ALTER TABLE anyikongku.macfactor ADD INDEX idx_mac_str (mac_str);

-- 日志表时间字段
ALTER TABLE anyikongku.loginfo ADD INDEX idx_logtime (logtime);
ALTER TABLE radius.radiuslog ADD INDEX idx_date (DATE);

-- JOIN 字段
ALTER TABLE anyikongku.IPResource ADD INDEX idx_vlan_id (vlan_id);
ALTER TABLE anyikongku.SwitchPort ADD INDEX idx_switch_id (switch_id);
-- 其他关联字段根据实际情况添加
```

### 2. 拆分大事务与批量操作

- **控制批量插入大小**：每次 `INSERT` 或 `addBatch` 不超过 200 条记录。
- **大删除分批执行**：
  ```sql
  DELETE FROM loginfo WHERE logtime < '2026-08-01' LIMIT 1000;
  -- 循环执行，间隔 0.1 秒
  ```
- **避免 `NOT IN` 子查询**：改用 `NOT EXISTS` 或 `LEFT JOIN ... WHERE IS NULL`，减少锁竞争。

### 3. 调整 Druid 连接池配置

```properties
# 关闭或调小 PSCache
spring.datasource.druid.pool-prepared-statements=false
# 或者保留但限制缓存数量
spring.datasource.druid.max-pool-prepared-statement-per-connection-size=5

# 开启连接泄漏检测
spring.datasource.druid.remove-abandoned=true
spring.datasource.druid.remove-abandoned-timeout=300
spring.datasource.druid.log-abandoned=true

# 调整空闲连接回收
spring.datasource.druid.time-between-eviction-runs-millis=60000
spring.datasource.druid.min-evictable-idle-time-millis=300000
```

### 4. 优化定时全量导出

- 将备份/导出任务迁移到从库。
- 使用 `mysqldump --where` 条件导出增量数据。
- 对于日志表，考虑按月分区，导出时仅读取相关分区。

### 5. 应用层缓存

对于频繁查询的小配置表（如 `IPobjectRele`、`PolicyList`、`sysCode` 等），引入本地缓存或 Redis，避免反复全表扫描。

### 6. 死锁 SQL 优化

将原始语句：
```sql
DELETE FROM checklogreleday WHERE checkLog_id NOT IN (SELECT checkLog_id FROM checklogday)
```
改写为：
```sql
DELETE r FROM checklogreleday r
LEFT JOIN checklogday d ON r.checkLog_id = d.checkLog_id
WHERE d.checkLog_id IS NULL;
```

---

## 五、效果验证

完成上述优化后，可以通过以下方式验证效果：

- **JVM 堆**：`jcmd <pid> GC.class_histogram | grep NativeQueryBindValue` 应显著减少。
- **数据库慢查询**：`SELECT * FROM sys.statement_analysis` 中相关 SQL 的执行时间和扫描行数应大幅下降。
- **连接池状态**：Druid 监控页面活跃连接数正常，无长时间 Sleep 连接。
- **锁等待**：`SHOW ENGINE INNODB STATUS` 中死锁和长事务数量减少。

---

## 六、总结

本次问题由多个因素叠加导致：JVM 内存中堆积的绑定参数对象源于超大批量插入和 PSCache 缓存；数据库性能瓶颈则主要来自索引缺失、大删除操作未拆分、连接池管理不当以及不必要的全量扫描。通过添加索引、调整连接池配置、优化 SQL 和批量操作，系统性能得到了显著改善。

排查过程中使用了 `jcmd`、`jstat`、`SHOW ENGINE INNODB STATUS`、`performance_schema`、`sys` 库等多种工具，从应用层到数据库层逐层定位问题。对于类似的高并发 Java + MySQL 系统，建议定期审查慢查询和索引使用情况，避免批量操作过大，并合理配置连接池和缓存。