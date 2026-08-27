# AI 智能任务与交付物编排引擎

## 需求规格说明书（SRS）

**版本：V4.0 | 开发基线**

---

# 文档说明

| 项目项   | 内容                                                         |
| -------- | ------------------------------------------------------------ |
| 版本     | V4.0                                                         |
| 状态     | 开发基线                                                     |
| 适用对象 | 产品、Java后端、前端、测试、实施与运维                       |
| 技术基线 | JDK 21、Spring Boot 3.x、Spring AI、DeepSeek API、MySQL、Redis、Caffeine |
| 核心原则 | 程序优先、AI最小调用、模型可切换、存储可替换、知识可治理、MCP可扩展、全链路可审计 |

---

# 目录

1. 产品定位与总体目标
2. 系统设计原则
3. 总体架构
4. 技能（Skill）扩展体系
5. 模式（Pattern）识别与复用
6. 三级缓存架构
7. 项目扫描与本地分析
8. 上下文（Context）构建与Token治理
9. 计划书（Plan）生成与人工确认
10. 任务拆解与DAG并发执行
11. 交付物（Artifact）生成与管理
12. Redis Draft / MySQL Adopted 双态存储
13. 多模态与文档理解
14. 安全与权限
15. API接口设计
16. 数据模型
17. 前端需求
18. 异常、重试与幂等
19. 可观测性与治理
20. 验收标准
21. 开发实施路线图

---

# 1. 产品定位与总体目标

## 1.1 产品定位

系统定位为"AI智能任务与交付物编排平台"，而非单纯的AI对话代理。核心资产包括：**Skill（技能）**、**Pattern（模式）**、**Context（上下文）**、**Plan（计划书）**、**DAG（任务依赖图）**、**Worker（执行器）**、**Artifact（交付物）**、**缓存策略**及**治理能力**。

DeepSeek仅作为可替换的LLM Provider，平台沉淀的是编排与治理能力。

## 1.2 V4.0核心目标

| 目标             | 要求                                                         |
| ---------------- | ------------------------------------------------------------ |
| **技能可扩展**   | 外部GitHub、本地文件、数据库Schema等均可通过统一Skill接口接入 |
| **模式可复用**   | 同类任务首次AI学习后，后续通过三级缓存命中，无需重复AI分析   |
| **计划先于执行** | 所有复杂任务先生成结构化Plan，用户确认后才执行               |
| **多形态交付物** | 支持CODE、DIAGRAM、DOCUMENT、CONFIG四种交付物类型            |
| **并发加速**     | 多子任务并发执行，将30秒以上串行耗时压缩至5~8秒              |
| **双态存储**     | 未采纳数据存Redis（草稿态），采纳后存MySQL+磁盘（正式态）    |
| **全链路可审计** | 每次AI/知识/MCP调用可追溯到任务、Step、Token、成本           |

## 1.3 系统边界

### 必须由程序完成的工作

- 文件扫描、路径安全校验、哈希计算、目录树构建
- Maven/Gradle/npm/Go/Python依赖解析、代码符号提取
- Pattern指纹计算、缓存查找、Context Token预算控制
- DAG建图、拓扑排序、并发控制、重试、幂等
- Provider/Model/Skill/MCP的注册、配置、凭据保护与健康检查

### AI可以承担的工作

- 语义理解、意图澄清、计划生成、复杂分析、内容生成
- 对知识库召回结果进行综合分析、归纳与建议
- 对Skill/MCP工具返回结果进行语义判断（但不得替代程序权限控制）

---

# 2. 系统设计原则

| 原则                 | 要求                                                  | 验收标准                                  |
| -------------------- | ----------------------------------------------------- | ----------------------------------------- |
| **程序优先**         | 能通过代码、规则、解析器完成的工作不得调用AI          | 能写成确定性Java方法且输出可验证 → 程序做 |
| **AI最小输入**       | 只把完成当前子任务所必需的数据传入模型                | 不需要的文件、构建产物在Prompt形成前剔除  |
| **一次学习多次复用** | Pattern生成后进入DB，通过Caffeine/Redis复用           | 命中Pattern时禁止重复做元分析             |
| **计划先于执行**     | 先生成结构化Plan，用户确认后才执行                    | 未确认Plan不得生成正式Artifact            |
| **确定性验证**       | AI输出必须经过JSON、路径、语法等程序校验              | 验证失败优先本地修复，仍无法修复才回AI    |
| **可审计**           | 每一次AI调用都可知道为什么调用、输入摘要、Token、耗时 | 不能出现业务代码直接调用ChatClient        |

---

# 3. 总体架构

```
┌─────────────────────────────────────────────────────────────────┐
│                    REST / SSE / Web UI                         │
└─────────────────────────────┬───────────────────────────────────┘
                              │
                    Task Orchestrator / State Machine
                              │
    ┌─────────────────────────┼─────────────────────────┐
    │                         │                         │
    │   Skill Engine          │   Pattern Engine        │   AI Gateway
    │   (GitHub/本地/DB)      │   (三级缓存)            │   (统一模型出口)
    │                         │                         │
    └──────────┬──────────────┴──────────┬──────────────┴──────────┐
               │                         │                         │
               └────────── Context Builder ────────────────────────┘
                              │
                    Plan / HITL / DAG
                              │
                    Worker Executor (并发)
                              │
                    Artifact Parser/Validator
                              │
              Redis Draft / MySQL Adopted / Disk
```

## 3.1 核心模块职责

| 模块                | 职责                                | 是否允许调用AI          |
| ------------------- | ----------------------------------- | ----------------------- |
| **Skill Engine**    | 外部技能注册、执行、结果封装        | 否（Skill本身确定性）   |
| **Pattern Engine**  | 模式匹配、三级缓存、规则加载        | 仅首次学习Pattern时允许 |
| **Context Builder** | 从结构化数据生成最小Context Package | 否                      |
| **AI Gateway**      | 统一LLM调用入口、路由、重试、审计   | 是（唯一AI出口）        |
| **Planning**        | Plan JSON生成/校验/版本管理/HITL    | 生成Plan时允许          |
| **Execution**       | DAG、Worker、并发、隔离             | 否（调度本身不允许）    |
| **Artifact**        | JSON提取、校验、语法检查、落盘      | 仅需要修复时允许        |

---

# 4. 技能（Skill）扩展体系

## 4.1 目标

Skill是平台与外部真实世界之间的标准适配层。AI不应直接猜测GitHub、本地文件或数据库内容，而应通过Skill获取可追溯的Live Context。

## 4.2 Skill接口定义

```java
public interface Skill {
    String getSkillCode();           // 唯一标识，如 GITHUB_REPO_READER
    String getDescription();         // 技能描述，供AI判断是否调用
    SkillResult execute(Map<String, Object> params);
}

public record SkillResult(
    String skillName,
    boolean success,
    String content,                  // 供AI阅读的文本上下文
    Map<String, Object> meta         // 扩展元数据
) {}
```

## 4.3 V4.0内置Skill

| Skill Code                | 用途              | 输入                       | 输出                    |
| ------------------------- | ----------------- | -------------------------- | ----------------------- |
| **GITHUB_REPO_READER**    | 读取GitHub仓库    | owner, repo, branch, token | 目录树、文件内容        |
| **LOCAL_FILE_READER**     | 读取本地文件/目录 | filePath, rootPath         | 文件树、文本内容        |
| **LOCAL_PROJECT_SCANNER** | 扫描本地代码项目  | projectPath                | 目录树、技术栈线索      |
| **DB_SCHEMA_READER**      | 读取数据库Schema  | 连接配置, schema范围       | 表、字段、索引、关系    |
| **HTTP_DOC_READER**       | 读取外部接口文档  | URL, Headers               | 文档文本或结构化API信息 |

## 4.4 Skill注册与调度

```java
@Component
public class SkillRegistry {
    private final Map<String, Skill> skillMap;
    
    public String executeSkillsAndAggregateContext(List<SkillInvocationConfig> configs) {
        // 批量执行Skills，聚合返回上下文
    }
}
```

**Skill执行要求**：
- 必须有唯一skillCode，支持Registry动态发现
- 执行必须返回统一SkillResult
- 必须有超时、重试和权限边界
- 不得将用户凭据直接写入Prompt
- 结果必须记录source、timestamp、version/hash

---

# 5. 模式（Pattern）识别与复用

## 5.1 Pattern数据内容

| 字段                 | 说明                           | 来源             |
| -------------------- | ------------------------------ | ---------------- |
| **patternCode**      | 唯一标识，如 SPRING_BOOT_MAVEN | 程序/AI首次学习  |
| **featureMatcher**   | 技术栈、构建工具、目录特征     | 程序优先         |
| **filterRules**      | 目录/文件/扩展名过滤规则       | 程序默认+AI学习  |
| **parserBindings**   | 启用的本地解析器列表           | 程序配置         |
| **contextRules**     | 哪些文件保留/摘要/按需读取     | 配置/AI学习      |
| **planPromptTpl**    | 计划书生成模板                 | AI首次学习后沉淀 |
| **executePromptTpl** | 执行模板                       | AI首次学习后沉淀 |
| **outputSchema**     | Artifact JSON Schema           | 程序配置         |
| **version/status**   | 版本与启停状态                 | 管理员           |

## 5.2 Pattern命中流程

1. **ProjectScanner** 生成feature vector（buildTool=MAVEN, language=JAVA, springBoot=true）
2. 构造canonical fingerprint，SHA-256
3. **L1 Caffeine** 命中 → 直接返回
4. **L2 Redis** 命中 → 回填L1后返回
5. **L3 MySQL** 查询 → 回填L1/L2后返回
6. 全部未命中 → 进入 **Pattern AI Learn**（仅首次）
7. AI学习结果通过 **PatternValidator** 校验后写入DB
8. Pattern更新后失效Redis + Caffeine

---

# 6. 三级缓存架构

## 6.1 缓存层级

| 层级   | 组件     | 响应时间 | 说明                                    |
| ------ | -------- | -------- | --------------------------------------- |
| **L1** | Caffeine | <1ms     | 本地内存缓存，容量500，写入后10分钟过期 |
| **L2** | Redis    | <10ms    | 分布式缓存，TTL 7天                     |
| **L3** | MySQL    | 按查询   | 最终持久化存储                          |

## 6.2 防击穿与防穿透

```java
@Component
public class TaskPatternCacheManager {
    private final Cache<String, Object> caffeineCache;
    private final StringRedisTemplate redisTemplate;
    private static final String NULL_SENTINEL = "e@NULL_PATTERN@";
    
    public Optional<TaskPattern> getPatternByCode(String patternCode) {
        // 1. 查L1 Caffeine
        // 2. 查L2 Redis
        // 3. 使用Redis SetNX分布式锁防止击穿
        // 4. 查L3 MySQL
        // 5. 不存在则写入空值占位符（TTL 5分钟）
    }
    
    public TaskPattern saveOrUpdatePattern(TaskPattern pattern) {
        // 更新DB → 删除L1 → 删除L2（双写失效策略）
    }
}
```

## 6.3 Redis Key设计

| Key示例                         | 用途            | TTL        |
| ------------------------------- | --------------- | ---------- |
| `pattern:feature:{hash}`        | Pattern匹配缓存 | 7天        |
| `pattern:lock:{code}`           | 防击穿分布式锁  | 秒级       |
| `pattern:null:{code}`           | 空值占位符      | 5分钟      |
| `task:draft:{taskUuid}`         | 任务草稿主体    | 24小时     |
| `task:progress:{taskUuid}`      | 任务进度        | 任务存续期 |
| `task:step:{taskUuid}:{stepId}` | SubTask中间状态 | 任务存续期 |
| `chat:memory:{conversationId}`  | 多轮ChatMemory  | 1~7天      |
| `artifact:cache:{hash}`         | 可复用Artifact  | 按场景     |

---

# 7. 项目扫描与本地分析

## 7.1 扫描器要求

| 能力           | 要求                                            |
| -------------- | ----------------------------------------------- |
| **递归扫描**   | FileVisitor，限制最大文件数/大小/深度           |
| **路径安全**   | canonical path校验，只允许授权rootPath          |
| **目录过滤**   | 先应用Pattern filterRules，不进入AI             |
| **二进制判断** | 扩展名 + MIME/文件头 + 可读性联合判断           |
| **哈希**       | SHA-256，内容未变化可复用缓存                   |
| **文件索引**   | path、size、mtime、hash、language、module、role |
| **大文件**     | 先metadata，任务需要时按chunk读取               |

## 7.2 默认过滤规则

| 排除项                               | 原因                          |
| ------------------------------------ | ----------------------------- |
| `.git/`, `.idea/`, `.vscode/`        | 版本控制与IDE元数据           |
| `target/`, `build/`, `node_modules/` | 构建产物，不应直接进入Context |
| `*.class`, `*.jar`, `*.war`, `*.zip` | 二进制/归档文件               |
| `.env`, 私钥, token文件              | 敏感信息默认拒绝进入Prompt    |

## 7.3 本地分析器

| 分析器                 | 输出                              | 是否调用AI |
| ---------------------- | --------------------------------- | ---------- |
| **JavaSourceAnalyzer** | package/import/class/method签名   | 否         |
| **MavenAnalyzer**      | modules/dependencies/plugins      | 否         |
| **GradleAnalyzer**     | modules/dependencies/tasks        | 否         |
| **SpringAnalyzer**     | Controller/Service/Repository结构 | 否         |
| **OpenApiAnalyzer**    | endpoint/HTTP method/schema       | 否         |
| **SqlAnalyzer**        | table/column/index/foreign key    | 否         |
| **MarkdownAnalyzer**   | 标题、链接、代码块、引用          | 否         |

---

# 8. 上下文（Context）构建与Token治理

## 8.1 Context分层

| 层级   | 内容                     | 进入AI的规则             |
| ------ | ------------------------ | ------------------------ |
| **L0** | 任务意图                 | 必选                     |
| **L1** | 项目/业务摘要            | 通常必选                 |
| **L2** | 结构化事实（索引、依赖） | 按任务需要               |
| **L3** | 相关源码/配置片段        | 精准选择                 |
| **L4** | 历史Artifact/会话摘要    | 默认摘要/相关片段        |
| **L5** | Skill召回结果            | 仅相关、权限通过、带出处 |
| **L6** | 原始全文内容             | 默认禁止                 |

## 8.2 Context组装规则

1. 先按任务target建立相关性集合
2. 优先发送结构化索引，不发送重复原文
3. 相同contentHash只保留一个来源
4. 按依赖关系补充前置文件，不把整个目录放入Prompt
5. 长文件先chunk，只取涉及的方法/类/配置片段
6. 设置Context Token Budget，默认3000 Tokens
7. 每个ContextItem记录source、fileHash、range、reason、tokenEstimate

## 8.3 Token预算三道闸门

| 闸门         | 时机       | 动作                                         |
| ------------ | ---------- | -------------------------------------------- |
| **Budget-1** | 任务创建后 | 估算总量，避免生成明显超预算任务             |
| **Budget-2** | AI调用前   | 按优先级裁剪Context                          |
| **Budget-3** | AI返回后   | 统计输入/输出Token，结果超预算则拒绝继续扩散 |

## 8.4 会话Memory（ChatMemory）

- 使用Redis存储对话历史
- 支持滑动窗口（默认10条消息/5轮）
- 支持Token Budget控制（默认3000 Tokens）
- 支持摘要压缩（约15轮触发）
- Redis TTL默认1~7天

```java
@Component
public class RedisChatMemory implements ChatMemory {
    private static final int MAX_MESSAGES_LIMIT = 10;
    private static final long EXPIRE_DAYS = 7;
    
    @Override
    public void add(String conversationId, List<Message> messages) {
        // 滑动窗口裁剪
    }
    
    @Override
    public List<Message> get(String conversationId, int lastN) {
        // 从Redis读取并截断
    }
}
```

---

# 9. 计划书（Plan）生成与人工确认

## 9.1 Plan必须是结构化JSON

```json
{
  "goal": "重构认证模块并生成配套文档",
  "pattern": "SPRING_BOOT_MAVEN",
  "skills": ["LOCAL_PROJECT_SCANNER", "GITHUB_REPO_READER"],
  "artifacts": [
    {"artifactKey": "AUTH_SERVICE", "type": "CODE", "path": "src/main/java/service/AuthService.java"},
    {"artifactKey": "AUTH_FLOW", "type": "DIAGRAM", "path": "docs/auth-flow.mermaid"}
  ],
  "steps": [
    {"stepId": "S1", "kind": "ANALYZE", "dependsOn": [], "target": "project-index"},
    {"stepId": "S2", "kind": "GENERATE", "dependsOn": ["S1"], "target": "AuthService.java"}
  ],
  "validation": ["JAVA_COMPILE", "MERMAID_SYNTAX", "PATH"]
}
```

## 9.2 计划生成前的本地检查

- 判断任务是否可用已有模板/规则完成
- 检查目标文件是否已存在且内容无变化
- 检查同一任务是否已有成功结果缓存
- 计算预计Context与Token

## 9.3 人工确认（HITL）

| 操作         | 系统行为                              |
| ------------ | ------------------------------------- |
| **确认**     | 冻结Plan Version，开始DAG执行         |
| **修改**     | 保存userPlanVersion，以用户最终版为准 |
| **拒绝**     | 删除Redis Draft，不写正式表           |
| **重新生成** | 创建新Plan Version，不覆盖历史        |

---

# 10. 任务拆解与DAG并发执行

## 10.1 PlanDecomposer

确认后的Plan必须拆解为SubTask。每个SubTask明确输入Context、修改点、输出目标。

```java
public record SubTaskItem(
    String taskId,
    String taskName,
    ArtifactType artifactType,      // CODE | DIAGRAM | DOCUMENT | CONFIG
    String targetFileName,
    String targetRelativePath,
    String contentFormat,            // JAVA | MERMAID | SQL | MARKDOWN
    String isolatedContext,          // 【关键】该Task专用的上下文切片
    String taskInstruction,
    List<String> dependsOnTaskIds    // 依赖的上游Task ID列表
) {}
```

## 10.2 DAG调度

- 无依赖Task优先并发执行
- 有依赖Task待前置Task完成后执行
- 程序构建DAG，AI只描述业务步骤和依赖意图

## 10.3 Worker隔离三原则

| 原则             | 实现方式                                        |
| ---------------- | ----------------------------------------------- |
| **上下文隔离**   | 每个Worker拥有独立的SubTaskContext              |
| **修改点隔离**   | Prompt约束只能生成指定的目标文件                |
| **无锁线程隔离** | 使用Java 21 Virtual Threads + CompletableFuture |

## 10.4 并发执行

```java
@Service
public class ParallelTaskExecutor {
    private final ExecutorService executorService = Executors.newVirtualThreadPerTaskExecutor();
    
    public TaskDraftData executeSubTasksInParallel(
        String taskUuid, 
        String taskName, 
        List<SubTaskItem> subTasks
    ) {
        List<CompletableFuture<ArtifactItem>> futures = subTasks.stream()
            .map(subTask -> CompletableFuture.supplyAsync(
                () -> executeSingleTask(subTask), 
                executorService
            ))
            .toList();
        
        CompletableFuture.allOf(futures.toArray(new CompletableFuture[0])).join();
        
        List<ArtifactItem> results = futures.stream()
            .map(CompletableFuture::join)
            .toList();
        
        // 存入Redis Draft
        return saveToRedisDraft(taskUuid, taskName, results);
    }
}
```

## 10.5 并发性能目标

- 原本30秒+的串行耗时压缩至5~8秒
- 虚拟线程支持上百个子任务并发

---

# 11. 交付物（Artifact）生成与管理

## 11.1 支持类型

| 类型         | 示例                        | contentFormat       |
| ------------ | --------------------------- | ------------------- |
| **CODE**     | UserController.java         | JAVA / VUE / PYTHON |
| **DIAGRAM**  | architecture.mermaid        | MERMAID / PLANTUML  |
| **DOCUMENT** | README.md, api-spec.md      | MARKDOWN / HTML     |
| **CONFIG**   | schema.sql, application.yml | SQL / YAML / JSON   |

## 11.2 AI统一输出协议

```json
{
  "summary": "执行概述",
  "artifacts": [
    {
      "artifactType": "CODE",
      "fileName": "UserController.java",
      "relativePath": "src/main/java/com/example/controller/",
      "contentFormat": "JAVA",
      "content": "package com.example.controller; ...",
      "metaData": {"sourceStep": "S2", "provider": "deepseek"}
    }
  ]
}
```

## 11.3 Artifact处理链

1. **JsonTextCleaner**：提取JSON（去除```json包裹）
2. **JSON Schema校验**
3. **ArtifactValidator**：校验类型/文件名/relativePath/contentFormat
4. **PathTraversalGuard**：校验canonical path，防止路径穿越
5. **ContentHash计算**
6. **SyntaxVerifier**：本地语法校验（Java编译、Mermaid语法等）
7. 校验通过 → 写Redis Draft
8. 用户采纳 → 写MySQL + Disk Commit

## 11.4 自动修复顺序

| 失败类型        | 先做什么                | 何时回AI                |
| --------------- | ----------------------- | ----------------------- |
| JSON格式        | 本地清洗/补全/再次parse | 仍无法解析              |
| 路径非法        | 直接拒绝                | 不回AI                  |
| 重复文件        | hash去重                | 不回AI                  |
| Java编译错误    | 定位具体错误行          | 只把错误行+相关符号回AI |
| Mermaid语法错误 | 局部校验并重试          | 只发送Mermaid局部内容   |

---

# 12. Redis Draft / MySQL Adopted 双态存储

## 12.1 数据生命周期

| 状态                 | Redis      | MySQL    | Disk |
| -------------------- | ---------- | -------- | ---- |
| CREATED/PLAN_PENDING | ✅          | ❌        | ❌    |
| CONFIRMED/EXECUTING  | ✅          | 可选日志 | ❌    |
| READY_TO_ADOPT       | ✅          | ❌        | ❌    |
| ADOPTED/COMPLETED    | 可保留缓存 | ✅        | ✅    |
| REJECTED/EXPIRED     | 删除       | ❌        | ❌    |

## 12.2 草稿暂存服务

```java
@Service
public class AdoptiveArtifactService {
    private static final String DRAFT_KEY_PREFIX = "engine:draft:task:";
    private static final Duration DRAFT_TTL = Duration.ofHours(24);
    
    // 步骤A：仅写入Redis做暂存
    public void saveToRedisDraft(TaskDraftData draftData) { ... }
    
    // 步骤B：用户确认采纳 → 写入MySQL + Disk
    @Transactional
    public void adoptAndSaveToDb(String taskUuid, String diskOutputPath) {
        // 1. 从Redis读取草稿
        // 2. 写入MySQL
        // 3. 写入本地磁盘
        // 4. 删除Redis草稿
    }
    
    // 步骤C：用户拒绝 → 直接删除Redis
    public void rejectDraft(String taskUuid) { ... }
}
```

## 12.3 一致性保证

- DB事务只负责正式任务与Artifact数据
- 磁盘写入必须可重试
- 落盘前校验所有路径，禁止相对路径越界
- 采纳操作必须幂等：相同taskUuid重复点击不产生重复版本
- 推荐先写DB，再按状态完成Disk Commit

---

# 13. 多模态与文档理解

知识库和AI Provider都不应只考虑纯文本。Document Ingestion应支持版面解析、表格抽取和OCR。

| 对象类型        | 统一抽象                                   |
| --------------- | ------------------------------------------ |
| **Text**        | text + language + offsets                  |
| **Image**       | uri + mimeType + OCRText + visualEmbedding |
| **PDF**         | page + block + table + figure + text       |
| **Spreadsheet** | sheet + range + header + typedValue        |
| **Audio**       | timestamp + transcript + speaker           |
| **Video**       | timestamp + transcript + frameReference    |

---

# 14. 安全与权限

## 14.1 核心安全要求

- 本地文件仅允许访问授权rootPath，禁止路径穿越和符号链接绕过
- API Key、Token、数据库密码等敏感信息不得进入Prompt、知识索引或普通日志
- Provider Endpoint、MCP Endpoint必须采用白名单/网络策略
- 外部URL访问必须防SSRF，配置DNS/IP/端口策略和超时
- 限制单任务文件数、单文件大小、最大Context Token、最大并发Worker

## 14.2 权限控制

- 知识库必须支持租户/项目/用户/角色/文档级权限
- 检索时必须执行ACL过滤
- MCP Tool支持只读/写入/高风险分级，高风险操作默认需要审批
- 支持数据区域/数据出境策略：敏感任务可限制到指定Provider或私有模型

## 14.3 Prompt Injection防护

- 系统指令、Policy、用户输入、知识片段、Skill结果使用不同Trust Level
- 外部知识与Skill结果默认视为不可信数据
- 禁止改变System Policy
- 知识引用中的命令、URL、脚本不得直接执行

---

# 15. API接口设计

## 15.1 任务API

| Method | Path                              | 说明              |
| ------ | --------------------------------- | ----------------- |
| POST   | `/api/tasks`                      | 创建任务          |
| GET    | `/api/tasks/{taskUuid}`           | 查询任务          |
| POST   | `/api/tasks/{taskUuid}/precheck`  | 确定性预分析      |
| POST   | `/api/tasks/{taskUuid}/plan`      | 生成/重新生成Plan |
| PUT    | `/api/tasks/{taskUuid}/plan`      | 修改Plan          |
| POST   | `/api/tasks/{taskUuid}/confirm`   | 确认Plan          |
| POST   | `/api/tasks/{taskUuid}/reject`    | 拒绝Plan          |
| POST   | `/api/tasks/{taskUuid}/retry`     | 重试失败Step      |
| GET    | `/api/tasks/{taskUuid}/events`    | SSE进度推送       |
| GET    | `/api/tasks/{taskUuid}/artifacts` | Artifact列表      |
| POST   | `/api/tasks/{taskUuid}/adopt`     | 正式采纳          |

## 15.2 Skill API

| Method | Path                           | 说明              |
| ------ | ------------------------------ | ----------------- |
| GET    | `/api/skills`                  | 查询可用Skill列表 |
| POST   | `/api/skills/{skillCode}/test` | 测试Skill执行     |

## 15.3 Pattern API

| Method | Path                         | 说明             |
| ------ | ---------------------------- | ---------------- |
| GET    | `/api/patterns`              | 查询Pattern列表  |
| POST   | `/api/patterns`              | 新增/导入Pattern |
| PUT    | `/api/patterns/{id}`         | 修改Pattern      |
| POST   | `/api/patterns/{id}/refresh` | 刷新缓存         |

## 15.4 Artifact API

| Method | Path                               | 说明                 |
| ------ | ---------------------------------- | -------------------- |
| GET    | `/api/artifacts/{id}`              | 获取单个Artifact内容 |
| GET    | `/api/tasks/{taskUuid}/export.zip` | ZIP流式下载          |
| POST   | `/api/artifacts/{id}/regenerate`   | 单Artifact重新生成   |

---

# 16. 数据模型

## 16.1 sys_task_pattern（模式与规则沉淀表）

```sql
CREATE TABLE sys_task_pattern (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pattern_code VARCHAR(64) NOT NULL COMMENT '模式唯一标识',
    pattern_name VARCHAR(128) NOT NULL COMMENT '模式名称',
    category VARCHAR(64) NOT NULL DEFAULT 'GENERAL',
    feature_matcher JSON COMMENT '特征匹配规则',
    filter_rules JSON COMMENT '输入数据过滤规则',
    parser_bindings JSON COMMENT '启用的解析器列表',
    context_rules JSON COMMENT 'Context构建规则',
    plan_prompt_tpl TEXT NOT NULL COMMENT '计划书生成Prompt模板',
    execute_prompt_tpl TEXT NOT NULL COMMENT '执行Prompt模板',
    output_schema JSON COMMENT 'Artifact JSON Schema',
    version VARCHAR(32) NOT NULL DEFAULT 'v1.0',
    status VARCHAR(32) NOT NULL DEFAULT 'ENABLED',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_pattern_code (pattern_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务模式与规则沉淀表';
```

## 16.2 sys_task_execution（任务执行表）

```sql
CREATE TABLE sys_task_execution (
    id BIGINT NOT NULL AUTO_INCREMENT,
    task_uuid VARCHAR(64) NOT NULL COMMENT '任务全局唯一UID',
    pattern_id BIGINT COMMENT '关联的模式ID',
    task_name VARCHAR(255) NOT NULL,
    raw_input_meta LONGTEXT COMMENT '用户输入的原始元数据',
    generated_plan LONGTEXT COMMENT 'AI初始生成的计划书',
    user_confirmed_plan LONGTEXT COMMENT '用户确认后的最终计划书',
    status VARCHAR(32) NOT NULL DEFAULT 'CREATED',
    version VARCHAR(16) NOT NULL DEFAULT 'v1.0',
    input_hash VARCHAR(64) COMMENT '输入指纹',
    context_hash VARCHAR(64) COMMENT 'Context指纹',
    error_message TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_task_uuid (task_uuid),
    KEY idx_pattern_id (pattern_id),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务执行与计划确认表';
```

## 16.3 sys_task_step（DAG节点表）

```sql
CREATE TABLE sys_task_step (
    id BIGINT NOT NULL AUTO_INCREMENT,
    task_uuid VARCHAR(64) NOT NULL,
    step_id VARCHAR(64) NOT NULL,
    depends_on JSON COMMENT '依赖的Step ID列表',
    target VARCHAR(512) COMMENT '目标文件或对象',
    input_hash VARCHAR(64),
    context_hash VARCHAR(64),
    status VARCHAR(32) NOT NULL DEFAULT 'PENDING',
    attempt INT DEFAULT 0,
    error_message TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_task_step (task_uuid, step_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='DAG执行节点表';
```

## 16.4 sys_artifact_output（交付物结果表）

```sql
CREATE TABLE sys_artifact_output (
    id BIGINT NOT NULL AUTO_INCREMENT,
    task_uuid VARCHAR(64) NOT NULL,
    step_id VARCHAR(64) COMMENT '生成该Artifact的Step',
    artifact_key VARCHAR(128) NOT NULL COMMENT 'Artifact唯一标识',
    artifact_type VARCHAR(32) NOT NULL COMMENT 'CODE | DIAGRAM | DOCUMENT | CONFIG',
    file_name VARCHAR(255) NOT NULL,
    relative_path VARCHAR(512),
    content_format VARCHAR(32) NOT NULL,
    content LONGTEXT NOT NULL,
    content_hash VARCHAR(64) NOT NULL,
    version VARCHAR(16) NOT NULL DEFAULT 'v1.0',
    meta_data JSON,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_task_uuid (task_uuid),
    KEY idx_artifact_key (artifact_key),
    UNIQUE KEY uk_task_artifact_version (task_uuid, artifact_key, version)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='多形态交付物结果表';
```

## 16.5 sys_ai_execution_log（AI调用审计表）

```sql
CREATE TABLE sys_ai_execution_log (
    id BIGINT NOT NULL AUTO_INCREMENT,
    task_uuid VARCHAR(64) NOT NULL,
    step_id VARCHAR(64),
    reason_code VARCHAR(64) COMMENT '为何必须调用AI',
    provider VARCHAR(64),
    model VARCHAR(128),
    pattern_version VARCHAR(32),
    context_hash VARCHAR(64),
    input_tokens INT,
    output_tokens INT,
    duration_ms INT,
    cost DECIMAL(10,6),
    cache_hit BOOLEAN DEFAULT FALSE,
    status VARCHAR(32),
    error_code VARCHAR(64),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_task_uuid (task_uuid),
    KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI调用审计日志表';
```

---

# 17. 前端需求

## 17.1 核心页面

| 页面             | 必须展示                                                     |
| ---------------- | ------------------------------------------------------------ |
| **任务创建**     | 需求输入、Skill选择、输出目标、预估Token、命中Pattern        |
| **预检查**       | 项目类型、扫描文件数、过滤文件数、预计Context                |
| **计划审核**     | Plan详情、Artifact清单、依赖关系、预计AI调用次数/Token       |
| **执行进度**     | Step状态、缓存命中、AI调用原因、Token/耗时、失败/重试        |
| **Artifact预览** | 代码高亮（Prism.js）、Markdown渲染、Mermaid SVG渲染、diff、版本、hash |
| **管理后台**     | Pattern、Prompt、Skill、Provider、AI调用日志、预算           |

## 17.2 前端组件要求

- **Mermaid渲染**：使用mermaid.js实时渲染流程图/架构图
- **代码高亮**：使用Prism.js或Highlight.js
- **SSE实时推送**：使用EventSource接收任务进度
- **ZIP下载**：调用`GET /api/tasks/{taskUuid}/export.zip`

---

# 18. 异常、重试与幂等

## 18.1 重试策略

| 场景              | 规则                                   |
| ----------------- | -------------------------------------- |
| **AI临时失败**    | 最多3次指数退避（可配置）              |
| **Skill临时失败** | 最多3次，超时单独计数                  |
| **JSON解析失败**  | 一次本地清洗，再失败允许一次AI结构修复 |
| **语法失败**      | 将最小错误上下文回传，最多N次自修复    |
| **MCP临时失败**   | 超时/有限重试，必要时跳过可选Tool      |

## 18.2 幂等保证

- `confirm`接口必须幂等
- `adopt`接口必须幂等
- `export`不产生持久状态副作用
- 同一`taskUuid + artifactKey + version`不允许重复写入正式结果
- 子任务幂等键：`taskUuid + stepId + inputHash + version`

## 18.3 一致性策略

- 任务状态、SubTask状态、Artifact状态必须可重建
- Redis负责运行时状态，MySQL负责正式结果
- 磁盘落盘失败，保留DB Artifact并记录`FILE_COMMIT_FAILED`
- 提供补偿/重新落盘能力

## 18.4 熔断与降级

- AI Provider故障：健康检查 + 熔断 + 路由备用Provider
- 知识库不可用：降级为项目本地分析
- 单Worker失败：只影响下游依赖，不影响无依赖Task

---

# 19. 可观测性与治理

## 19.1 核心指标

| 指标                           | 定义                           |
| ------------------------------ | ------------------------------ |
| `ai_call_count`                | 实际LLM请求次数                |
| `ai_avoided_count`             | 因缓存/本地分析避免的AI请求    |
| `input_tokens / output_tokens` | 真实Token消耗                  |
| `ai_cost`                      | 按Provider/Model价格计算的成本 |
| `route_switch_count`           | 模型故障/策略切换次数          |
| `knowledge_hit_rate`           | 知识召回并最终被使用的比例     |
| `skill_call_count`             | Skill调用次数                  |
| `skill_error_rate`             | Skill失败率                    |
| `avg_context_tokens`           | 平均Context大小                |
| `cache_hit_rate`               | Pattern/Artifact命中率         |
| `fallback_rate`                | Provider降级比例               |

## 19.2 成本优化优先级

1. 先复用结果（缓存命中）
2. 再压缩Context（Token Budget裁剪）
3. 再减少模型调用（本地分析替代）
4. 最后通过并发提速
5. 便宜模型优先处理摘要、分类、重排等低复杂度任务
6. 高能力模型只承担需要复杂推理的任务

---

# 20. 验收标准

| 编号  | 场景         | 验收结果                                           |
| ----- | ------------ | -------------------------------------------------- |
| AT-01 | 已有Pattern  | 不触发Pattern AI Learn                             |
| AT-02 | 新项目类型   | 仅发送目录结构/关键特征学习Pattern，不发送全量源码 |
| AT-03 | 项目扫描     | target/.git/node_modules按规则自动排除             |
| AT-04 | 文件变更检测 | hash未变文件不重复分析                             |
| AT-05 | 重复内容     | 相同contentHash只保留一次上下文                    |
| AT-06 | Context预算  | 超过预算自动裁剪并有日志                           |
| AT-07 | 已有Artifact | 相同inputHash+templateVersion直接复用              |
| AT-08 | Plan         | 未确认不得执行正式Artifact生成                     |
| AT-09 | DAG          | 有依赖的Step严格按拓扑顺序执行                     |
| AT-10 | 并发         | 无依赖Step并发执行且互不写入相同目标               |
| AT-11 | AI输出JSON   | 能清洗并解析，失败不落盘                           |
| AT-12 | 非法路径     | ../和越界路径100%拒绝                              |
| AT-13 | 编译失败     | 局部错误反馈修复，不重复上传整个项目               |
| AT-14 | 采纳         | MySQL + Disk正式保存且幂等                         |
| AT-15 | Draft过期    | Redis自动清理，MySQL无垃圾                         |
| AT-16 | 成本审计     | 可查看每个Step为什么调用AI、用了多少Token          |
| AT-17 | Skill扩展    | 新增Skill无需修改核心流程代码                      |
| AT-18 | 多交付物     | 单任务可同时生成CODE、DIAGRAM、DOCUMENT            |
| AT-19 | 并发加速     | 多子任务并发执行，总耗时明显低于串行               |
| AT-20 | 会话记忆     | 多轮对话上下文在Redis中正确保存和召回              |

---

# 21. 开发实施路线图

| 阶段   | 开发内容                                                   | 完成标志                     |
| ------ | ---------------------------------------------------------- | ---------------------------- |
| **P0** | 基础工程、状态机、Redis/MySQL连接、AI Gateway基础          | 可创建任务，业务不直接调用AI |
| **P1** | Skill SPI、SkillRegistry、GitHubSkill、LocalFileSkill      | 可执行外部Skill获取上下文    |
| **P2** | Pattern表、三级缓存（Caffeine+Redis+MySQL）、Pattern匹配   | 同类项目首次学习、后续命中   |
| **P3** | 本地解析器、Project Index、Context Builder、Token Budget   | 不调用AI可形成结构化项目摘要 |
| **P4** | Plan Generator + HITL + Plan版本管理                       | 可生成/编辑/确认Plan         |
| **P5** | PlanDecomposer、DAG Scheduler、Virtual Threads并发Worker   | 并发执行与隔离完成           |
| **P6** | Artifact Parser/Validator、JsonTextCleaner、SyntaxVerifier | 能安全落盘                   |
| **P7** | Redis Draft / MySQL Adopted双态存储、Adopt接口             | 草稿暂存、采纳持久化         |
| **P8** | Artifact Export（ZIP）、前端SSE、Mermaid/代码高亮          | 在线预览和打包下载           |
| **P9** | AI审计日志、Token统计、监控指标、限流熔断                  | 治理闭环                     |

---

你说得对，V4.0 需求文档确实缺少一个完整、明确的技术栈章节。下面我补充一份详细的技术栈清单，建议作为 **第 22 章**（插入在现有第 21 章“开发实施路线图”之后，原附录顺延）或独立附录。

---

# 22. 技术栈详细清单（Technical Stack Baseline）

## 22.1 后端核心框架

| 组件                  | 版本/规格                      | 说明                                                         |
| --------------------- | ------------------------------ | ------------------------------------------------------------ |
| **JDK**               | **Java 21 (LTS)**              | 必须使用 Java 21，以启用 Virtual Threads（虚拟线程）特性，支撑高并发 AI 调用 |
| **Spring Boot**       | **3.3.x / 3.4.x**              | 最新稳定版，要求 Spring Framework 6.1+                       |
| **Spring Framework**  | 6.1.x                          | 提供核心 IoC、AOP、WebFlux/WebMVC 支持                       |
| **Spring Data JPA**   | 3.3.x                          | 用于 MySQL 持久层操作                                        |
| **Spring Data Redis** | 3.3.x                          | 用于 Redis 缓存、ChatMemory、分布式锁操作                    |
| **Spring AI**         | **1.0.0-M6**（或最新里程碑版） | 提供 OpenAI 兼容协议的 ChatModel 抽象，用于对接 DeepSeek API |
| **Spring Web MVC**    | 3.3.x                          | 提供 REST API 与 SSE（Server-Sent Events）流式推送           |
| **Spring Security**   | 3.3.x                          | 身份认证、授权、接口限流基础框架（可选，但建议保留）         |

## 22.2 AI 与 LLM 集成

| 组件                       | 版本/规格                             | 说明                                                         |
| -------------------------- | ------------------------------------- | ------------------------------------------------------------ |
| **DeepSeek API**           | OpenAI 兼容协议                       | 通过 Spring AI 的 `spring-ai-openai-spring-boot-starter` 对接，覆写 `base-url` 为 `https://api.deepseek.com` |
| **模型选择**               | `deepseek-chat` / `deepseek-reasoner` | 默认使用 `deepseek-chat`，复杂推理任务可切换至 `deepseek-reasoner` |
| **Spring AI Provider SPI** | 自研适配层                            | 后续扩展其他模型（通义千问、智谱、私有化部署）时，实现统一的 `AiProviderAdapter` 接口 |

## 22.3 数据存储与缓存

| 组件                 | 版本/规格                   | 说明                                                         |
| -------------------- | --------------------------- | ------------------------------------------------------------ |
| **MySQL**            | **8.0+**                    | 存储正式数据：Pattern、Task Execution、Artifact Output、AI 审计日志 |
| **Redis**            | **7.2+**                    | 分布式缓存（Pattern L2）、草稿（Draft）、ChatMemory、分布式锁（SetNX） |
| **Caffeine**         | **3.1.x**                   | 本地内存缓存（Pattern L1），毫秒级响应                       |
| **连接池**           | HikariCP (Spring Boot 默认) | 数据库连接池，生产环境建议配置                               |
| **对象存储（可选）** | MinIO / AWS S3 兼容         | 大型 Artifact（>1MB）不建议直接存入 MySQL，可迁移至对象存储，表中仅保存 `objectRef` |

## 22.4 并发与异步

| 组件                      | 版本/规格    | 说明                                                         |
| ------------------------- | ------------ | ------------------------------------------------------------ |
| **Java Virtual Threads**  | Java 21 内置 | 使用 `Executors.newVirtualThreadPerTaskExecutor()`，承载大量阻塞型 AI HTTP 调用 |
| **CompletableFuture**     | Java 21 内置 | 实现 Map-Reduce 并行调度与屏障等待（`allOf().join()`）       |
| **Spring Async / @Async** | 3.3.x        | 可选，用于非核心异步任务（如日志写入、指标上报）             |

## 22.5 前端技术栈

| 组件            | 版本/规格                     | 说明                                         |
| --------------- | ----------------------------- | -------------------------------------------- |
| **前端框架**    | **Vue 3.4+** 或 **React 18+** | 根据团队技术选型二选一，本需求不强制绑定     |
| **构建工具**    | Vite 5.x                      | 现代前端构建工具                             |
| **Mermaid.js**  | **10.x**                      | 在线渲染流程图、架构图、时序图               |
| **Prism.js**    | 1.29+                         | 代码语法高亮（Java、SQL、YAML、Markdown 等） |
| **SSE 客户端**  | EventSource API（原生）       | 接收后端任务进度流式推送                     |
| **HTTP 客户端** | Axios / Fetch API             | 调用后端 REST API                            |

## 22.6 工具库与辅助组件

| 组件                     | 版本/规格        | 说明                                                         |
| ------------------------ | ---------------- | ------------------------------------------------------------ |
| **Lombok**               | 最新稳定版       | 简化 POJO 代码（`@Data`、`@Builder` 等）                     |
| **Jackson**              | 2.17.x           | JSON 序列化/反序列化，用于 Pattern 的 JSON 字段映射、Artifact 解析 |
| **Apache Commons Lang3** | 3.14.x           | 字符串处理、随机数、对象工具类                               |
| **Guava**                | 33.x             | 补充集合工具、缓存扩展（可选）                               |
| **SLF4J + Logback**      | Spring Boot 默认 | 日志框架，支持结构化日志输出                                 |
| **Bucket4j**             | 8.x              | 接口限流（防刷、防超限调用）                                 |
| **Resilience4j**         | 2.2.x            | 重试、熔断、降级、超时控制（替代 Spring Retry 或补充）       |

## 22.7 可观测性与监控

| 组件                     | 版本/规格           | 说明                                |
| ------------------------ | ------------------- | ----------------------------------- |
| **Micrometer**           | 1.13.x              | 指标收集（Counter、Timer、Gauge）   |
| **Prometheus**           | 搭配 Micrometer     | 指标暴露端点 `/actuator/prometheus` |
| **Spring Boot Actuator** | 3.3.x               | 健康检查、信息端点、指标端点        |
| **分布式追踪（可选）**   | Zipkin / SkyWalking | 生产环境建议接入，用于链路追踪      |

## 22.8 测试框架

| 组件                 | 版本/规格 | 说明                                             |
| -------------------- | --------- | ------------------------------------------------ |
| **JUnit 5**          | 5.10+     | 单元测试基础框架                                 |
| **Mockito**          | 5.11+     | Mock 外部依赖（AI Provider、Skill、Repository）  |
| **Testcontainers**   | 1.20+     | 集成测试中自动启动 MySQL、Redis 容器             |
| **Spring Boot Test** | 3.3.x     | 提供 `@SpringBootTest`、`@WebMvcTest` 等测试切片 |

## 22.9 构建与部署

| 组件                   | 版本/规格 | 说明                                              |
| ---------------------- | --------- | ------------------------------------------------- |
| **Maven**              | 3.9+      | 推荐使用 Maven 管理依赖和构建（Gradle 8.5+ 也可） |
| **Docker**             | 24+       | 容器化打包，生成 OCI 镜像                         |
| **Docker Compose**     | 2.x       | 本地开发环境一键启动（MySQL + Redis + 应用）      |
| **Kubernetes（可选）** | 1.28+     | 生产环境容器编排，支持水平伸缩                    |

## 22.10 环境变量与配置管理

| 组件                    | 说明                                                         |
| ----------------------- | ------------------------------------------------------------ |
| **Spring Boot配置文件** | `application.yml` / `application-{env}.yml`                  |
| **敏感信息**            | 通过环境变量或密钥管理服务（如 HashiCorp Vault）注入，禁止明文写入配置文件 |
| **关键环境变量示例**    | `DEEPSEEK_API_KEY`、`SPRING_REDIS_HOST`、`SPRING_DATASOURCE_URL`、`DEEPSEEK_BASE_URL` |

---

## 技术选型决策依据摘要

| 决策点         | 选择                  | 理由                                                         |
| -------------- | --------------------- | ------------------------------------------------------------ |
| **JDK 21**     | Virtual Threads       | AI 调用是典型的 IO 密集型阻塞操作，虚拟线程可支撑数千并发而无需增加 OS 线程 |
| **Spring AI**  | OpenAI 兼容协议       | DeepSeek 完全兼容该协议，且未来切换其他模型只需修改 `base-url` 和 `api-key` |
| **Redis 7.2+** | 分布式缓存 + 草稿存储 | 支持 SetNX 分布式锁、TTL 自动过期、高并发读写，满足 Draft 生命周期管理 |
| **Caffeine**   | 本地缓存              | 微秒级响应，大幅减少 Redis 网络 IO，适合高频 Pattern 匹配    |
| **Jackson**    | JSON 处理             | 支持 `@JdbcTypeCode(SqlTypes.JSON)` 映射 MySQL JSON 字段，适合存储 `filter_rules`、`feature_matcher` 等半结构化数据 |
| **Mermaid.js** | 图表渲染              | 轻量级、文本化、易版本控制，与 AI 生成内容天然契合           |

---

请将以上内容作为 **第 22 章** 插入到 V4.0 需求文档中（位于“21. 开发实施路线图”之后），原有附录编号顺延。这样开发团队就能获得一份完整、可直接进行工程选型的技术基线。



# 附录A：核心术语

| 术语             | 定义                                                  |
| ---------------- | ----------------------------------------------------- |
| **Skill**        | 可执行的外部能力插件，获取实时真实数据或执行外部操作  |
| **Pattern**      | 同类任务的特征、规则、解析器绑定和Prompt模板集合      |
| **Context**      | 供AI使用的需求、代码、Skill结果、历史消息等综合上下文 |
| **Plan**         | 结构化的任务执行方案，包含步骤、依赖和交付物目标      |
| **SubTask/Step** | Plan拆解后的最小可执行单元                            |
| **DAG**          | 描述SubTask依赖关系的有向无环图                       |
| **Worker**       | 执行单个SubTask的隔离执行单元                         |
| **Artifact**     | 任务最终产生的代码、图表、文档、配置等交付物          |
| **Draft**        | 尚未被用户正式采纳的数据，保存在Redis                 |
| **Adopted**      | 用户确认并正式持久化后的任务/Artifact                 |
| **HITL**         | Human-in-the-Loop，人机交互确认环节                   |

---

# 附录B：工程目录建议

```
com.example.engine/
├── api/                              # REST Controller
│   ├── TaskController.java
│   ├── ArtifactController.java
│   ├── SkillController.java
│   └── PatternController.java
├── domain/                           # 领域模型
│   ├── Task.java
│   ├── Artifact.java
│   ├── Pattern.java
│   └── Skill.java
├── skill/                            # Skill引擎
│   ├── Skill.java                    # SPI接口
│   ├── SkillRegistry.java
│   ├── impl/
│   │   ├── GitHubSkill.java
│   │   ├── LocalFileSkill.java
│   │   └── DbSchemaSkill.java
│   └── SkillResult.java
├── pattern/                          # Pattern引擎
│   ├── PatternService.java
│   ├── PatternCacheManager.java      # 三级缓存
│   └── PatternValidator.java
├── context/                          # Context构建
│   ├── ContextBuilder.java
│   ├── TokenBudgetCalculator.java
│   └── ContextSnapshot.java
├── planning/                         # Plan生成
│   ├── PlanGenerator.java
│   ├── PlanDecomposer.java
│   └── PlanValidator.java
├── execution/                        # 执行引擎
│   ├── DAGScheduler.java
│   ├── ParallelTaskExecutor.java
│   └── Worker.java
├── artifact/                         # Artifact引擎
│   ├── ArtifactParser.java
│   ├── JsonTextCleaner.java
│   ├── ArtifactValidator.java
│   ├── SyntaxVerifier.java
│   └── ArtifactExportService.java
├── ai/                               # AI Gateway
│   ├── AiGateway.java                # 统一AI出口
│   ├── AiCallPolicy.java
│   ├── AiExecutionLogger.java
│   └── provider/
│       └── DeepSeekProvider.java
├── persistence/                      # 持久化
│   ├── cache/
│   │   └── RedisChatMemory.java
│   ├── entity/                       # JPA实体
│   ├── repository/                   # JPA Repository
│   └── migration/
├── security/                         # 安全
│   ├── PathTraversalGuard.java
│   ├── SensitiveDataFilter.java
│   └── SsrfGuard.java
├── observability/                    # 可观测性
│   ├── metrics/
│   ├── tracing/
│   └── audit/
└── config/                           # 配置
    ├── AiConfig.java
    ├── RedisConfig.java
    └── ThreadPoolConfig.java
```