对，**这里需要纠正我上一版的技术基线**。

上一版我把你之前其他项目里的 **Spring Boot 2.1.2 + Java 8** 带进来了，这个不符合你现在这份《AI 智能任务与交付物编排引擎_需求规格说明书 V1.0》的开发基线。当前项目应该**严格以需求文档第 24.2 节为准**。

我已经重新核对了你上传的需求文档。第 24.2 节明确规定：

| 组件            | 需求文档技术基线       |
| --------------- | ---------------------- |
| **JDK**         | **21**                 |
| **Spring Boot** | **3.x**                |
| **Spring AI**   | 按项目实际兼容版本锁定 |
| **DeepSeek**    | OpenAI 兼容协议接入    |
| **MySQL**       | **8.0+**               |
| **Redis**       | **7+/8.x**             |
| **Caffeine**    | 最新稳定兼容版本       |

需求文档同时明确，JDK 21 是为了满足附件中的 **Virtual Threads** 方案。

而且第 24 章的实施路线也再次确认了 **Phase 1 = Spring Boot 3 + Java 21 + Spring AI + DeepSeek Provider + Redis + MySQL + REST**。

附件原方案中也明确推荐 Java 21 虚拟线程用于 AI 子任务并发执行。

------

# 所以从现在开始，Java Engine 统一采用这个基线

```text
JDK                  21
Spring Boot          3.x
Spring AI            按 Spring Boot 3.x 兼容版本锁定
DeepSeek             OpenAI Compatible API
MySQL                8.0+
Redis                7+/8.x
Caffeine             最新稳定兼容版本
Jackson              Spring Boot 3.x 默认兼容版本
```

并且：

```text
Java 8
Spring Boot 2.1.2
MySQL 5.7
```

**全部从这个项目的技术方案中移除。**

特别是 Java 21 下，可以正式采用：

```java
Executors.newVirtualThreadPerTaskExecutor()
```

这与需求文档的并发 Worker 设计是一致的。

------

# 对上一版 Java Engine 需要做的核心调整

实际上不只是改一个版本号。

我们前面的 Java Engine 应该按照需求文档重新整理成：

```text
Spring Boot 3
        │
        ├── API
        │
        ├── Domain
        │
        ├── Skill
        │
        ├── Context
        │
        ├── Pattern
        │
        ├── Planning
        │
        ├── Execution
        │      │
        │      ├── DAG
        │      ├── Scheduler
        │      ├── Worker
        │      └── Retry
        │
        ├── Artifact
        │
        ├── Memory
        │
        ├── Persistence
        │
        ├── Security
        │
        ├── Observability
        │
        └── Provider
```

这实际上就是需求文档 24.1 推荐的工程模块结构。

------

# 一、Java Engine 不应该继续叫我上一版的 `engine.xxx`

我建议现在直接按照需求文档的模块划分修正。

最终包结构：

```text
com.example.engine
│
├── api
│   ├── controller
│   └── dto
│
├── domain
│   ├── task
│   ├── plan
│   ├── subtask
│   ├── artifact
│   └── pattern
│
├── skill
│   ├── Skill.java
│   ├── SkillContext.java
│   ├── SkillRegistry.java
│   └── impl
│
├── context
│   ├── ContextBuilder.java
│   ├── ContextSnapshot.java
│   ├── ContextFragment.java
│   └── TokenBudget.java
│
├── pattern
│   ├── PatternService.java
│   ├── PatternCacheManager.java
│   └── PatternMatcher.java
│
├── planning
│   ├── PlanGenerator.java
│   ├── PlanValidator.java
│   ├── PlanJsonParser.java
│   └── PlanDecomposer.java
│
├── execution
│   ├── ExecutionEngine.java
│   ├── DagScheduler.java
│   ├── Worker.java
│   ├── WorkerExecutor.java
│   └── RetryHandler.java
│
├── artifact
│   ├── ArtifactParser.java
│   ├── ArtifactValidator.java
│   ├── ArtifactStore.java
│   └── ArtifactExporter.java
│
├── memory
│   ├── ChatMemoryService.java
│   └── RedisChatMemoryService.java
│
├── persistence
│   ├── entity
│   ├── repository
│   └── mapper
│
├── security
│   ├── PathGuard.java
│   └── SsrfGuard.java
│
├── observability
│   ├── AiLogService.java
│   ├── MetricsService.java
│   └── TraceService.java
│
└── provider
    ├── LlmProvider.java
    ├── DeepSeekProvider.java
    └── ProviderRouter.java
```

这比我上一版的：

```text
engine.task
engine.plan
engine.worker
...
```

更符合你需求文档本身的工程划分。

------

# 二、Spring Boot 3 下 Domain Object 继续保留

例如：

```java
package com.example.engine.domain.task;

import java.time.LocalDateTime;

public class Task {

    private Long id;

    private String taskUuid;

    private String taskName;

    private Long patternId;

    private TaskStatus status;

    private String requirement;

    private Integer version;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    // getter / setter
}
```

这一层没有问题。

但是 DTO 可以根据 Java 21 的特性重新优化。

------

# 三、Java 21 可以使用 Record

附件原始代码实际上已经大量采用：

```java
public record ...
```

例如附件中的：

```java
public record SkillInvocationConfig(
    String skillCode,
    Map<String, Object> params
) {}
```

以及 `TaskDraftData` 等。

因此新的 Engine DTO **可以正式使用 Record**。

例如：

```java
package com.example.engine.api.dto.task;

public record CreateTaskRequest(
        String taskName,
        String requirement,
        Long patternId
) {
}
```

响应：

```java
package com.example.engine.api.dto.task;

import com.example.engine.domain.task.TaskStatus;

public record CreateTaskResponse(
        String taskUuid,
        TaskStatus status
) {
}
```

------

# 四、Plan DTO 也可以使用 Record

```java
public record GeneratePlanRequest(
        String taskUuid,
        String requirement
) {
}
```

确认：

```java
public record ConfirmPlanRequest(
        String taskUuid,
        String planId,
        Integer version,
        String modifiedPlanJson
) {
}
```

------

# 五、SubTask 也应该按照附件的实际结构调整

附件中的拆解结果实际上已经比较明确：

```json
{
  "taskId": "task_1",
  "taskName": "生成用户服务接口",
  "artifactType": "CODE",
  "targetFileName": "UserService.java",
  "targetRelativePath": "/src/main/java/service/",
  "contentFormat": "JAVA",
  "isolatedContext": "用户模块需求描述...",
  "taskInstruction": "请编写 UserService 接口"
}
```



所以我们的 `SubTask` 第一版应该优先贴近这个协议：

```java
public record SubTask(
        String taskId,
        String taskName,
        ArtifactType artifactType,
        String targetFileName,
        String targetRelativePath,
        String contentFormat,
        String isolatedContext,
        String taskInstruction
) {
}
```

然后再在 Domain 层增加：

```text
dependsOn
status
retryPolicy
workerType
```

等运行时属性。

也就是说：

```text
AI SubTask JSON
        ↓
SubTaskDTO
        ↓
SubTask Domain
```

不要让 AI 输出 JSON 直接等于数据库对象。

------

# 六、Java 21 下 Execution Engine 应该正式采用 Virtual Thread

这是这次调整里比较重要的一点。

上一版我写了：

```java
new ThreadPoolExecutor(...)
```

现在应该调整。

需求文档的设计目标是：

```text
确认后的 Plan
      ↓
PlanDecomposer
      ↓
SubTask[]
      ↓
DAG
      ↓
Virtual Thread
      ↓
并发 AI
      ↓
Artifact[]
      ↓
Redis Draft
```

附件明确建议：

> Java 21 Virtual Threads 或 Spring ThreadPoolTaskExecutor + CompletableFuture。



第一版建议直接：

```java
@Component
public class VirtualThreadWorkerExecutor
        implements WorkerExecutor {

    private final ExecutorService executor =
            Executors.newVirtualThreadPerTaskExecutor();

    @Override
    public CompletableFuture<WorkerResult> submit(
            SubTask subTask) {

        return CompletableFuture.supplyAsync(
                () -> execute(subTask),
                executor
        );
    }

    private WorkerResult execute(
            SubTask subTask) {

        // Worker 执行逻辑

        return null;
    }
}
```

这才是当前需求文档基线下正确的实现方向。

------

# 七、但 Virtual Thread ≠ 无限并发

这个地方开发时要特别注意。

不能写成：

```java
for (SubTask subTask : subTasks) {
    executor.submit(...);
}
```

然后认为 Java 21 虚拟线程可以无限打 DeepSeek。

仍然需要：

```text
Virtual Thread
       +
并发信号量 Semaphore
       +
AI Provider Rate Limit
       +
Task级 maxConcurrency
```

例如：

```java
private final Semaphore semaphore =
        new Semaphore(10);
```

Worker：

```java
private WorkerResult execute(SubTask subTask) {

    boolean acquired = false;

    try {

        semaphore.acquire();
        acquired = true;

        return doExecute(subTask);

    } catch (InterruptedException e) {

        Thread.currentThread().interrupt();

        throw new RuntimeException(e);

    } finally {

        if (acquired) {
            semaphore.release();
        }
    }
}
```

这样：

```text
Virtual Thread 可以很多
        ↓
实际 AI 并发最多 10
```

这个设计更适合真实的 DeepSeek API 调用。

------

# 八、Spring AI 也应该提升到新的 Provider 抽象

需求文档要求：

> Spring AI + OpenAI 兼容协议 + DeepSeek。



所以不要让：

```text
PlanGenerator
Worker
PatternService
```

直接依赖 DeepSeek。

应该：

```java
public interface LlmProvider {

    LlmResponse chat(
            LlmRequest request
    );

    CompletableFuture<LlmResponse> chatAsync(
            LlmRequest request
    );
}
```

然后：

```java
@Component
public class DeepSeekProvider
        implements LlmProvider {

    private final ChatClient chatClient;

    public DeepSeekProvider(
            ChatClient chatClient) {

        this.chatClient = chatClient;
    }

    @Override
    public LlmResponse chat(
            LlmRequest request) {

        String content =
                chatClient
                    .prompt()
                    .system(request.systemPrompt())
                    .user(request.userPrompt())
                    .call()
                    .content();

        return new LlmResponse(content);
    }
}
```

------

# 九、最终 Engine 的 AI 调用关系

应该是：

```text
                    ┌───────────────┐
                    │ LlmProvider   │
                    └───────┬───────┘
                            │
                 ┌──────────┴──────────┐
                 ↓                     ↓
        DeepSeekProvider         OtherProvider
                 │
                 ↓
          Spring AI ChatClient
                 │
                 ↓
             DeepSeek
```

这样后面换模型，不影响：

```text
PlanGenerator
Worker
Pattern
Context
```

------

# 十、最终结论

所以这次不是简单地说：

> “把 Java 8 改成 Java 21。”

而是要把上一版 Engine **整体按照需求文档 24.1 + 24.2 重构一次**。

当前项目的正式开发基线应该锁定为：

```text
┌─────────────────────────────────────┐
│        AI Artifact & Task Engine    │
├─────────────────────────────────────┤
│ JDK              21                 │
│ Spring Boot      3.x                │
│ Spring AI        兼容版本           │
│ DeepSeek         OpenAI Compatible  │
│ MySQL            8.0+               │
│ Redis            7+/8.x             │
│ Caffeine         稳定兼容版本        │
├─────────────────────────────────────┤
│ Pattern          Caffeine/Redis/DB  │
│ Skill            SPI + Registry     │
│ Context          Snapshot + Budget  │
│ Plan             JSON + HITL        │
│ DAG              Dependency Graph   │
│ Worker           Virtual Thread     │
│ Artifact         Parser/Validator  │
│ Draft            Redis              │
│ Adopted          MySQL + Disk       │
└─────────────────────────────────────┘
```

而且需求文档明确要求的核心工程模块就是 `api / domain / skill / context / pattern / planning / execution / artifact / memory / persistence / security / observability / provider`。

**因此，后面我们继续写 Java Engine 时，我会以这份 V1.0 需求文档的 24.2 技术基线作为唯一版本依据，不再使用你之前其他项目的 Spring Boot 2.1.2 / Java 8。**

下一版如果继续往下落，我建议直接把之前那份 **“Java Engine 核心类详细代码骨架”完整重做成 Spring Boot 3 + Java 21 版本**，包括 `Record DTO、Domain、Enum、Skill SPI、Pattern、Context、Plan、DAG、Virtual Thread Worker、Artifact、Redis Draft、MySQL Repository`，并且严格对应你这份需求文档的 24.1 包结构。