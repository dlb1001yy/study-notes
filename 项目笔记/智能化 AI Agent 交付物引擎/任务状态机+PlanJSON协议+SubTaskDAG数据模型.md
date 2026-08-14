这一步非常关键。现在我们把系统的“执行大脑”正式定下来：

> **Task State Machine 负责控制生命周期；Plan JSON 负责描述“要做什么”；SubTask/DAG 负责描述“怎么拆、谁先做、谁后做”。**

附件已经明确形成了这条主链路：**生成计划 → 人工确认 → 拆解子任务 → 根据依赖 DAG 调度 → 并发 Worker → Redis 草稿 → 用户采纳 → 持久化**。同时附件也专门指出，简单的“所有子任务全并发”会忽略隐性依赖，因此需要升级成 DAG 调度。

下面直接按开发可落地的方式定。

------

# 一、三层模型先定死

整个执行模型分成三层：

```text
Task
  │
  └── Plan
        │
        ├── Step A
        ├── Step B
        ├── Step C
        │
        └── Step D
              │
              ↓
          SubTask DAG
              │
        ┌─────┼─────┐
        ↓     ↓     ↓
      Worker Worker Worker
        │     │     │
        └─────┼─────┘
              ↓
          Artifact
```

职责分别是：

### Task

> “用户让我做什么？”

例如：

> 分析订单项目，重构缓存模块，并生成代码、SQL、架构图。

### Plan

> “系统准备怎么做？”

例如：

```text
1. 分析订单模块
2. 设计 Redis 缓存
3. 修改 OrderService
4. 生成 SQL
5. 生成架构图
```

### SubTask

> “真正执行的时候，每一个 Worker 具体干什么？”

例如：

```text
SUB-001：生成 RedisCacheService.java
SUB-002：修改 OrderService.java
SUB-003：生成 cache.sql
SUB-004：生成 architecture.mmd
```

------

# 二、Task 状态机

附件原始设计已经出现：

```text
CREATED
PLAN_PENDING
EXECUTING
COMPLETED
FAILED
```

但对于真正的 Workflow Engine，我建议进一步拆细，因为：

```text
“正在生成计划”
```

和：

```text
“等待用户确认计划”
```

是两个完全不同的状态。

附件本身已经区分了 `PLANNING / WAITING_CONFIRM / EXECUTING / COMPLETED` 的思路。

------

# 三、完整 Task 状态

建议：

```text
CREATED
PLANNING
PLAN_PENDING
PLAN_CONFIRMED
DECOMPOSING
READY
EXECUTING
PARTIAL_FAILED
COMPLETED
CANCELLED
EXPIRED
FAILED
```

状态含义：

| 状态           | 含义                                     |
| -------------- | ---------------------------------------- |
| CREATED        | Task 已创建                              |
| PLANNING       | 正在采集 Skill / 分析 Pattern / 生成计划 |
| PLAN_PENDING   | 计划已经生成，等待用户                   |
| PLAN_CONFIRMED | 用户已经确认计划                         |
| DECOMPOSING    | 正在 Plan → SubTask                      |
| READY          | 子任务已经创建，等待调度                 |
| EXECUTING      | DAG 正在执行                             |
| PARTIAL_FAILED | 部分 SubTask 失败，但整体仍可继续        |
| COMPLETED      | 全部成功                                 |
| CANCELLED      | 用户主动取消                             |
| EXPIRED        | 草稿/任务超过有效期                      |
| FAILED         | 整体失败                                 |

------

# 四、状态机必须限制“非法跳转”

不能让代码：

```java
task.setStatus(COMPLETED);
```

随便出现。

应该由：

```text
TaskStateMachine
```

统一控制。

允许的状态转换：

```text
CREATED
   ↓
PLANNING
   ↓
PLAN_PENDING
   ├────────────→ CANCELLED
   ↓
PLAN_CONFIRMED
   ↓
DECOMPOSING
   ↓
READY
   ↓
EXECUTING
   ├────────────→ PARTIAL_FAILED
   │                   ↓
   │                EXECUTING
   │                   │
   └───────────────────┘
           ↓
       COMPLETED
```

异常：

```text
PLANNING ─────→ FAILED
DECOMPOSING ──→ FAILED
EXECUTING ────→ FAILED
```

------

# 五、为什么需要 `PARTIAL_FAILED`

这个状态非常重要。

例如一个任务拆成：

```text
10 个 SubTask
```

其中：

```text
9 个成功
1 个失败
```

不能马上：

```text
Task = FAILED
```

因为用户可能：

> 只重新生成失败的那个。

所以：

```text
Task
   ↓
PARTIAL_FAILED
   ↓
重新执行失败 SubTask
   ↓
EXECUTING
   ↓
COMPLETED
```

这样可以避免：

> 一个文件失败，10 个文件全部重新生成。

这和附件强调的“子任务局部失败、局部重试、避免单点失败导致整体任务崩溃”是一致的。

------

# 六、Task 的状态与 Redis 状态必须分开

这里很容易混淆。

## MySQL

保存：

```text
Task = EXECUTING
```

代表：

> 系统确认这个任务现在处于执行阶段。

## Redis

保存：

```text
progress = 67
running = 3
success = 7
failed = 0
```

代表：

> 当前运行时状态。

所以：

```text
MySQL = 生命周期事实
Redis = 实时运行状态
```

这与前面已经确定的 Redis Runtime State / MySQL Persistent State 是一致的。

------

# 七、Task State Machine 的核心接口

Java 侧建议：

```java
public interface TaskStateMachine {

    void transition(
        String taskUuid,
        TaskStatus targetStatus,
        String reason
    );

    boolean canTransition(
        TaskStatus from,
        TaskStatus to
    );
}
```

内部：

```java
Map<TaskStatus, Set<TaskStatus>>
```

维护合法状态迁移。

不要把状态判断散落在：

```text
Controller
Service
Worker
Scheduler
```

里面。

------

# 八、Plan JSON 协议

这是整个系统最重要的协议之一。

附件目前部分地方还是：

```text
generatedPlan = String
confirmedPlan = String
```

但如果真正要做：

> Plan → DAG → SubTask

那么 **Plan 不能继续以 Markdown 作为唯一内部格式。**

附件也已经提出 Execution Plan 应该支持 JSON/Markdown 的思路。

所以这里正式定：

> **JSON 是内部标准协议，Markdown 只是前端展示形式。**

------

# 九、Plan JSON 顶层结构

建议：

```json
{
  "planVersion": "1.0",
  "planId": "plan-20260813-001",
  "taskUuid": "task-abc123",
  "title": "订单服务重构与架构文档生成",
  "goal": "重构订单缓存模块，并生成相关代码、SQL和架构图",
  "assumptions": [],
  "constraints": [],
  "contextRefs": [],
  "skills": [],
  "steps": [],
  "artifacts": [],
  "execution": {},
  "approval": {}
}
```

------

# 十、Plan 的完整定义

## 1. `planVersion`

```json
"planVersion": "1.0"
```

计划协议版本。

未来：

```text
1.0
1.1
2.0
```

便于兼容。

------

## 2. `planId`

```json
"planId": "plan-xxx"
```

一个 Plan 独立 ID。

Task 可以存在：

```text
Plan V1
Plan V2
Plan V3
```

------

## 3. `goal`

明确本次任务目标：

```json
"goal": "重构订单服务缓存模块"
```

------

# 十一、Context 引用不能写死到 Plan 里面

这里非常重要。

不要：

```json
{
  "context": "20000行Java源码..."
}
```

而应该：

```json
{
  "contextRefs": [
    {
      "type": "GITHUB",
      "id": "ctx-001"
    },
    {
      "type": "LOCAL_FILE",
      "id": "ctx-002"
    }
  ]
}
```

这样 Plan 只是：

> 引用 Context。

真正数据放：

```text
Skill
+
Context Store
+
Redis
```

这个设计与附件提出“Skill 获取真实上下文再生成计划”的方向一致。

------

# 十二、Skill 在 Plan 里的定义

例如：

```json
"skills": [
  {
    "skillCode": "GITHUB_REPO_READER",
    "required": true,
    "params": {
      "owner": "my-org",
      "repo": "order-service",
      "branch": "main"
    }
  },
  {
    "skillCode": "LOCAL_FILE_READER",
    "required": false,
    "params": {
      "filePath": "/docs/architecture.md"
    }
  }
]
```

附件已经采用了这种 Skill Invocation Config 思路。

------

# 十三、Plan 的 Step

Step 是“人能看懂”的计划步骤。

例如：

```json
"steps": [
  {
    "stepId": "step-001",
    "name": "分析订单服务",
    "description": "分析当前订单缓存实现",
    "type": "ANALYSIS",
    "dependsOn": []
  },
  {
    "stepId": "step-002",
    "name": "生成缓存服务",
    "description": "生成 RedisCacheService",
    "type": "CODE",
    "dependsOn": ["step-001"]
  }
]
```

注意：

> Step 是计划层概念。

SubTask 才是执行层概念。

------

# 十四、Plan Artifact Definition

Plan 里面要明确：

> 最终需要产生什么。

例如：

```json
"artifacts": [
  {
    "artifactId": "artifact-001",
    "type": "CODE",
    "name": "RedisCacheService.java",
    "path": "src/main/java/com/demo/cache/",
    "format": "JAVA",
    "required": true
  },
  {
    "artifactId": "artifact-002",
    "type": "CONFIG",
    "name": "cache.sql",
    "path": "db/",
    "format": "SQL",
    "required": true
  },
  {
    "artifactId": "artifact-003",
    "type": "DIAGRAM",
    "name": "architecture.mmd",
    "path": "docs/",
    "format": "MERMAID",
    "required": false
  }
]
```

附件里的统一 Artifact JSON 协议也采用了：

```text
artifactType
fileName
relativePath
contentFormat
content
metaData
```

因此 Plan 负责定义 Artifact，Worker 负责实际生成 Artifact。

------

# 十五、Execution 配置

Plan 还应该告诉执行引擎：

```json
"execution": {
  "mode": "DAG",
  "parallel": true,
  "maxConcurrency": 10,
  "retryCount": 3,
  "retryBackoff": "EXPONENTIAL",
  "failFast": false
}
```

解释：

```text
mode = DAG
```

表示按照依赖图执行。

```text
parallel = true
```

表示没有依赖的节点可以并行。

```text
failFast = false
```

一个节点失败不会马上导致全部任务停止。

------

# 十六、Approval

计划书必须明确审批状态：

```json
"approval": {
  "status": "PENDING",
  "version": 1,
  "approvedBy": null,
  "approvedAt": null
}
```

用户修改：

```text
V1
 ↓
V2
 ↓
V3
```

最终：

```json
{
  "status": "APPROVED",
  "version": 3
}
```

------

# 十七、完整 Plan JSON 示例

下面这个可以直接作为开发标准协议：

```json
{
  "planVersion": "1.0",
  "planId": "plan-001",
  "taskUuid": "task-001",

  "title": "订单服务缓存重构",

  "goal": "为订单服务增加Redis缓存能力，同时生成相关代码、SQL和架构图",

  "assumptions": [
    "项目使用Spring Boot",
    "数据库使用MySQL",
    "已有订单核心Service"
  ],

  "constraints": [
    "不得修改现有Controller接口",
    "不得修改非订单模块代码",
    "所有文件必须落在项目根目录下"
  ],

  "contextRefs": [
    {
      "type": "GITHUB",
      "id": "ctx-001"
    }
  ],

  "skills": [
    {
      "skillCode": "GITHUB_REPO_READER",
      "required": true,
      "params": {
        "owner": "demo",
        "repo": "order-service",
        "branch": "main"
      }
    }
  ],

  "steps": [
    {
      "stepId": "step-001",
      "name": "分析订单服务",
      "type": "ANALYSIS",
      "dependsOn": []
    },
    {
      "stepId": "step-002",
      "name": "生成缓存服务",
      "type": "CODE",
      "dependsOn": ["step-001"]
    },
    {
      "stepId": "step-003",
      "name": "生成数据库SQL",
      "type": "CONFIG",
      "dependsOn": []
    },
    {
      "stepId": "step-004",
      "name": "生成架构图",
      "type": "DIAGRAM",
      "dependsOn": [
        "step-002",
        "step-003"
      ]
    }
  ],

  "artifacts": [
    {
      "artifactId": "artifact-001",
      "type": "CODE",
      "name": "RedisCacheService.java",
      "path": "src/main/java/com/demo/cache/",
      "format": "JAVA",
      "required": true
    },
    {
      "artifactId": "artifact-002",
      "type": "CONFIG",
      "name": "cache.sql",
      "path": "db/",
      "format": "SQL",
      "required": true
    },
    {
      "artifactId": "artifact-003",
      "type": "DIAGRAM",
      "name": "architecture.mmd",
      "path": "docs/",
      "format": "MERMAID",
      "required": false
    }
  ],

  "execution": {
    "mode": "DAG",
    "parallel": true,
    "maxConcurrency": 10,
    "retryCount": 3,
    "retryBackoff": "EXPONENTIAL",
    "failFast": false
  },

  "approval": {
    "status": "PENDING",
    "version": 1
  }
}
```

------

# 十八、为什么需要 Step 和 Artifact 两个层次

不要把：

```text
Step = 文件
```

绑死。

例如：

```text
Step：
分析订单缓存架构
```

可能最终没有文件输出。

而：

```text
Step：
生成订单缓存模块
```

可能产生：

```text
OrderCacheService.java
OrderCacheConfig.java
OrderCacheTest.java
```

所以：

```text
Step
  ↓
可以产生 0~N Artifact
```

这样系统才能支持：

```text
分析
设计
验证
代码
文档
流程图
```

而不是只有文件生成。

------

# 十九、SubTask 数据模型

Step 进入执行阶段以后：

```text
Step
 ↓
SubTask
```

一个 Step 可以拆多个 SubTask。

例如：

```text
Step：生成缓存模块

SubTask-001
RedisCacheService.java

SubTask-002
RedisCacheConfig.java

SubTask-003
RedisCacheTest.java
```

------

# 二十、SubTask 标准结构

```json
{
  "subTaskId": "sub-001",

  "taskUuid": "task-001",

  "stepId": "step-002",

  "name": "生成RedisCacheService",

  "type": "GEN_CODE",

  "instruction": "生成订单服务Redis缓存实现",

  "target": {
    "fileName": "RedisCacheService.java",
    "relativePath": "src/main/java/com/demo/cache/",
    "contentFormat": "JAVA"
  },

  "contextRefs": [
    "ctx-001",
    "ctx-002"
  ],

  "isolatedContext": true,

  "allowedPaths": [
    "src/main/java/com/demo/cache/"
  ],

  "dependsOn": [],

  "retryPolicy": {
    "maxRetry": 3,
    "backoff": "EXPONENTIAL"
  },

  "status": "PENDING"
}
```

------

# 二十一、SubTask 最核心的三个约束

附件中特别强调：

> 每一个 Task 修改点必须独立，不能互相影响。

因此 SubTask 必须具备：

### 1. Context Isolation

```text
isolatedContext = true
```

每个 Worker 只拿自己需要的数据。

### 2. Modification Scope

```text
allowedPaths
```

例如：

```text
src/main/java/com/demo/cache/**
```

Worker 不能修改：

```text
src/main/java/com/demo/order/**
```

### 3. Artifact Scope

一个 SubTask 明确知道自己最多可以产出什么。

例如：

```text
RedisCacheService.java
```

这样 AI 返回了：

```text
UserService.java
```

后端直接拒绝。

------

# 二十二、DAG 数据模型

附件后续已经明确指出：

> 不同 SubTask 之间存在隐藏依赖，例如 Entity → Service → Controller；因此需要 Dependency Graph，而不能简单全部并行。

所以：

```text
DAG = Directed Acyclic Graph
```

即：

> 有向无环图。

------

# 二十三、DAG 节点

每个 SubTask 都是：

```text
Node
```

例如：

```text
A = Entity
B = Repository
C = Service
D = Controller
E = API Doc
```

------

# 二十四、DAG 边

例如：

```text
A → B
B → C
C → D
C → E
```

表示：

```text
Entity
  ↓
Repository
  ↓
Service
  ↓
Controller
  ↓
API Doc
```

那么：

```text
A
```

必须先执行。

------

# 二十五、哪些节点可以并发？

比如：

```text
           A
         /   \
        B     C
         \   /
           D
```

可以：

```text
A
 ↓
B + C 并发
 ↓
D
```

这正是 DAG 调度的价值。

------

# 二十六、DAG 调度算法

第一版根本不需要上复杂工作流框架。

直接：

```text
1. 计算入度
2. 找到所有入度 = 0 的节点
3. 并发执行
4. 某节点完成
5. 更新后继节点入度
6. 新产生入度 = 0 的节点进入下一批
7. 直到全部完成
```

举例：

```text
A → B
A → C
B → D
C → D
```

初始：

```text
A = 0
B = 1
C = 1
D = 2
```

第一批：

```text
A
```

A 完成：

```text
B = 0
C = 0
```

第二批：

```text
B + C
```

B、C 完成：

```text
D = 0
```

第三批：

```text
D
```

结束。

------

# 二十七、DAG 执行状态

SubTask 状态建议：

```text
PENDING
READY
RUNNING
SUCCESS
FAILED
RETRYING
SKIPPED
CANCELLED
```

转换：

```text
PENDING
   ↓
READY
   ↓
RUNNING
   ├── SUCCESS
   │
   ├── RETRYING
   │      ↓
   │    RUNNING
   │
   └── FAILED
```

如果依赖节点失败：

```text
D
↑
B FAILED
```

那么 D：

```text
SKIPPED
```

还是：

```text
BLOCKED
```

我建议引入：

```text
BLOCKED
```

因此最终：

```text
PENDING
READY
RUNNING
RETRYING
SUCCESS
FAILED
BLOCKED
SKIPPED
CANCELLED
```

------

# 二十八、为什么要区分 BLOCKED 和 SKIPPED

例如：

### BLOCKED

```text
D 依赖 B
B FAILED
```

D 根本没有执行条件。

### SKIPPED

用户说：

> 不生成架构图了。

那么：

```text
Diagram Task = SKIPPED
```

所以二者不能混。

------

# 二十九、SubTask Dependency JSON

虽然数据库有：

```text
sys_task_dependency
```

但 Plan JSON 也需要表达：

```json
"dependsOn": [
  "sub-001",
  "sub-002"
]
```

执行引擎读取后建立 DAG。

最终：

```text
Plan JSON
 ↓
PlanDecomposer
 ↓
SubTask[]
 ↓
Dependency[]
 ↓
DAG
```

------

# 三十、PlanDecomposer 的职责

不要让 Worker 自己决定依赖。

应该：

```text
PlanDecomposer
```

负责：

```text
Plan
 ↓
校验
 ↓
拆 Step
 ↓
创建 SubTask
 ↓
建立依赖
 ↓
检测环
 ↓
生成 DAG
```

------

# 三十一、必须做 DAG 环检测

这是一个非常重要的工程约束。

例如 AI 错误生成：

```text
A depends B
B depends C
C depends A
```

形成：

```text
A → B → C → A
```

这不是 DAG，而是环。

所以计划确认后必须：

```text
Cycle Detection
```

发现环：

```text
Plan Invalid
```

不能进入：

```text
EXECUTING
```

------

# 三十二、建议采用拓扑排序做校验

执行前：

```text
Topological Sort
```

如果：

```text
所有节点都能排序
```

说明：

```text
DAG 合法
```

否则：

```text
存在循环依赖
```

直接：

```text
Task = FAILED
```

原因：

```text
INVALID_DEPENDENCY_GRAPH
```

------

# 三十三、SubTask 与 Artifact 一对多

一个 SubTask 可以产生多个 Artifact。

例如：

```text
SubTask:
“生成用户认证模块”

     ↓

UserService.java
UserController.java
AuthConfig.java
```

所以：

```text
SubTask 1:N Artifact
```

这也与附件的统一 `AIArtifactResponse.artifacts[]` 设计相吻合。

------

# 三十四、Worker 输入必须严格限定

附件已经给出了非常重要的 Worker Prompt 原则：

> 每个 Worker 只生成指定目标文件，不允许生成其他无关文件。

所以 Worker 输入至少需要：

```text
systemPrompt
+
taskInstruction
+
isolatedContext
+
targetFiles
+
allowedPaths
+
constraints
```

不能只：

```text
worker.execute(plan)
```

然后让模型自己发挥。

------

# 三十五、Worker 输出必须严格遵循 Artifact JSON

附件已经给出了标准：

```json
{
  "summary": "执行概述说明",
  "artifacts": [
    {
      "artifactType": "CODE",
      "fileName": "UserService.java",
      "relativePath": "/src/main/java/",
      "contentFormat": "JAVA",
      "content": "...",
      "metaData": {}
    }
  ]
}
```

这个协议应该正式定成：

> **AI Worker Output Protocol V1**

而且后端必须校验：

```text
artifactType
fileName
relativePath
contentFormat
content
```

附件也明确要求严格 JSON，以便后端 `ObjectMapper` 和 `JsonTextCleaner` 解析。

------

# 三十六、计划 → DAG → Artifact 的完整链路

现在把三件事真正串起来：

```text
用户需求
   ↓
Task
   ↓
AI生成 Plan JSON
   ↓
用户修改
   ↓
确认
   ↓
PlanValidator
   ↓
PlanDecomposer
   ↓
SubTask[]
   ↓
Dependency Graph
   ↓
DAGValidator
   ↓
Scheduler
   ↓
Ready Queue
   ↓
Virtual Thread Worker
   ↓
AIArtifactResponse
   ↓
ArtifactValidator
   ↓
Redis Draft
   ↓
用户预览
   ↓
Adopt
   ↓
MySQL + Disk
```

这与附件最终形成的 7 阶段闭环完全一致，只是这里把原文中的“计划”和“执行”进一步做了协议化。

------

# 三十七、这三块对应的 Java 核心类

到这里，Java 项目的核心类已经可以确定：

```text
task
├── TaskStateMachine
├── TaskService
├── TaskStatus
└── TaskLifecycleService

plan
├── PlanGenerator
├── PlanValidator
├── PlanVersionService
├── PlanDecomposer
└── PlanJsonParser

dag
├── DagBuilder
├── DagValidator
├── DagScheduler
├── TopologicalSorter
└── DependencyResolver

worker
├── Worker
├── WorkerExecutor
├── WorkerContextBuilder
├── WorkerRetryHandler
└── ParallelTaskExecutor

artifact
├── ArtifactGenerator
├── ArtifactValidator
├── ArtifactParser
└── ArtifactDraftService
```

这时已经不是简单的：

```text
Controller
 → Service
 → ChatClient
```

而开始形成真正的 Engine。

------

# 三十八、最终状态模型

我建议最终开发标准固定成：

### Task

```text
CREATED
PLANNING
PLAN_PENDING
PLAN_CONFIRMED
DECOMPOSING
READY
EXECUTING
PARTIAL_FAILED
COMPLETED
CANCELLED
EXPIRED
FAILED
```

### SubTask

```text
PENDING
READY
RUNNING
RETRYING
SUCCESS
FAILED
BLOCKED
SKIPPED
CANCELLED
```

### Artifact Draft

```text
DRAFT
VALIDATING
READY
ADOPTED
REJECTED
EXPIRED
```

### Plan

```text
DRAFT
PENDING_APPROVAL
MODIFIED
APPROVED
REJECTED
SUPERSEDED
```

------

# 三十九、现在最重要的“系统不变量”

这几个规则建议直接写进开发规范。

### 不变量 1

```text
PLAN_PENDING
```

状态下：

> 禁止执行 SubTask。

------

### 不变量 2

```text
EXECUTING
```

必须存在：

```text
合法 Plan
+
合法 DAG
```

------

### 不变量 3

一个 SubTask：

> 不能修改另一个 SubTask 的 allowedPaths。

------

### 不变量 4

一个 Artifact：

> 一个版本只能对应一个明确的 Task/SubTask。

------

### 不变量 5

DAG：

> 不允许出现环。

------

### 不变量 6

所有 AI 输出：

> 必须经过结构化协议校验才能进入 Draft。

------

### 不变量 7

未采纳 Artifact：

> 不进入 MySQL。

这正是附件提出的“未确认数据只保留在 Redis、采纳后才持久化”的双态存储原则。

------

# 四十、现在这套系统已经形成一个非常清晰的核心模型

最终可以浓缩成：

```text
                    ┌──────────────┐
                    │     Task     │
                    └──────┬───────┘
                           │
                           ↓
                    ┌──────────────┐
                    │     Plan     │
                    │   JSON V1    │
                    └──────┬───────┘
                           │
                    User Confirm
                           │
                           ↓
                    ┌──────────────┐
                    │PlanDecomposer│
                    └──────┬───────┘
                           │
                           ↓
                  ┌─────────────────┐
                  │   SubTask DAG   │
                  └────────┬────────┘
                           │
             ┌─────────────┼─────────────┐
             ↓             ↓             ↓
          Worker A      Worker B      Worker C
             │             │             │
             └─────────────┼─────────────┘
                           ↓
                   Artifact Response
                           │
                           ↓
                     Redis Draft
                           │
                         Adopt
                           ↓
                  MySQL + File System
```

**到这里，Task 状态机、Plan 协议和 DAG 执行模型已经可以作为后端开发的核心规范。**

下一层我建议直接继续拆 **“Java Engine 核心类设计”**，把这些协议转换成真正的 `Entity / DTO / Service / Engine / Scheduler / Worker / Repository` 类图和接口，并明确每个类谁调用谁。这样就能从“架构设计”正式进入“编码设计”。