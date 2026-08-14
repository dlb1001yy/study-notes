可以。沿着刚才的数据库设计继续拆，Redis 这一层建议不要把它理解成“缓存 MySQL”，而要明确成：

> **Redis = AI 工作流运行时状态中心（Runtime State）**

附件后半部分已经明确提出 Redis Draft、任务进度、Pattern 缓存、Chat Memory、SSE 流式数据以及分布式锁等能力；这些应该统一纳入 Redis 数据模型，而不是后期零散增加 Key。

# 一、Redis 在整个系统中的职责

先把职责边界定死：

```text
                    ┌──────────────────────────┐
                    │         MySQL             │
                    │                          │
                    │ 持久化业务数据            │
                    │ Pattern / Task / Artifact │
                    │ Plan / Version / Log      │
                    └────────────┬─────────────┘
                                 │
                         Persistent State
                                 │
                                 ↓
                    ┌──────────────────────────┐
                    │          Redis            │
                    │                          │
                    │ Runtime State             │
                    │ Draft / Progress          │
                    │ Context / Memory          │
                    │ Cache / Lock / SSE        │
                    └──────────────────────────┘
```

核心原则：

```text
MySQL：
“最终要保存什么？”

Redis：
“系统现在正在做什么？”
```

所以 Redis 中的数据可以丢失、过期、重建。

MySQL 中的数据原则上不能因为 Redis 失效而丢失。

------

# 二、Redis 数据模型总览

建议第一版统一设计成下面 9 类 Key：

```text
1. Task Draft
2. Task Progress
3. SubTask Runtime State
4. Plan Draft
5. Context Runtime Cache
6. Pattern Cache
7. Chat Memory
8. SSE Stream
9. Distributed Lock
```

完整 Key：

```text
ai:task:draft:{taskUuid}

ai:task:progress:{taskUuid}

ai:task:subtask:{subtaskUuid}

ai:task:plan:draft:{taskUuid}

ai:context:{taskUuid}

ai:pattern:{patternCode}:{version}
ai:pattern:feature:{featureHash}

ai:chat:memory:{conversationId}

ai:sse:{taskUuid}

ai:lock:pattern:{featureHash}
ai:lock:task:{taskUuid}
ai:lock:artifact:{artifactKey}
```

------

# 三、第一类：Task Draft

这是整个 Redis 设计里最重要的一类。

附件已经明确提出：

```text
AI生成
 ↓
Redis Draft
 ↓
用户预览
 ↓
用户采纳
 ↓
MySQL
```

用于避免把大量“用户根本不要”的 AI 输出直接写数据库。

## Key

```text
ai:task:draft:{taskUuid}
```

## Redis 类型

建议：

```text
HASH
```

例如：

```text
HSET ai:task:draft:task-1001
    taskUuid "task-1001"
    status "DRAFT"
    patternCode "JAVA_PROJECT_ANALYSIS"
    planVersion "3"
    artifactCount "5"
    createdAt "2026-08-13T14:00:00"
    expireAt "2026-08-14T14:00:00"
```

但：

**不要把所有 Artifact 内容都塞到一个 Hash。**

大对象单独拆 Key。

------

# 四、Artifact Draft 要单独存

例如 AI 生成：

```text
UserService.java
UserController.java
schema.sql
architecture.mmd
README.md
```

建议：

```text
ai:task:draft:{taskUuid}:artifact:{artifactUuid}
```

采用：

```text
HASH
```

示例：

```text
artifactType   CODE
fileName       UserService.java
relativePath   src/main/java/...
contentFormat  JAVA
status         DRAFT
content        ...
contentHash    xxx
version        1
```

这样：

```text
ai:task:draft:task-1001
```

只负责“这次任务有哪些 Draft”。

具体内容：

```text
ai:task:draft:task-1001:artifact:a001
ai:task:draft:task-1001:artifact:a002
ai:task:draft:task-1001:artifact:a003
```

这样避免 Redis 一个 Value 过大。

------

# 五、Draft 的状态机

建议统一：

```text
DRAFT
 ↓
PREVIEW
 ↓
ADOPTED
```

或者：

```text
DRAFT
 ↓
USER_CONFIRMED
 ↓
PERSISTING
 ↓
PERSISTED
```

异常：

```text
DRAFT → EXPIRED
DRAFT → CANCELLED
PERSISTING → FAILED
```

其中：

### `DRAFT`

AI 已生成，但是用户尚未确认。

### `PREVIEW`

前端已经加载。

### `PERSISTING`

正在 MySQL + 文件系统落地。

### `PERSISTED`

已经正式采纳。

### `EXPIRED`

TTL 自动过期。

------

# 六、Draft TTL

附件已经明确建议：

> Draft 不应该永久存在，应该设置 TTL，例如 24 小时。

建议：

```text
Task Draft              24h
Artifact Draft          24h
Plan Draft              24h
SSE Buffer              5min
Progress                24h
Context Runtime         1h
Pattern Cache            1h~24h
Chat Memory              1d~7d
Lock                     10s~60s
```

这里需要特别强调：

> TTL 是“兜底清理时间”，不是业务生命周期。

用户主动采纳后应立即删除 Draft。

------

# 七、第二类：Plan Draft

计划书编辑非常频繁，因此建议单独存。

## Key

```text
ai:task:plan:draft:{taskUuid}
```

Redis 类型：

```text
STRING
```

Value 可以直接保存：

```json
{
  "version": 3,
  "content": {
    "goal": "...",
    "steps": [],
    "artifacts": []
  },
  "updatedAt": "2026-08-13T14:30:00",
  "source": "USER"
}
```

为什么 Plan Draft 单独拿出来？

因为：

```text
用户修改计划
```

比：

```text
整个 Artifact 修改
```

频率高得多。

而且它具有独立的版本号。

------

# 八、计划书的版本设计

建议：

```text
ai:task:plan:draft:{taskUuid}
```

只保存：

> 当前版本。

历史版本真正需要持久化时：

```text
MySQL
sys_task_plan_version
```

形成：

```text
Redis
   ↓
当前编辑版本

MySQL
   ↓
已确认版本 / 历史版本
```

这就和我们前面设计的：

```text
sys_task_plan_version
```

完全对应起来。

------

# 九、第三类：Task Progress

前端需要实时知道：

```text
任务现在到哪一步？
完成了几个？
失败了几个？
正在执行几个？
```

因此：

```text
ai:task:progress:{taskUuid}
```

建议使用：

```text
HASH
```

例如：

```text
status             EXECUTING
totalSubTask       8
pendingCount       2
runningCount       3
successCount       3
failedCount        0
progress           62
currentStep        "生成 UserController"
startTime          ...
updateTime         ...
```

前端：

```text
GET /task/{taskUuid}/progress
```

直接读取 Redis。

这样就不用每次轮询 MySQL。

------

# 十、第四类：SubTask Runtime State

数据库里的：

```text
sys_task_subtask
```

记录的是：

> 持久化任务。

Redis：

```text
ai:task:subtask:{subtaskUuid}
```

记录的是：

> 运行时状态。

例如：

```text
status       RUNNING
workerId     worker-03
retryCount   1
startAt      ...
heartbeatAt  ...
inputTokens  1200
outputTokens 0
```

这样：

```text
MySQL SubTask
=
事实记录

Redis SubTask
=
实时状态
```

------

# 十一、Worker 心跳

这个是后面并发执行时必须有的。

Worker 执行：

```text
subtask
```

需要不断刷新：

```text
heartbeatAt
```

例如：

```text
ai:task:subtask:sub-1001
```

TTL：

```text

```

每 20~30 秒：

```text

```

如果 Worker 宕机：

```text
Heartbeat 消失
      ↓
调度器发现
      ↓
任务标记异常
      ↓
重新入队
```

否则容易出现：

> 数据库显示 RUNNING，但这个任务其实已经死掉。

------

# 十二、第五类：Pattern Cache

附件明确提出：

```text
Caffeine
 ↓
Redis
 ↓
MySQL
 ↓
AI元分析
```

Redis 是中间层。

## Pattern Cache

```text
ai:pattern:{patternCode}:{version}
```

Value：

```json
{
  "patternCode": "JAVA_PROJECT_ANALYSIS",
  "version": "1.0.0",
  "featureMatcher": {},
  "filterRules": {},
  "planPromptTpl": "...",
  "executePromptTpl": "...",
  "contextConfig": {},
  "tokenConfig": {}
}
```

TTL：

```text

```

------

# 十三、Feature Cache

这个 Key 更重要：

```text
ai:pattern:feature:{featureHash}
```

用途：

> 根据当前项目特征快速找到 Pattern。

例如：

```text
pom.xml
application.yml
src/main/java
mapper
mybatis
```

经过标准化后：

```text
featureHash
```

Redis：

```text
featureHash
    ↓
JAVA_SPRINGBOOT_MYBATIS
```

这样就不需要每次：

```text
 ↓
AI
```

而可以：

```text
 ↓
Hash
 ↓
Redis
 ↓
Pattern
```

------

# 十四、Pattern 缓存更新策略

这里建议采用：

```text
Cache Aside
```

读取：

```text
Caffeine
 ↓ miss
Redis
 ↓ miss
MySQL
 ↓
Redis
 ↓
Caffeine
```

修改：

```text
MySQL 更新
 ↓
DEL Redis
 ↓
Caffeine 删除
```

这与附件给出的三级缓存方案一致。

------

# 十五、第六类：Chat Memory

附件原方案：

```text
ai:chat:memory:{conversationId}
```

用于多轮上下文。

如果直接保存完整 JSON：

```json
[
  {"role":"user","content":"..."},
  {"role":"assistant","content":"..."}
]
```

小规模可用。

但是从整个系统角度，我更建议：

```text
LIST
```

例如：

```text
ai:chat:memory:user_1001
```

每条消息一个元素。

这样可以：

```text
LPUSH
LTRIM
EXPIRE
```

天然实现：

> 滑动窗口。

------

# 十六、Chat Memory 滑动窗口

比如最大 20 条消息：

```text
LPUSH
ai:chat:memory:user_1001
message20

LTRIM
ai:chat:memory:user_1001
0
19
```

这样 Redis 天然只保留：

```text
10轮对话
```

这比每次读取整个 JSON 再 Java 截断更适合运行时。

------

# 十七、Token Budget 怎么放 Redis？

建议不要保存每次完整 Token 计算结果，而保存：

```text
ai:chat:token:{conversationId}
```

Hash：

```text
currentTokens
maxTokens
messageCount
lastEstimateAt
```

但这个数据只能作为：

> 快速估算。

真正调用 AI 时仍应以实际响应中的 Token Usage 为准。

------

# 十八、第七类：SSE 流式数据

附件支持：

```text
SSE / Flux
```

所以建议：

```text
ai:sse:{taskUuid}
```

使用：

```text
LIST
```

保存最近的流式输出片段：

```text
chunk-001
chunk-002
chunk-003
...
```

前端：

```text
SSE
 ↓
Redis
```

但要特别注意：

> SSE 数据只是临时传输状态，不应该成为最终 Artifact 来源。

最终内容必须来自：

```text
Artifact Engine
 ↓
Artifact Draft
```

------

# 十九、第八类：分布式锁

附件已经提到 Pattern 防击穿需要：

```text
SetNX
```

所以建议统一设计：

## Pattern 锁

```text
ai:lock:pattern:{featureHash}
```

TTL：

```text

```

用于：

```text
Pattern 未命中
 ↓
只有一个线程允许调用 AI 元分析
```

避免：

```text
100个请求同时 Miss
 ↓
100次 DeepSeek 调用
```

------

# 二十、Task 锁

```text
ai:lock:task:{taskUuid}
```

避免用户连续点击：

```text
确认计划
确认计划
确认计划
```

导致：

```text
Task 执行三次
```

典型流程：

```text
SET key value NX EX 30
```

获取成功：

```text
继续执行
```

失败：

```text
直接返回“任务正在执行”
```

------

# 二十一、Artifact 锁

这个也必须考虑。

例如：

```text
UserService.java
```

同时：

```text
Task A → 修改
Task B → 修改
```

应该提前阻止。

Key：

```text
ai:lock:artifact:{projectId}:{relativePath}
```

例如：

```text
ai:lock:artifact:project001:src/main/java/UserService.java
```

这样可以实现附件里强调的：

> 修改点必须独立，避免并发任务互相覆盖。

------

# 二十二、Redis 的完整 Key 规范

最终统一：

| Key                                                | Redis类型   | TTL  | 用途            |
| -------------------------------------------------- | ----------- | ---- | --------------- |
| `ai:task:draft:{taskUuid}`                         | HASH        | 24h  | 任务草稿        |
| `ai:task:draft:{taskUuid}:artifact:{artifactUuid}` | HASH        | 24h  | Artifact草稿    |
| `ai:task:plan:draft:{taskUuid}`                    | STRING      | 24h  | 计划草稿        |
| `ai:task:progress:{taskUuid}`                      | HASH        | 24h  | 实时进度        |
| `ai:task:subtask:{subtaskUuid}`                    | HASH        | 2m   | Worker运行状态  |
| `ai:context:{taskUuid}`                            | STRING/HASH | 1h   | Runtime Context |
| `ai:pattern:{patternCode}:{version}`               | STRING      | 24h  | Pattern缓存     |
| `ai:pattern:feature:{featureHash}`                 | STRING      | 24h  | Pattern特征映射 |
| `ai:chat:memory:{conversationId}`                  | LIST        | 1~7d | 多轮记忆        |
| `ai:sse:{taskUuid}`                                | LIST        | 5m   | SSE流           |
| `ai:lock:pattern:{featureHash}`                    | STRING      | 30s  | Pattern分布式锁 |
| `ai:lock:task:{taskUuid}`                          | STRING      | 30s  | Task幂等锁      |
| `ai:lock:artifact:{projectId}:{path}`              | STRING      | 60s  | Artifact文件锁  |

------

# 二十三、Redis 与 MySQL 对应关系

这是开发时最重要的映射表：

```text
Redis Runtime                     MySQL Persistent
────────────────────────────────────────────────────

ai:task:draft
        ↓ Adopt
                           sys_artifact_output

ai:task:plan:draft
        ↓ Confirm
                           sys_task_plan_version

ai:task:progress
        ↓
                           sys_task_execution

ai:task:subtask
        ↓
                           sys_task_subtask

ai:pattern
        ↓
                           sys_task_pattern

ai:pattern:feature
        ↓
                           sys_task_pattern

ai:chat:memory
        ↓
                           不一定持久化

ai:ai:sse
        ↓
                           不持久化

ai:lock/*
        ↓
                           不持久化
```

------

# 二十四、最关键的 Draft → Adopt 流程

这是整个 Redis 和数据库协同的核心。

```text
DeepSeek
   ↓
ArtifactEngine
   ↓
Redis Draft
   ↓
Frontend Preview
   ↓
用户确认
   ↓
获取 Task Lock
   ↓
读取 Draft
   ↓
校验 Artifact
   ↓
MySQL Transaction
   ├── sys_task_execution
   ├── sys_task_plan_version
   ├── sys_task_subtask
   ├── sys_artifact_output
   └── sys_artifact_version
   ↓
文件落盘
   ↓
MySQL Commit
   ↓
删除 Redis Draft
```

这里有一个工程细节非常重要：

> **不能简单地“先写文件，再提交数据库，再删除 Redis”。**

因为文件系统和 MySQL 不属于同一个事务。

所以实际落地时需要：

```text
1. Draft 校验
2. 写临时文件
3. MySQL Transaction
4. 文件 rename / move
5. 成功后删除 Draft
```

文件使用：

```text
xxx.java.tmp
```

最终：

```text
xxx.java
```

避免生成到一半服务器宕机产生脏文件。

------

# 二十五、Redis 数据结构选择原则

后端开发时建议固定：

```text
String
→ JSON对象
→ 简单缓存

Hash
→ 对象属性 / 状态

List
→ 消息 / SSE Chunk / 队列

Set
→ 去重集合 / 成员关系

Sorted Set
→ 优先级 / 延迟任务 / 时间序列
```

当前系统主要：

```text
HASH
LIST
STRING
```

就够了。

第一版不要为了“Redis 很强”而大量引入复杂数据结构。

------

# 二十六、Redis 访问规范

建议 Java 侧统一封装：

```text
RedisTaskDraftRepository
RedisTaskProgressRepository
RedisSubTaskRuntimeRepository
RedisPlanDraftRepository
RedisContextRepository
RedisPatternCacheRepository
RedisChatMemoryRepository
RedisSseRepository
RedisDistributedLockService
```

业务代码：

```java
redisTemplate.opsForValue()
```

不要到处直接写。

统一由 Repository/Service 管理。

否则后期 Key 改一次要改几十个地方。

------

# 二十七、第一版 Redis 模块建议目录

Spring Boot 项目可以：

```text
infrastructure
└── redis
    ├── config
    │   └── RedisConfig.java
    │
    ├── key
    │   └── RedisKeyBuilder.java
    │
    ├── draft
    │   ├── TaskDraftRepository.java
    │   └── ArtifactDraftRepository.java
    │
    ├── progress
    │   └── TaskProgressRepository.java
    │
    ├── subtask
    │   └── SubTaskRuntimeRepository.java
    │
    ├── plan
    │   └── PlanDraftRepository.java
    │
    ├── context
    │   └── ContextRepository.java
    │
    ├── pattern
    │   └── PatternCacheRepository.java
    │
    ├── memory
    │   └── RedisChatMemoryRepository.java
    │
    ├── sse
    │   └── SseStreamRepository.java
    │
    └── lock
        └── RedisDistributedLockService.java
```

这样以后 Redis 只是基础设施层，不会污染 Domain 层。

------

# 二十八、最终 Redis 架构图

```text
                           AI Task Engine
                                 │
        ┌────────────────────────┼────────────────────────┐
        │                        │                        │
        ↓                        ↓                        ↓
      Draft                    Runtime                 Cache
        │                        │                        │
        │                  ┌─────┼─────┐                  │
        │                  │     │     │                  │
        ↓                  ↓     ↓     ↓                  ↓
Task Draft             Progress SubTask Context        Pattern
Artifact Draft                                         Feature

        │
        └──────────────────────────────────────┐
                                               │
                                               ↓
                                         User Preview
                                               │
                                             Adopt
                                               │
                                               ↓
                                             MySQL
```

另外两条横切链：

```text
Chat Memory
SSE Stream
```

以及：

```text
Distributed Lock
```

贯穿整个运行过程。

------

# 二十九、这一层确定以后，整个系统的数据流就非常清楚了

```text
用户请求
  ↓
Task
  ↓
Pattern Cache
  ↓
Skill
  ↓
Context
  ↓
Plan Draft → Redis
  ↓
用户确认
  ↓
SubTask
  ↓
DAG
  ↓
Worker
  ↓
Artifact Draft → Redis
  ↓
前端实时预览 / SSE
  ↓
用户采纳
  ↓
MySQL
  +
文件系统
```

所以现在 **MySQL + Redis 两层的数据职责已经可以基本定型**：

> **MySQL 管长期业务事实，Redis 管短期运行状态。**

下一层应该继续拆 **“任务状态机 + Plan JSON 协议 + SubTask/DAG 数据模型”**。这三部分实际上是整个系统的“执行大脑”，把它们定下来之后，Java 后端就可以开始按领域模型设计 Service、Engine 和 Worker，而不是继续堆 Controller。

