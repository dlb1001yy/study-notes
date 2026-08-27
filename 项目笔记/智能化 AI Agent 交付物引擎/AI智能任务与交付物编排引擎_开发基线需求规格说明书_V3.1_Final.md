这是一份基于你上传的5份文档（特别是从V1.0到V3.1的演进，以及Spring Boot集成DeepSeek的技术细节）整理而成的**《AI智能任务与交付物编排引擎_开发基线需求规格说明书_V3.1_Final》**。

这份文档已经去除了探索性的对话，直接转化为**开发者可执行的技术规范**。

------

# AI 智能任务与交付物编排引擎

## 开发基线需求规格说明书 (SRS)

**版本号**：V3.1_Final
**状态**：开发基线
**适用对象**：Java后端、前端、测试、运维
**技术基线**：JDK 21、Spring Boot 3.x、Spring AI、Redis、Caffeine、MySQL/PostgreSQL、对象存储

------

### 0. 核心架构决策与原则

本系统定位为“AI 任务与交付物编排平台”，而非简单的对话接口。核心资产是 Pattern、Skill、Context、Plan、DAG、Artifact 及治理策略。

#### 0.1 刚性设计原则

1. **程序优先 (Deterministic First)**：凡是可以通过代码、规则、解析器、索引、哈希、缓存完成的工作，**严禁**调用 AI。

2. **模型无感知**：业务代码不得依赖具体模型厂商 SDK。所有 AI 调用必须经过 `AiGateway`，通过 Capability（能力）而非 Model Name（模型名）进行路由。

3. **存储无感知**：领域层通过 Repository 接口访问数据，不绑定具体数据库（MySQL/PG/VectorDB），支持插件化替换。

4. 双态存储 (Dual-State Storage)

   ：

   - **Draft (草稿态)**：中间态、未确认数据统一存 Redis，设置 TTL，用户拒绝即销毁，**严禁**写入 MySQL。
   - **Adopted (采纳态)**：用户确认后的正式数据才持久化至 MySQL/对象存储。

5. **最小化调用**：AI 仅负责语义理解、计划生成、复杂内容生成。文件扫描、依赖解析、JSON 校验、路径安全等必须由本地程序完成。

------

### 1. 总体架构与模块职责

系统采用分层架构，核心模块职责如下：

| 模块                     | 职责                                                  | 允许调用 AI                             |
| ------------------------ | ----------------------------------------------------- | --------------------------------------- |
| **Deterministic Engine** | 文件扫描、解析、指纹计算、规则过滤、Token 预算、校验  | 否                                      |
| **Pattern Engine**       | 项目模式匹配、规则及 Prompt 模板复用、三级缓存管理    | 仅首次学习/优化时                       |
| **Knowledge Engine**     | 知识导入、切片、混合检索(RAG)、重排、权限过滤         | 索引过程否，重排可选                    |
| **AI Gateway**           | 统一模型出口、Provider 路由、预算审计、重试、故障切换 | **是 (唯一出口)**                       |
| **MCP Gateway**          | MCP Server 注册、发现、授权、工具调用、沙箱隔离       | 调用工具可被 AI 驱动                    |
| **Planning**             | Plan JSON 生成、校验、人工确认 (HITL)                 | 是                                      |
| **Execution**            | DAG 构建、Worker 调度、工具调用、重试、隔离           | 默认否 (Worker 可通过 Gateway 获取能力) |
| **Artifact**             | 结构化输出解析、Schema/路径/语法校验、落盘            | 仅必要修复时                            |
| **Persistence**          | 多模型存储抽象 (Cache/Entity/Search/Vector/Blob)      | 否                                      |

------

### 2. 核心业务流程 (V3.1 标准)

1. **接收任务**：用户提交需求、输入源（本地/GitHub）、Skill 配置。
2. **确定性预扫描**：本地扫描文件元数据，生成 `ProjectFingerprint`。
3. **Pattern 匹配**：L1(Caffeine) -> L2(Redis) -> L3(DB)。命中则加载规则；未命中则触发 AI 元分析学习新 Pattern。
4. **Skill 上下文获取**：根据 Plan 或配置，调用 Skill (如 GitHub Reader, Local File Reader) 获取真实上下文，防止 AI 幻觉。
5. **Context 构建**：结合项目索引、Skill 结果、知识库(RAG)召回结果，执行 Token Budget 裁剪。
6. **计划生成**：调用 AI 生成结构化 Plan JSON。
7. **人工确认 (HITL)**：用户查看/修改计划。确认后冻结 Plan Version。
8. **任务拆解与编排**：程序将 Plan 解析为 DAG（有向无环图），处理依赖关系。
9. **并发执行**：Worker 根据 DAG 并发执行，通过 MCP Gateway 调用工具，通过 AI Gateway 生成内容。
10. **本地验证与 Draft**：结果经 JSON/语法/路径校验后写入 Redis Draft。
11. **采纳与落盘**：用户采纳后，事务性写入 MySQL 并落盘至文件系统/对象存储。

------

### 3. 详细功能需求

#### 3.1 确定性分析与 Pattern 引擎

- **文件扫描**：递归扫描，支持白名单/黑名单过滤。禁止 AI 判断 `.git`、`target` 等目录是否忽略，必须由本地规则执行。

- 三级缓存

  ：

  - **L1**：Caffeine 本地缓存（微秒级）。
  - **L2**：Redis 分布式缓存（毫秒级），需实现防击穿（互斥锁）和防穿透（空值占位）。
  - **L3**：数据库持久化。

- **指纹计算**：基于项目结构特征生成 SHA-256 指纹，用于缓存 Key。

#### 3.2 AI Gateway 与多模型路由

- **统一入口**：业务模块禁止直接注入 `ChatClient` 或 SDK。
- **能力路由**：业务层请求 `Capability` (如 `PLAN_ADVANCED`, `CODE_GENERATION`)，网关根据成本、延迟、健康度路由到具体 Provider/Model。
- **审计日志**：记录 `taskUuid`, `provider`, `model`, `input/output tokens`, `cost`, `duration`。

#### 3.3 知识库与 RAG

- **混合检索**：支持关键词 (BM25) + 向量 (Vector) 混合检索，并支持 Rerank 重排。
- **权限控制**：检索时必须执行 ACL 过滤，确保用户只能看到有权限的知识。
- **引用协议**：进入 AI 的知识片段必须携带来源、版本、权限信息，生成的 Artifact 需可追溯引用。

#### 3.4 MCP (Model Context Protocol) 能力平台

- **工具治理**：支持导入第三方或自建 MCP Server。
- **权限与沙箱**：Tool 分为 READ/WRITE/DELETE 等级。高风险操作需 HITL 审批。禁止模型绕过 Gateway 直接访问外部工具。
- **供应链安全**：记录 MCP Server 来源、版本、健康状态。

#### 3.5 任务编排与执行 (DAG & Worker)

- **DAG 构建**：AI 仅描述依赖意图，程序负责构建 DAG 并拓扑排序。

- Worker 隔离

  ：

  - **输入隔离**：每个 Worker 拥有 Immutable SubTaskContext。
  - **输出隔离**：只允许写入 Plan 定义的目标路径。
  - **并发**：基于 JDK 21 Virtual Threads 或受控线程池。

- **检查点 (Checkpoint)**：长任务需支持 Checkpoint，支持从断点恢复 (Resume) 和重放 (Replay)。

#### 3.6 Artifact 引擎与校验

- **统一输出协议**：AI 必须返回标准 JSON 结构（包含 `summary`, `artifacts[]`）。
- **处理链**：JSON 清洗 -> Schema 校验 -> 路径穿越检查 (PathTraversalGuard) -> 语法校验 (如 Java Compiler API) -> Redis Draft。
- **多态支持**：支持 CODE, DIAGRAM (Mermaid), DOCUMENT, CONFIG 等类型。

------

### 4. 数据模型与存储策略

#### 4.1 存储选型原则

- **任务状态/Draft**：Redis (KV, TTL)。
- **配置/关系数据**：关系型数据库 (MySQL/PG)。
- **全文/向量**：搜索引擎/向量库 (ES/Milvus/PGVector)。
- **大文件/Artifact**：对象存储 (S3/MinIO)。

#### 4.2 核心逻辑实体

1. **sys_task_pattern**：模式代码、特征匹配器、过滤规则、Prompt 模板、版本。
2. **sys_task_execution**：任务 UUID、Plan 版本、状态、输入指纹、用户确认的 Plan。
3. **sys_task_step**：Step ID、依赖关系、状态、尝试次数。
4. **sys_artifact_output**：Artifact Key、内容哈希、版本、对象存储引用 (ObjectRef)。
5. **sys_ai_provider/model**：Provider 配置、模型能力快照、路由策略。
6. **sys_kb_document/chunk**：知识文档元数据、切片内容、向量引用。
7. **sys_mcp_server/tool**：MCP 服务注册信息、工具定义、权限策略。

------

### 5. 安全与权限

1. **路径安全**：所有文件写入必须经过 `PathTraversalGuard`，禁止 `../` 和绝对路径越界。
2. **敏感信息**：API Key、密码等不得进入 Prompt 或日志。使用 Secret Manager 管理凭据。
3. **注入防护**：知识库内容和 MCP 工具返回结果视为不可信数据，禁止直接作为系统指令执行。
4. **网络隔离**：外部 URL 访问需防 SSRF，配置白名单。

------

### 6. 接口需求 (API)

| Method   | Path                         | 说明                   |
| -------- | ---------------------------- | ---------------------- |
| **POST** | `/api/tasks`                 | 创建任务               |
| **POST** | `/api/tasks/{id}/plan`       | 生成/重生成计划        |
| **PUT**  | `/api/tasks/{id}/plan`       | 修改计划               |
| **POST** | `/api/tasks/{id}/confirm`    | 确认计划 (进入执行)    |
| **GET**  | `/api/tasks/{id}/events`     | SSE 进度推送           |
| **POST** | `/api/tasks/{id}/adopt`      | 正式采纳 (Draft -> DB) |
| **GET**  | `/api/providers`             | 查询可用模型 Provider  |
| **POST** | `/api/knowledge/search`      | 知识检索               |
| **POST** | `/api/mcp/tools/{id}:invoke` | 受控调用 MCP 工具      |

------

### 7. 开发实施路线图

1. **P0 (基础)**：基础工程、状态机、Provider Registry、Storage SPI、Redis/Caffeine 集成。
2. **P1 (模型)**：多 Provider 适配、Capability Registry、路由策略、AiGateway 实现。
3. **P2 (确定性)**：扫描器、指纹、Pattern 缓存、本地解析器。
4. **P3 (知识与 MCP)**：知识库导入/检索、MCP 注册/代理/沙箱。
5. **P4 (编排)**：Plan 生成、HITL、DAG 构建、Worker 执行、Agent Loop 防失控。
6. **P5 (交付)**：Artifact 校验、Adopt 流程、Blob 存储集成。
7. **P6 (治理)**：评测中心、灰度发布、可观测性 (Trace/Lineage)、容量治理。

------

### 8. 验收标准 (关键)

- **AT-01**：已有 Pattern 时，**严禁**触发 AI 元分析。
- **AT-02**：Provider 故障时，系统能按策略自动切换备用模型。
- **AT-03**：未确认 Plan 前，**严禁**生成正式 Artifact 或写入 MySQL。
- **AT-04**：MCP 高风险工具（如 DELETE）未经审批**严禁**执行。
- **AT-05**：知识库召回结果必须包含来源和版本，且支持 ACL 过滤。
- **AT-06**：长任务崩溃后，能从最近 Checkpoint 恢复，且不重复执行已完成步骤。
- **AT-07**：敏感信息（Key/Secret）**严禁**出现在 Prompt 日志中。

### 9. 非功能需求

#### 9.1 性能

- **Pattern 高速读取**：L1 缓存目标 <1ms；L2 缓存目标 <10ms。
- **多 Artifact 生成**：通过并发执行降低总体等待时间，目标将 30s+ 的任务缩短至 5~8s（实际以模型与并发配额为准）。
- **高并发**：支持多租户并发，通过 Backpressure 和 Priority Queue 进行流量治理。

#### 9.2 可用性与可靠性

- **故障隔离**：单个 SubTask 失败不应影响无依赖的其他任务。
- **故障切换**：Provider 故障时，支持熔断并路由到备用模型。
- **灾备恢复 (DR)**：任务、Artifact、配置、知识源需按 RPO/RTO 要求进行备份与恢复演练。

#### 9.3 扩展性

- **插件化**：Skill、Pattern、Provider、Storage、MCP 均以插件/适配器方式增加，新增能力不得修改核心任务编排逻辑。
- **存储可替换**：领域对象不能依赖具体数据库 API，支持在关系型、文档型、向量、搜索、对象存储之间切换。

#### 9.4 可观测性

- **全链路追踪**：能从用户请求追溯到 Plan、Step、AI/Skill 调用、Artifact 生成的完整链路。
- **成本治理**：可观测每个任务、每个 Step 的 Token 消耗、成本和延迟。
- **指标监控**：监控 `ai_call_count`, `cache_hit_rate`, `knowledge_hit_rate`, `mcp_call_count` 等核心指标。

#### 9.5 可维护性

- **状态机**：使用结构化状态机管理任务生命周期，禁止使用散落字符串判断状态。
- **配置版本化**：Prompt、Schema、Policy 等影响 AI 行为的配置必须版本化，支持回滚和灰度。

------

### 10. 异常、重试、幂等与降级

#### 10.1 重试策略

- **AI/ Skill 临时失败**：默认最多 3 次指数退避重试。
- **JSON 解析失败**：允许一次本地清洗；再失败允许一次结构修复调用。
- **语法/编译失败**：只回传最小错误上下文给 AI 进行修复，不得上传整个项目。

#### 10.2 幂等性

- **任务执行**：`taskUuid + stepId + inputHash + version` 作为幂等键。
- **采纳操作**：`artifactKey + version` 唯一，重复采纳不产生重复记录。
- **接口幂等**：`confirm`、`adopt` 等接口必须幂等。

#### 10.3 降级策略

- **模型降级**：Provider 故障时，可降级到备用模型或能力稍弱的模型。
- **知识库降级**：知识库不可用时，若任务允许，可降级为仅使用项目本地分析。
- **MCP 降级**：非关键 Tool 失败可跳过，关键 Tool 失败则任务失败。

------

### 11. 测试与验收标准

#### 11.1 核心验收用例

- **AT-01**：已有 Pattern 时，不触发 Pattern Learn。
- **AT-02**：新增项目类型仅向模型发送目录结构和关键特征，不发送全量源码。
- **AT-03**：Provider 可配置，不修改业务代码即可切换模型。
- **AT-04**：至少支持一种 OpenAI-Compatible Provider 和一种非 OpenAI-Compatible Adapter。
- **AT-05**：同一任务可以按策略自动选择不同 Provider/Model。
- **AT-06**：Provider 故障时能按策略切换备用模型，并记录原因。
- **AT-07**：任务核心数据可不依赖 MySQL；更换 Repository 实现不影响领域层。
- **AT-08**：知识库可导入至少三类知识源，并支持关键词+向量混合检索。
- **AT-09**：知识召回结果包含来源、版本、权限信息并可在 Artifact 中追溯。
- **AT-10**：第三方 MCP 可导入、测试、授权、调用并形成审计。
- **AT-11**：可按模板自建 MCP Server 并注册到 MCP Registry。
- **AT-12**：未授权 MCP Tool 即使被模型提出也不能调用。
- **AT-13**：Plan 未确认不得执行正式 Artifact。
- **AT-14**：DAG 有依赖 Step 严格按拓扑执行；无依赖 Step 可并发。
- **AT-15**：超出 Context Token Budget 自动裁剪并记录。
- **AT-16**：Artifact 非法路径、越界路径 100% 拒绝。
- **AT-17**：正式 Artifact 内容与大对象存储可分离，contentHash 能唯一定位版本。
- **AT-18**：每个 AI/Knowledge/MCP 调用均可审计。
- **AT-19**：敏感信息不进入 Prompt、知识索引和普通日志。
- **AT-20**：同一输入指纹不会产生无意义重复调用。

#### 11.2 验收门槛

- P0 功能全部通过。
- 高风险安全用例全部通过。
- 任务状态不会出现不可解释的非法状态迁移。
- 可通过 taskUuid 完成一条完整链路的日志追踪。
- 开发、测试环境至少验证 MySQL + Redis 多实例共享场景。

------

### 12. 附录

#### 12.1 推荐工程目录

```
com.example.engine
├── api/                  # REST DTO / Controller
├── domain/               # Task / Plan / Step / Artifact / Pattern
├── skill/                # Skill SPI / Registry / implementations
├── context/              # Context Builder / Snapshot / Token Budget
├── pattern/              # Pattern Service / Cache Manager
├── knowledge/            # Ingest / Chunk / Search / Vector / Rerank / ACL
├── ai/                   # AiGateway / ProviderRegistry / ModelRouter / provider/
├── mcp/                  # McpGateway / registry / adapter / policy / health
├── planning/             # Plan Generator / Validator / Decomposer
├── execution/            # DAG Scheduler / Worker / Retry
├── artifact/             # Parser / Validator / Store / Export
├── persistence/          # cache / entity / search / vector / blob
├── security/             # Auth / Path Guard / SSRF Guard
└── observability/        # AI Log / metrics / tracing
```

#### 12.2 关键接口定义

```java
// AI 网关
public interface AiGateway {
    AiResult plan(PlanAiRequest request);
    AiResult execute(ExecuteAiRequest request);
    AiResult repair(RepairAiRequest request);
    AiResult summarize(SummarizeAiRequest request);
    AiResult learnPattern(PatternLearnRequest request);
    EmbeddingResult embed(EmbeddingRequest request);
    RerankResult rerank(RerankRequest request);
}

// 技能接口
public interface Skill {
    String getSkillCode();
    String getDescription();
    SkillResult execute(Map<String, Object> params);
}

// 知识库引擎
public interface KnowledgeEngine {
    KnowledgeSearchResult search(KnowledgeQuery query);
    void ingest(KnowledgeSource source);
}

// MCP 网关
public interface McpGateway {
    List<McpServerInfo> listAllowedServers(McpContext ctx);
    List<McpToolInfo> listAllowedTools(McpContext ctx);
    McpToolResult invoke(McpToolRequest request);
}

// 存储解析器
public interface StorageResolver {
    CacheStore cache();
    EntityStore<?> entity(String domain);
    SearchStore search(String index);
    VectorStore vector(String collection);
    BlobStore blob();
}
```

### 13. 典型场景

#### 13.1 场景：分析 Spring Boot 项目并生成架构说明

1. **扫描与指纹**：扫描项目目录，生成 `ProjectFingerprint`。
2. **模式匹配**：命中 `SPRING_BOOT_MAVEN` Pattern。
3. **本地分析**：本地解析器生成模块、依赖、Controller/Service/Repository 摘要。
4. **知识检索**：从知识库中检索企业架构规范与历史项目案例。
5. **工具调用**：必要时调用 MCP 获取仓库元信息或接口文档。
6. **上下文构建**：合并项目事实、知识引用、工具结果，并控制 Token 预算。
7. **模型路由**：AI Gateway 根据能力、成本、区域、健康状态路由到合适的模型。
8. **计划与执行**：生成 Plan，用户确认后执行 DAG。
9. **工件生成**：Worker 只生成 `architecture.md`，并执行 Markdown、引用、路径校验。
10. **存储**：Draft 保存到高效短期存储；用户采纳后，正式 Artifact 保存到对象存储 + 元数据存储。

#### 13.2 场景：模型供应商故障

1. **健康监控**：Health Monitor 将当前故障 Model 标记为 `DEGRADED`。
2. **模型路由**：Model Router 根据 `capability` + `data policy` + `budget` 选择备用模型。
3. **上下文保持**：Context 保持不变，只替换 Provider/Model。
4. **审计记录**：执行日志记录 `routeSwitch` 与 `fallbackReason`。
5. **结果追溯**：结果 hash 与版本保持可追溯。

#### 13.3 场景：导入第三方 MCP 并用于任务

1. **导入配置**：管理员导入 MCP Server 配置。
2. **安全检查**：系统拉取能力描述并执行 schema/安全检查。
3. **权限配置**：管理员设置租户/项目范围和 Tool 风险等级。
4. **健康检查**：健康检查通过后，Server 状态变为 `READY`。
5. **计划引用**：任务 Plan 显式引用该 MCP。
6. **工具调用**：Worker 调用 `McpGateway`，网关校验 ACL、参数、网络和超时。
7. **结果处理**：Tool 结果被结构化、压缩并加入 Context；全程记录审计日志。

------

### 14. 禁止事项与反模式

- **禁止** Controller 或业务 Service 直接调用具体模型 SDK。
- **禁止** 把 DeepSeek、任何单一厂商或单一协议写死为核心业务依赖。
- **禁止** 把“必须 MySQL”作为领域层前提。
- **禁止** 每次扫描完整项目后把全部内容拼进 Prompt。
- **禁止** 让 AI 决定 `.git`、`target`、`node_modules` 等确定性目录是否忽略。
- **禁止** 让模型绕过 MCP Gateway 直接访问外部工具。
- **禁止** 未授权 Tool 因模型请求而自动执行。
- **禁止** 把未审核的知识库内容直接作为可信事实。
- **禁止** 知识召回时绕过 ACL。
- **禁止** 未确认 Plan 直接生成正式 Artifact。
- **禁止** 所有大文本一律存关系数据库；应按访问模式选择 Blob/Object Store。
- **禁止** 把完整 MCP Tool 参数和敏感结果原样写入普通日志。
- **禁止** 不同 Worker 共享可变上下文。

------

### 15. 版本演进与兼容策略

| 对象          | 兼容策略                                                     |
| ------------- | ------------------------------------------------------------ |
| **Provider**  | 版本化 Adapter SPI；旧 Provider 可继续运行，新 Provider 独立接入。 |
| **Model**     | Model Catalog 独立版本；任务记录实际 Provider/Model，不依赖默认值。 |
| **Pattern**   | `patternCode` + `version`；变更后重新计算 fingerprint 命中策略。 |
| **Knowledge** | `collection` + `document version`；历史引用可回放。          |
| **MCP**       | `server/version`；Tool Schema 变更必须进入兼容性检查。       |
| **Storage**   | Repository SPI 版本化；支持迁移与双写。                      |
| **Artifact**  | `contentHash` + `version`；正式采纳不可覆盖历史。            |
| **Plan**      | `planVersion` / `userPlanVersion`；任何变更均可追溯。        |

------

### 16. 开发检查清单

- 任何新增 AI 调用点都必须经过 `AiGateway`。
- 任何 Provider 新增都不得修改领域业务代码。
- 每个 AI 调用必须有 `reasonCode`、`provider`、`model`、`contextHash`。
- 调用前必须检查缓存、Context Budget、数据权限。
- 知识召回必须携带来源、版本、ACL 信息。
- MCP 调用必须经过 Registry、Policy、Schema、Audit。
- 所有输出必须经过结构化解析和程序验证。
- 所有路径写入必须经过 `PathTraversalGuard`。
- 任务、Step、Artifact、MCP 调用、知识导入均需幂等或可重入。

------

### 17. 关键决策摘要

1. **AI**：统一 Provider SPI + AiGateway；支持多厂商、多协议、自部署模型；通过路由策略选择，不绑定单一模型。
2. **数据库**：不限定 MySQL；按数据类型使用 Cache/KV/关系/搜索/向量/对象存储，全部通过抽象层访问。
3. **知识库**：新增企业知识库/RAG，支持导入、切片、混合检索、重排、ACL、版本和引用。
4. **MCP**：新增 MCP Gateway/Registry，支持第三方导入、自建注册、工具发现、权限、审批、审计。
5. **编排**：保留 V2.0 的程序优先、Plan-HITL、DAG、Worker、Artifact 校验与可审计原则。

### 18. V3.1 二次架构优化与生产化增强

本章基于 V3.1 已形成的多模型、多存储、知识库、MCP、任务编排体系继续做生产化审视。优化目标不是继续堆叠功能，而是解决系统在大规模、多租户、长任务、模型变化、工具扩展、知识过期和异常恢复场景下的稳定性、可控性、可演进性和可验证性问题。

**V3.1 原则**：能力解耦、策略独立、状态可恢复、过程可重放、结果可验证、风险可分级、配置可版本化、依赖可替换。

#### 18.1 模型能力注册中心：从“模型选择”升级为“能力匹配”

V3.1 已支持多 Provider，但还需要将“Provider 是谁”和“模型能做什么”完全分离。系统必须维护 `Model Capability Registry`，用能力标签选择模型，而不是在业务代码中硬编码模型名称。

| 能力维度       | 示例                                  | 用途                                               |
| -------------- | ------------------------------------- | -------------------------------------------------- |
| **推理**       | reasoning/basic/advanced              | 决定复杂计划、架构分析、冲突判断是否允许进入该模型 |
| **上下文**     | context_window、max_output_tokens     | Context Budget 与任务分配                          |
| **结构化输出** | json_schema、strict_structured_output | Plan/Artifact/MCP Tool 参数生成                    |
| **工具调用**   | function_calling、parallel_tool_call  | MCP/Skill 工具编排                                 |
| **多模态**     | image/audio/video/document            | 图像、PDF、扫描件和多媒体知识                      |
| **Embedding**  | embedding dimensions、batch           | 知识库向量化                                       |
| **Rerank**     | cross_encoder/rerank                  | 知识库重排                                         |
| **长任务**     | async、background/batch               | 离线任务、批处理                                   |
| **流式**       | streaming/SSE/WebSocket               | 实时 UI 输出                                       |
| **部署形态**   | cloud/self_hosted/local               | 企业私有化与离线环境                               |

**要求**：业务层只能请求 `capability profile`，如 `PLAN_ADVANCED`、`CODE_GENERATION`、`RAG_RERANK`、`EMBEDDING`；Model Router 再根据预算、地域、合规、健康度、能力和优先级选择具体模型。

#### 18.2 AI 策略引擎：把“能调用”与“该调用”分开

新增 `AiPolicyEngine`，负责回答“当前请求是否允许调用、调用哪一级模型、是否必须人工审批、最多允许多少轮工具调用、数据允许发往哪里”。AiGateway 负责执行，不负责承载所有业务规则。

| 策略因素       | 规则示例                                  | 结果                           |
| -------------- | ----------------------------------------- | ------------------------------ |
| **任务风险**   | 读操作 < 写操作 < 删除/发布/财务/生产操作 | 决定是否需要 HITL              |
| **数据等级**   | 公开/内部/机密/严格受限                   | 限制 Provider、MCP、知识库范围 |
| **租户预算**   | 日预算、月预算、单任务预算                | 限制模型与 Token               |
| **任务复杂度** | 简单摘要/代码修改/架构重构                | 选择模型能力档位               |
| **模型健康度** | 错误率、P95、限流、配额                   | 故障切换                       |
| **结果置信度** | Schema、验证器、评测分、规则检查          | 触发复核/重试/升级模型         |
| **地域与合规** | 数据驻留要求                              | 限制跨区域 Provider            |

#### 18.3 Prompt / Schema / Policy Registry 统一配置中心

当前系统需要同时管理 Prompt、Output Schema、Model Policy、RAG Policy、MCP Policy。若分别散落在配置文件与数据库中，后期很难追踪。新增 `Config Registry`，所有影响 AI 行为的配置必须版本化。

| 对象              | 必须版本化字段                                 | 要求                           |
| ----------------- | ---------------------------------------------- | ------------------------------ |
| **Prompt**        | prompt_id/version/template/variables           | 支持草稿、发布、回滚、灰度     |
| **Output Schema** | schema_id/version/json_schema                  | Schema 变化必须可兼容验证      |
| **Model Policy**  | policy_id/version/constraints                  | 支持租户/任务级覆盖            |
| **RAG Policy**    | retrieval_policy_id/version/topK/rerank/filter | 记录每次检索策略               |
| **MCP Policy**    | tool_policy_id/version/allowlist/approval      | 记录工具授权边界               |
| **Guardrail**     | guardrail_id/version/rules                     | 输入、输出、工具参数分别可配置 |

任何 AI 结果必须记录 `promptVersion`、`schemaVersion`、`policyVersion`、`modelSnapshotVersion`，确保能够重放。

#### 18.4 语义缓存、结果缓存与计算缓存三级拆分

V3.1 已有缓存，但建议进一步区分缓存语义，避免“相同文本”被错误复用到“不同业务语义”。

| 缓存类型                | Key 核心组成                                        | 适用场景                     |
| ----------------------- | --------------------------------------------------- | ---------------------------- |
| **Deterministic Cache** | inputHash + rulesVersion                            | 扫描、解析、索引、校验       |
| **Semantic Cache**      | normalizedIntent + contextFingerprint + policyScope | 相似需求、问答、分析结果复用 |
| **Artifact Cache**      | artifactInputHash + templateVersion + modelPolicy   | 代码/文档等交付物复用        |
| **Embedding Cache**     | contentHash + embeddingModelVersion                 | 重复知识不重复向量化         |
| **Retrieval Cache**     | queryHash + indexVersion + retrievalPolicyVersion   | 短期重复查询                 |
| **MCP Catalog Cache**   | serverVersion + capabilityHash + ttl                | 工具目录复用                 |

必须支持缓存租约、版本失效、负缓存、防击穿、防雪崩和跨租户隔离。语义缓存命中前必须检查租户、权限、数据等级和 Policy Scope。

#### 18.5 任务运行时升级：Checkpoint、Resume、Replay

长任务、模型故障和工具超时是生产环境常态。仅有 status/step 无法解决“执行到一半恢复”的问题。新增 `Task Runtime Snapshot`。

| 机制                | 要求                                                         |
| ------------------- | ------------------------------------------------------------ |
| **Checkpoint**      | 每完成一个不可逆 Step、人工审批点、外部写操作后持久化状态    |
| **Resume**          | 从最近成功 Checkpoint 继续，不重复已完成的幂等步骤           |
| **Replay**          | 基于输入快照、Prompt、Schema、Policy、Model Snapshot 和 Tool Result 重放 |
| **Time Travel**     | 可查看任意 Step 当时的 Context、工具调用和结果               |
| **Compensation**    | 对有外部副作用的 Step 定义补偿操作或人工处理状态             |
| **Execution Lease** | Worker 租约超时自动转移，避免死锁                            |

#### 18.6 事件驱动与 Outbox / Inbox 机制

任务执行、Artifact 更新、知识入库、MCP 调用、审计日志均建议采用事件驱动模式，但必须避免数据库状态与消息状态不一致。

1. 所有关键状态变更先写业务事务和 Outbox Event，再异步投递。
2. 消费者使用 Inbox/幂等键，重复事件不得重复产生业务副作用。
3. 高耗时任务采用异步 Job + SSE/WebSocket 推送进度，前端不依赖长 HTTP 请求。
4. 事件保留周期可配置，并支持按 `taskUuid` / `tenantId` / `artifactKey` 查询。

#### 18.7 知识库增强：引入“知识生命周期管理”

知识库真正落地后，最大的风险不是“查不到”，而是“查到过期或错误的信息”。必须把知识时效性和来源可信度纳入检索排序。

| 能力                   | 要求                                                         |
| ---------------------- | ------------------------------------------------------------ |
| **Freshness**          | 记录 `sourceUpdatedAt`、`indexedAt`、`expiresAt`；支持定时刷新 |
| **Source Trust**       | 维护来源可信级别、人工认证状态、可信度权重                   |
| **Conflict Detection** | 同一主题出现冲突结论时，生成 `conflictSet`，不自动静默覆盖   |
| **Versioning**         | 知识文档保留版本，可回答“截至某个时间点的知识”               |
| **ACL Propagation**    | 原始资料权限必须传递到 chunk/index/retrieval 层              |
| **Citation**           | 每个 RAG 结论可回溯到 document/chunk/version/source          |
| **Delete Propagation** | 源数据删除后必须触发索引、缓存和引用清理                     |

#### 18.8 检索体系升级为“Hybrid Search + Rerank + Query Rewrite”

知识库不要只依赖向量检索。建议默认采用混合检索：关键词/全文 + 向量 + 元数据过滤 + 重排；对复杂问题可先做 Query Rewrite / Multi-Query，再统一合并结果。

| 阶段                    | 处理                                 | 是否允许 AI    |
| ----------------------- | ------------------------------------ | -------------- |
| **Query Normalize**     | 拼写、别名、停用词、过滤条件标准化   | 否             |
| **Query Rewrite**       | 生成同义查询、子问题                 | 按策略允许     |
| **Candidate Retrieval** | BM25/全文 + Vector + Metadata Filter | 否             |
| **Rerank**              | 交叉编码器/专用 Rerank 模型          | 可调用独立模型 |
| **Dedupe**              | chunk/文档/来源去重                  | 否             |
| **Citation Assembly**   | 引用、版本、权限信息整理             | 否             |
| **Answer Synthesis**    | 结合证据生成最终语义回答             | 允许           |

#### 18.9 MCP 平台增强：版本兼容、沙箱、工具风险和供应链治理

MCP 生态正在快速演进。当前 MCP 2026-07-28 规范已强调无状态核心、可缓存的 list 结果、基于头部路由以及更强的授权校验；因此产品必须做协议适配层，而不能把某个 SDK 或旧版会话模型写死。

| 能力                    | 要求                                                         |
| ----------------------- | ------------------------------------------------------------ |
| **Protocol Adapter**    | 支持稳定版协议，并保留 Legacy Adapter；协议升级不得影响业务 Tool API |
| **Transport**           | 至少支持 Streamable HTTP；本地自建 MCP 可支持 stdio；通过 Adapter 屏蔽差异 |
| **Capability Snapshot** | 保存 tools/list、resources/list、prompts/list 的版本与缓存元数据 |
| **Tool Risk Level**     | READ / WRITE / DELETE / EXECUTE / EXTERNAL_SIDE_EFFECT 分级  |
| **Tool Sandbox**        | 限制网络、文件、命令、CPU、内存、超时和并发                  |
| **Tool Allowlist**      | 任务、租户、角色、环境分别定义允许调用的 Tool                |
| **Approval**            | 高风险 Tool 调用必须 HITL；支持一次批准、会话批准、任务批准  |
| **Supply Chain**        | 记录 MCP 来源、版本、签名/校验信息、依赖、更新时间           |
| **Health Check**        | Tool 可用性、延迟、错误率、超时和变更检测                    |
| **Kill Switch**         | 管理员可立即禁用 Server 或单个 Tool                          |

第三方 MCP 导入必须经历“发现 -> 元数据读取 -> 风险扫描 -> 权限配置 -> 沙箱测试 -> 管理员发布 -> 灰度 -> 正式使用”流程。

#### 18.10 Agent Loop 防失控机制

MCP + Function Calling 以后，系统已经具备 Agent 性质，需要明确限制循环次数和工具调用边界。当前主流工具调用 API 都已把函数调用、结构化输出和外部工具执行作为一等能力，因此必须在系统侧建立统一的 `Loop Controller`。

| 限制                    | 默认要求                                 |
| ----------------------- | ---------------------------------------- |
| **Max Turns**           | 每个任务/Step 可配置最大模型轮次         |
| **Max Tool Calls**      | 每轮、每 Step、每任务分别限制            |
| **Repeated Call Guard** | 相同 Tool + 相同参数连续重复调用触发阻断 |
| **Ping-Pong Guard**     | A->B->A 循环检测                         |
| **Cost Guard**          | Token/金额超过阈值自动降级或停止         |
| **Time Guard**          | 单轮、单 Tool、整任务超时                |
| **Side Effect Guard**   | 产生外部写操作前进行策略检查             |
| **Escalation**          | 失败后可升级模型，而不是无限重试         |

#### 18.11 多模态与文档理解抽象层

知识库和 AI Provider 都不应只考虑纯文本。Provider Capability Registry 应支持 image/document/audio/video；Document Ingestion 应能够先进行版面解析、表格抽取和 OCR，再进入统一 Chunk Model。

| 对象            | 统一抽象                                   |
| --------------- | ------------------------------------------ |
| **Text**        | text + language + offsets                  |
| **Image**       | uri + mimeType + OCRText + visualEmbedding |
| **PDF**         | page + block + table + figure + text       |
| **Spreadsheet** | sheet + range + header + typedValue        |
| **Audio**       | timestamp + transcript + speaker           |
| **Video**       | timestamp + transcript + frameReference    |

#### 18.12 数据治理：租户隔离、数据分级、保留与删除

多 Provider、多知识库、多 MCP 后，数据治理必须从“安全要求”升级为系统级数据平面。

| 领域                    | 要求                                                         |
| ----------------------- | ------------------------------------------------------------ |
| **Tenant Isolation**    | 缓存、向量、索引、Artifact、MCP 凭证、审计必须带 `tenant` scope |
| **Data Classification** | PUBLIC / INTERNAL / CONFIDENTIAL / RESTRICTED                |
| **Retention**           | 任务、对话、知识、日志、Trace、缓存分别定义 TTL              |
| **Right to Delete**     | 删除原数据后触发级联删除和索引清理                           |
| **Residency**           | Provider/Storage/Knowledge/MCP 按地域约束                    |
| **Masking**             | 日志中自动脱敏 Token、Key、Cookie、PII、源代码片段           |
| **Legal Hold**          | 必要时冻结删除策略，支持审计解除                             |

#### 18.13 Secret / Credential 管理与密钥轮换

所有 Provider API Key、OAuth Client Secret、MCP Token、Git Token、数据库凭据必须从业务配置中剥离。系统只保存 `credentialRef`，不保存明文 Secret。

1. **Secret Manager** 统一托管密钥，并支持短期 Token。
2. 运行时按最小权限获取 Secret，调用完成后立即释放。
3. 支持自动轮换和轮换失败告警。
4. 审计记录只记录 `credentialRef` 与操作结果，不记录 Secret 值。

#### 18.14 自动评测中心：把“效果好不好”从人工感受变成指标

V3.1 强调成本和稳定性，V3.1 增加 `Quality Eval Center`，避免系统因为一味追求低成本而牺牲结果质量。

| 评测层         | 指标示例                                            |
| -------------- | --------------------------------------------------- |
| **Plan**       | 结构完整率、依赖正确率、Schema 通过率               |
| **RAG**        | Recall@K、MRR/NDCG、Citation Coverage、无依据结论率 |
| **Code**       | 编译通过率、单测通过率、静态扫描结果                |
| **Artifact**   | Schema、路径、格式、业务规则通过率                  |
| **Agent**      | Tool Success Rate、平均轮次、循环率、失败恢复率     |
| **Model**      | 质量、Token、延迟、成本、稳定性综合分               |
| **Regression** | 同一 Golden Set 的版本前后质量变化                  |

必须维护 `Golden Tasks` / `Golden Knowledge` / `Golden MCP Cases` 三类评测集，并在 Prompt、Model、Policy、RAG Index、MCP Version 发生变化时支持自动回归。

#### 18.15 灰度、A/B 与自动回滚

Prompt、Model、RAG、MCP 都可能升级，因此新增 `Experiment Manager`。

| 能力                | 要求                                           |
| ------------------- | ---------------------------------------------- |
| **Canary**          | 按租户、用户、任务类型或百分比灰度             |
| **A/B**             | 比较质量、成本、延迟、失败率                   |
| **Shadow**          | 新模型接收同样输入但不产生外部副作用           |
| **Auto Rollback**   | 质量/错误率/成本超阈值自动回退                 |
| **Version Pinning** | 关键任务可固定 Model/Prompt/Policy/RAG Version |
| **Change Approval** | 生产环境关键配置变更需要审批                   |

#### 18.16 可观测性升级：Trace -> Span -> Artifact Lineage

现有 `ai_execution_log` 还不够。需要形成完整 Trace Graph，把用户请求、Plan、Step、Prompt、Model、Knowledge、MCP Tool、Artifact 和最终提交连接成一条可追溯链。

```
traceId -> taskUuid -> stepId -> aiCallId -> contextSnapshotId -> knowledgeRefs[] / mcpCallRefs[] -> artifactDraftId -> validatorResult -> adoptedVersion
```

| 查询能力   | 要求                                                       |
| ---------- | ---------------------------------------------------------- |
| **Why**    | 为什么调用这个模型/工具/知识                               |
| **What**   | 当时具体发送了哪些 Context/参数                            |
| **Which**  | 使用了哪个 Provider/Model/Prompt/Policy/Knowledge/MCP 版本 |
| **Cost**   | 每层 Token、时间、金额                                     |
| **Impact** | 该调用最终影响了哪个 Artifact                              |
| **Replay** | 可基于脱敏快照复现                                         |

#### 18.17 高可用与容量治理

| 能力                  | 要求                                          |
| --------------------- | --------------------------------------------- |
| **Backpressure**      | 队列达到阈值时拒绝/延迟低优先级任务           |
| **Priority Queue**    | 生产变更 > 普通任务 > 批处理                  |
| **Concurrency Limit** | 按租户、Provider、MCP、模型、任务类型限流     |
| **Circuit Breaker**   | Provider/MCP/Storage 分别熔断                 |
| **Bulkhead**          | 不同能力池隔离，避免一个 Provider 拖垮全系统  |
| **Load Shedding**     | 超负载时优先保核心链路                        |
| **Capacity Forecast** | 根据 Token、QPS、任务时长和索引增长做容量预测 |

#### 18.18 Disaster Recovery 与数据备份

| 对象         | 要求                                           |
| ------------ | ---------------------------------------------- |
| **任务状态** | 至少保留 Checkpoint 快照                       |
| **Artifact** | 对象存储/数据库至少一主一备或可恢复备份        |
| **知识索引** | 支持从原始知识源重新构建，不把索引当唯一事实源 |
| **MCP 配置** | Server 元数据、Policy、CredentialRef 可恢复    |
| **配置中心** | Prompt/Schema/Policy/Model Routing 版本可恢复  |
| **RPO/RTO**  | 按部署级别定义并纳入压测与演练                 |

#### 18.19 测试体系补强

| 测试类型           | 必须覆盖                                                     |
| ------------------ | ------------------------------------------------------------ |
| **Contract Test**  | 每个 AI Provider / Storage / Vector / MCP Adapter            |
| **Golden Test**    | 固定输入 -> 固定预期结构/质量阈值                            |
| **Replay Test**    | 历史 Trace 脱敏重放                                          |
| **Chaos Test**     | Provider 超时、MCP 崩溃、Redis 丢失、索引不可用              |
| **Security Test**  | SSRF、Prompt Injection、Tool Injection、Path Traversal、越权 |
| **Load Test**      | 多租户并发、长任务、知识检索、工具洪峰                       |
| **Migration Test** | V3.1 -> V3.1 数据和配置迁移                                  |

#### 18.20 Prompt Injection / Tool Injection 防护

知识库、MCP 和外部文档都可能成为不可信输入。系统必须把“模型看到的内容”和“系统真正信任的指令”分开。

1. 系统指令、Policy、用户输入、知识片段、MCP Tool Result 使用不同 Trust Level。
2. 外部知识与 Tool Result 默认视为不可信数据，禁止改变 System Policy。
3. Tool 参数必须经过 Schema + Policy + Business Rule 三重校验。
4. 知识引用中的命令、URL、脚本、凭据、Prompt 指令不得直接执行。
5. 高风险工具调用必须重新做授权检查，而不能只依赖模型自己决定。

#### 18.21 可扩展插件模型：Provider / Storage / Knowledge / MCP / Validator 全部 SPI 化

V3.1 明确“扩展点优先”原则，后续新增数据库、向量库、模型、MCP Server、解析器不修改核心编排逻辑。

- `ProviderAdapter`
- `StorageAdapter`
- `VectorStoreAdapter`
- `KnowledgeSourceAdapter`
- `McpTransportAdapter`
- `ToolExecutor`
- `ArtifactValidator`
- `PromptRenderer`
- `ModelCapabilityProvider`

所有 SPI 必须提供：版本号、健康检查、能力描述、配置 Schema、Contract Test、生命周期钩子和注销机制。

#### 18.22 重新定义“系统事实源”

为了避免多存储架构演化成“每个系统都存一份真相”，V3.1 明确 Source of Truth。

| 数据类别                 | 事实源                                        |
| ------------------------ | --------------------------------------------- |
| **任务状态**             | Task State Store                              |
| **最终 Artifact**        | Artifact Store                                |
| **原始知识**             | Source Repository / Object Storage            |
| **知识索引**             | Search/Vector Index（可重建，不是唯一事实源） |
| **缓存**                 | Cache（永远不是事实源）                       |
| **MCP Server 元数据**    | MCP Registry                                  |
| **密钥**                 | Secret Manager                                |
| **Prompt/Policy/Schema** | Config Registry                               |

#### 18.23 推荐新增核心数据对象

| 对象                          | 核心字段                                                     |
| ----------------------------- | ------------------------------------------------------------ |
| **model_capability_snapshot** | provider、model、capabilities、limits、region、pricingRef、health |
| **ai_policy_version**         | policyId、version、riskLevel、dataClass、routingRules、approvalRules |
| **prompt_version**            | promptId、version、templateHash、schema                      |

### 18.23 推荐新增核心数据对象

| 对象                           | 核心字段                                                     |
| ------------------------------ | ------------------------------------------------------------ |
| **model_capability_snapshot**  | provider、model、capabilities、limits、region、pricingRef、health |
| **ai_policy_version**          | policyId、version、riskLevel、dataClass、routingRules、approvalRules |
| **prompt_version**             | promptId、version、templateHash、schemaRef、policyRef、status |
| **output_schema_version**      | schemaId、version、jsonSchema、compatibilityNotes            |
| **retrieval_policy_version**   | policyId、version、topK、rerankModel、filters、strategy      |
| **mcp_tool_policy_version**    | policyId、version、allowlist、denylist、approvalLevel        |
| **task_runtime_snapshot**      | taskUuid、stepId、checkpointId、contextSnapshotRef、stateBlob |
| **event_outbox**               | eventId、aggregateType、aggregateId、eventType、payloadRef、status |
| **knowledge_source**           | sourceId、type、uri、trustLevel、owner、acl、lastSyncedAt    |
| **knowledge_document_version** | docId、version、sourceId、contentHash、indexedAt、expiresAt  |
| **knowledge_chunk**            | chunkId、docId、version、offsets、text、embeddingRef、metadata |
| **mcp_server_registry**        | serverId、name、version、transport、capabilityHash、status、source |
| **mcp_tool_version**           | toolId、serverId、version、schemaHash、riskLevel、status     |
| **mcp_tool_call_log**          | callId、taskUuid、toolId、version、requestRef、resultRef、status、cost |
| **credential_ref**             | credentialId、type、secretRef、owner、rotationPolicy、lastRotatedAt |
| **eval_golden_set**            | setId、type、description、owner、status                      |
| **eval_case**                  | caseId、setId、inputRef、expectedRef、metrics、status        |
| **eval_run**                   | runId、setId、targetVersion、startedAt、finishedAt、summary  |
| **experiment**                 | expId、type、variants、allocation、status、startedAt、endedAt |
| **trace_span**                 | spanId、traceId、parentSpanId、name、kind、startTime、endTime、attributes、events |
| **artifact_lineage**           | artifactId、version、producedBySpanId、consumesSpanIds[]、dependsOnArtifactIds[] |

#### 18.24 推荐新增核心服务/组件

| 组件                          | 职责                                                         |
| ----------------------------- | ------------------------------------------------------------ |
| **ModelCapabilityRegistry**   | 维护模型能力快照、健康度、路由权重                           |
| **AiPolicyEngine**            | 统一执行 AI 调用、数据、工具、成本的策略                     |
| **ConfigRegistry**            | 统一管理 Prompt/Schema/Policy/RAG/MCP 配置版本               |
| **CacheService**              | 提供 Deterministic / Semantic / Artifact / Embedding / Retrieval 缓存 |
| **TaskRuntimeService**        | 负责任务 Checkpoint、Resume、Replay、Compensation            |
| **EventBus + Outbox**         | 业务事件可靠投递                                             |
| **KnowledgeLifecycleService** | 知识导入、切片、索引、刷新、过期、删除传播                   |
| **HybridSearchService**       | 统一检索入口，负责 Query Rewrite、混合检索、Rerank、去重     |
| **McpPlatform**               | MCP 注册、发现、沙箱、风险分级、审批、Kill Switch            |
| **AgentLoopController**       | 控制最大轮次、工具调用次数、循环检测、成本/时间保护          |
| **MultimodalIngestion**       | 文档/图像/音视频统一解析为统一 Chunk Model                   |
| **DataGovernanceService**     | 租户隔离、数据分级、保留、删除、脱敏、地域约束               |
| **SecretOrchestration**       | 凭据生命周期、轮换、最小权限获取                             |
| **EvalCenter**                | 评测集、评测运行、质量报告、回归检测                         |
| **ExperimentManager**         | 灰度、A/B、Shadow、自动回滚                                  |
| **ObservabilityService**      | Trace/Span、Artifact Lineage、成本归因、可重放快照           |
| **CapacityGuard**             | 限流、熔断、隔离、降级、容量预测                             |
| **DisasterRecovery**          | 备份、恢复、演练                                             |
| **ContractTestSuite**         | 各 Adapter 合约测试                                          |
| **SecurityGuard**             | Prompt/Tool Injection、SSRF、Path Traversal、越权检测        |
| **PluginHost**                | SPI 加载、隔离、生命周期管理                                 |

#### 18.25 关键交互时序（示例）

**场景：用户提交“分析 Spring Boot 项目并生成架构说明”任务**

1. **API Gateway** 接收请求，生成 `taskId`，写入 `task` 表，状态 `PENDING`。

2. **TaskScheduler** 将任务投递到 `task_queue`。

3. **Worker** 拉取任务，创建 `TaskContext`，加载 `ProjectFingerprint`。

4. **AiPolicyEngine** 检查任务风险、数据等级、租户预算，返回 `policySnapshot`。

5. **ModelCapabilityRegistry** 根据 `capability=PLAN_ADVANCED` + `policySnapshot` 选择模型 A。

6. **ConfigRegistry** 拉取 `prompt=ARCHITECTURE_ANALYSIS:v3`、`schema=ARCHITECTURE_MD:v2`。

7. **CacheService** 查询 `Semantic Cache` 未命中。

8. **AiGateway** 调用模型 A，记录 `aiCallId`、`contextHash`、`promptVersion`、`schemaVersion`。

9. 模型返回 Plan 草稿，**PlanValidator** 校验通过。

10. **Worker** 保存 `plan_draft`，状态 `WAITING_APPROVAL`。

11. 用户确认 Plan。

12. Worker

     执行 DAG：

    - Step1：`HybridSearchService` 检索企业架构规范（Query Rewrite -> BM25+Vector -> Rerank -> Dedup -> Citation）。
    - Step2：`McpPlatform` 调用 `git_tool` 获取仓库元信息（Tool Policy 检查 -> 沙箱 -> 审计）。
    - Step3：本地解析器生成模块/依赖/Controller/Service/Repository 摘要。
    - Step4：`AiGateway` 调用模型 B（`capability=CODE_SUMMARY`）生成模块说明。
    - Step5：`AiGateway` 调用模型 C（`capability=ARCHITECTURE_DOC`）生成 `architecture.md`。

13. **ArtifactValidator** 校验 Markdown、引用、路径、业务规则。

14. **Worker** 保存 `artifact_draft`，状态 `WAITING_ADOPT`。

15. 用户采纳，**Worker** 将 Artifact 写入 `artifact_store`，生成 `artifactId`、`version=1`。

16. **ObservabilityService** 生成完整 Trace：`task -> steps -> aiCalls -> knowledgeRefs -> mcpCalls -> artifact`。

17. **EventBus** 投递 `ArtifactAdopted` 事件，下游系统消费。

#### 18.26 关键交互时序（示例）

**场景：模型供应商故障切换**

1. **HealthMonitor** 检测到模型 A 错误率 > 阈值，标记 `DEGRADED`。
2. **AiGateway** 收到调用请求，**ModelCapabilityRegistry** 排除 `DEGRADED` 模型。
3. **ModelCapabilityRegistry** 根据 `capability` + `policy` + `budget` 选择模型 B。
4. **AiGateway** 调用模型 B，记录 `routeSwitch`、`fallbackReason=health`。
5. **ObservabilityService** 记录切换事件，**EvalCenter** 后续对比模型 A/B 质量差异。

#### 18.27 关键交互时序（示例）

**场景：导入第三方 MCP 并用于任务**

1. 管理员在 **McpPlatform** 导入 MCP Server 配置（URL/Transport/Headers）。
2. **McpPlatform** 拉取 `tools/list`，生成 `capabilityHash`，执行安全检查（SSRF、Schema）。
3. 管理员配置 `tool_policy`（租户/项目范围、风险等级、审批级别）。
4. **HealthMonitor** 健康检查通过，Server 状态 `READY`。
5. 用户任务 Plan 显式引用 `toolId`。
6. **Worker** 执行到该 Step，**AgentLoopController** 检查 `maxToolCalls`。
7. **McpPlatform** 校验 `tool_policy`、参数 Schema、网络白名单、超时。
8. **ToolExecutor** 调用 MCP，记录 `mcpCallId`、`requestRef`、`resultRef`、`cost`。
9. **ObservabilityService** 关联 `task -> step -> mcpCall -> artifact`。
10. 若工具调用失败，**AgentLoopController** 根据策略重试/升级模型/转人工。

#### 18.28 非功能需求补充

| 维度         | 目标                                                         |
| ------------ | ------------------------------------------------------------ |
| **可用性**   | 核心链路 99.9%，非核心 99.5%                                 |
| **延迟**     | 交互式任务 P95 < 3s（不含模型生成时间），长任务进度推送 < 1s |
| **吞吐**     | 按容量规划，支持水平扩展                                     |
| **一致性**   | 任务状态强一致，缓存/索引最终一致                            |
| **扩展性**   | 新增 Provider/Storage/Vector/MCP 不改核心代码                |
| **可观测性** | 100% 关键链路 Trace，100% AI 调用审计，100% Artifact 可追溯  |
| **安全**     | 零信任、最小权限、数据分级、密钥托管、注入防护               |
| **合规**     | 数据驻留、保留、删除、审计、可重放                           |
| **成本**     | 按租户/任务/模型/Provider 成本归因，支持预算告警             |
| **可维护性** | 配置版本化、灰度、自动回滚、Chaos 演练、迁移脚本             |

#### 18.29 部署拓扑建议

1. **控制面**：API Gateway、Auth、Config Registry、ModelCapabilityRegistry、McpPlatform、EvalCenter、ExperimentManager、Observability。
2. **数据面**：TaskScheduler、Worker Pool、AiGateway、HybridSearchService、KnowledgeLifecycleService、CacheService、EventBus。
3. **存储面**：Task Store、Artifact Store、Config Store、Knowledge Source、Vector Store、Search Index、Log/Trace、Metrics。
4. **安全面**：Secret Manager、Policy Engine、Security Guard、Audit Log。
5. **运维面**：Health Monitor、Capacity Guard、Disaster Recovery、Backup、Chaos Test。

控制面与数据面分离，数据面可多 Region 部署，控制面全局唯一或多活。

#### 18.30 迁移路径

1. **阶段 1**：引入 `ModelCapabilityRegistry` + `AiPolicyEngine`，保持现有 Provider 不变。
2. **阶段 2**：引入 `ConfigRegistry`，把 Prompt/Schema/Policy 迁入版本化管理。
3. **阶段 3**：引入 `CacheService` 三级缓存，逐步迁移现有缓存。
4. **阶段 4**：引入 `TaskRuntimeService`，支持 Checkpoint/Resume。
5. **阶段 5**：引入 `HybridSearchService` + `KnowledgeLifecycleService`，升级知识库。
6. **阶段 6**：引入 `McpPlatform`，迁移现有工具调用。
7. **阶段 7**：引入 `ObservabilityService`，完善 Trace/Lineage。
8. **阶段 8**：引入 `EvalCenter` + `ExperimentManager`，建立质量门禁。
9. **阶段 9**：引入 `DataGovernanceService` + `SecretOrchestration`，完成合规闭环。
10. **阶段 10**：引入 `CapacityGuard` + `DisasterRecovery`，完成生产化。

#### 18.31 成功指标

| 指标                 | 目标                   |
| -------------------- | ---------------------- |
| **模型切换时间**     | < 1min（配置生效）     |
| **知识库新鲜度**     | 90% 文档 < 24h 同步    |
| **RAG 无依据结论率** | < 1%                   |
| **MCP 工具成功率**   | > 99%                  |
| **Agent 循环率**     | < 0.1%                 |
| **任务恢复时间**     | < 30s（从 Checkpoint） |
| **Trace 完整率**     | 100%                   |
| **成本归因准确率**   | 100%                   |
| **配置回滚时间**     | < 1min                 |
| **安全事件**         | 0 高危                 |

#### 18.32 风险与缓解

| 风险                   | 缓解                                             |
| ---------------------- | ------------------------------------------------ |
| **模型能力描述不准确** | 定期健康检查 + 实际调用探测 + 人工校准           |
| **策略冲突**           | 策略优先级明确定义 + 变更审批 + 灰度验证         |
| **缓存不一致**         | 版本失效 + 负缓存 + 双删 + 最终一致检查          |
| **知识过期**           | 定时刷新 + 过期标记 + 冲突检测 + 人工认证        |
| **MCP 供应链攻击**     | 来源校验 + 签名 + 沙箱 + 最小权限 + 审计         |
| **Agent 失控**         | 轮次/工具/成本/时间保护 + 人工审批 + Kill Switch |
| **多租户数据泄露**     | 租户隔离 + 数据分级 + ACL 传播 + 脱敏            |
| **配置漂移**           | 版本化 + 审计 + 自动检测 + 强制同步              |
| **评测集偏差**         | 多来源 Golden Set + 人工抽检 + 线上质量监控      |
| **容量不足**           | 容量预测 + 自动扩缩容 + 限流降级                 |

#### 18.33 总结

V3.1 二次优化把系统从“能用”推向“好用、稳用、敢用”。核心变化是：

1. **能力驱动**：从“调哪个模型”变成“需要哪些能力”。
2. **策略外置**：从“代码里写规则”变成“策略引擎统一管控”。
3. **配置版本化**：从“改配置靠运维”变成“配置即代码、可灰度、可回滚”。
4. **状态可恢复**：从“任务挂了重来”变成“Checkpoint/Resume/Replay”。
5. **知识可信**：从“能搜到”变成“搜得准、搜得新、可追溯”。
6. **工具治理**：从“能调用”变成“可发现、可审批、可审计、可 Kill”。
7. **质量可测**：从“人工看结果”变成“自动评测 + 回归门禁”。
8. **全链路可观测**：从“有日志”变成“Trace + Lineage + 成本归因”。
9. **安全合规**：从“边界防护”变成“零信任 + 数据分级 + 密钥托管 + 注入防护”。
10. **生产化**：从“单机能跑”变成“多租户、高可用、可扩缩、可演练、可恢复”。

后续所有新功能必须回答以下问题：

- 是否遵循能力驱动？
- 是否受策略引擎管控？
- 是否配置版本化？
- 是否支持 Checkpoint/Resume？
- 是否知识可追溯？
- 是否工具可治理？
- 是否质量可评测？
- 是否全链路可观测？
- 是否安全合规？
- 是否生产化？

只有全部通过，才能进入主干。

### 18.34 后续演进建议

在完成 V3.1 二次架构优化后，系统已具备坚实的生产化基础。为进一步保持技术领先性和业务敏捷性，建议关注以下演进方向：

1. **自适应 Agent 框架**：
   - 当前 `AgentLoopController` 主要提供保护性限制。未来可演进为自适应框架，能够根据任务复杂度、历史成功率和实时成本，动态调整规划策略、工具选择偏好和模型调用档位，实现从“受控执行”到“智能决策”的跃迁。
2. **多模态能力深化**：
   - 当前 `MultimodalIngestion` 侧重于解析。下一步应深化多模态理解与生成能力，例如支持基于架构图生成代码骨架、通过 UI 草图生成前端代码、分析日志图表定位异常等，将多模态从“输入”扩展到“输出”和“推理”全过程。
3. **领域模型微调 (Fine-tuning) 平台化**：
   - 当通用模型在特定领域（如金融、法律、医疗）遇到瓶颈时，系统应提供平台化能力，支持利用企业私有数据对开源模型进行高效微调（如 LoRA），并将微调后的模型作为新的能力节点注册到 `ModelCapabilityRegistry` 中，形成“通用模型 + 领域专家模型”的混合调度体系。
4. **AI 原生安全运营 (AISecOps)**：
   - 将 `SecurityGuard` 的能力从实时防护扩展到主动运营。建立 AI 攻击模拟、漏洞扫描、威胁情报分析和自动化响应闭环，持续评估系统对新型 Prompt 攻击、数据投毒和供应链攻击的防御能力，实现安全能力的自我进化。
5. **成本与性能的自主优化 (FinOps & PerfOps)**：
   - 在 `CapacityGuard` 和成本归因的基础上，引入 AI 模型来预测负载、自动伸缩资源、选择性价比最高的模型组合，并在保证 SLO 的前提下自动进行性能调优，实现系统运行成本和效率的自主闭环优化。

### 18.35 架构决策记录 (ADR)

以下记录 V3.1 及二次优化中的关键架构决策，供团队查阅和追溯。

#### ADR-001：AI 调用统一出口

- **决策**：所有 AI 调用必须经过 `AiGateway`，禁止业务代码直接依赖具体模型 SDK。
- **原因**：模型供应商变化频繁，业务层与模型解耦可降低切换成本，并统一审计、限流、故障切换。
- **后果**：新增模型/Provider 只需实现 `ProviderAdapter` SPI，不改业务代码。

#### ADR-002：双态存储 (Draft / Adopted)

- **决策**：中间态数据存 Redis (Draft)，用户确认后才写入 MySQL/对象存储 (Adopted)。
- **原因**：避免大量未确认的 AI 产物污染正式数据库，降低存储成本，简化回滚。
- **后果**：Draft 有 TTL，用户拒绝即销毁；Adopted 不可覆盖，只能新增版本。

#### ADR-003：能力驱动路由

- **决策**：业务层请求 `Capability`（如 `PLAN_ADVANCED`），由 `ModelCapabilityRegistry` + `ModelRouter` 选择具体模型。
- **原因**：模型能力随版本变化，硬编码模型名会导致频繁修改业务代码。
- **后果**：模型升级/替换对业务透明。

#### ADR-004：策略引擎外置

- **决策**：新增 `AiPolicyEngine`，将"是否允许调用、调用哪级模型、是否需审批"等规则从业务代码中剥离。
- **原因**：策略频繁变化（租户预算、数据等级、风险等级），硬编码导致发布周期长。
- **后果**：策略可独立版本化、灰度、回滚。

#### ADR-005：配置版本化

- **决策**：Prompt、Schema、Policy、RAG Policy、MCP Policy 全部纳入 `ConfigRegistry`，支持版本、灰度、回滚。
- **原因**：AI 行为高度依赖配置，配置漂移是线上事故的主要来源。
- **后果**：任何 AI 结果可追溯到 `promptVersion` + `schemaVersion` + `policyVersion`。

#### ADR-006：三级缓存拆分

- **决策**：缓存分为 Deterministic Cache、Semantic Cache、Artifact Cache，各自独立 Key 策略和失效策略。
- **原因**：语义相似但业务上下文不同的请求不应复用缓存，避免错误结果。
- **后果**：缓存命中率提升的同时，准确性不受影响。

#### ADR-007：任务运行时 Checkpoint

- **决策**：长任务在每个不可逆 Step 后持久化 `TaskRuntimeSnapshot`，支持 Resume 和 Replay。
- **原因**：模型调用、工具调用耗时且可能失败，任务重启不应重复已完成步骤。
- **后果**：任务恢复时间从分钟级降至秒级。

#### ADR-008：事件驱动 + Outbox

- **决策**：关键状态变更采用 Outbox 模式，先写业务事务再异步投递事件。
- **原因**：保证数据库状态与事件状态最终一致，避免分布式事务。
- **后果**：下游系统通过消费事件解耦，支持重试和幂等。

#### ADR-009：知识生命周期管理

- **决策**：知识文档记录 `sourceUpdatedAt`、`indexedAt`、`expiresAt`，支持定时刷新和过期标记。
- **原因**：过期知识比无知识更危险，系统必须感知知识时效性。
- **后果**：检索结果可按新鲜度排序，过期知识自动降权或标记。

#### ADR-010：MCP 工具风险分级

- **决策**：MCP Tool 分为 READ / WRITE / DELETE / EXECUTE / EXTERNAL_SIDE_EFFECT 五级，高风险操作需 HITL 审批。
- **原因**：模型可能产生幻觉并请求危险操作，必须有程序化拦截。
- **后果**：未授权 Tool 即使被模型请求也无法执行。

#### ADR-011：Agent Loop 防失控

- **决策**：`AgentLoopController` 限制最大轮次、工具调用次数、重复调用检测、成本/时间保护。
- **原因**：Agent 模式下模型可能陷入无限循环或产生大量无效调用。
- **后果**：系统成本可控，不会出现"模型自循环"事故。

#### ADR-012：零信任安全模型

- **决策**：知识库内容、MCP Tool Result 默认视为不可信数据，禁止改变 System Policy。
- **原因**：Prompt Injection / Tool Injection 是 AI 系统的核心安全威胁。
- **后果**：外部数据只能作为"参考"，不能覆盖系统指令。

------

### 18.36 详细接口契约

#### 18.36.1 REST API 详细定义

**创建任务**

```
POST /api/v1/tasks
Content-Type: application/json
Authorization: Bearer {token}

{
  "tenantId": "string",
  "taskType": "ARCHITECTURE_ANALYSIS | CODE_GENERATION | DOCUMENT_GENERATION | CUSTOM",
  "input": {
    "source": {
      "type": "LOCAL | GITHUB | GITLAB | URL",
      "uri": "string",
      "branch": "string",
      "commitId": "string"
    },
    "instruction": "string",
    "skillConfig": {
      "skills": ["string"],
      "params": {}
    },
    "constraints": {
      "maxTokens": 0,
      "preferredCapability": "string",
      "dataClassification": "PUBLIC | INTERNAL | CONFIDENTIAL | RESTRICTED",
      "allowedProviders": ["string"],
      "deniedProviders": ["string"]
    }
  },
  "idempotencyKey": "string"
}

Response 201:
{
  "taskId": "string",
  "status": "PENDING",
  "createdAt": "2026-08-20T14:00:00Z",
  "estimatedDuration": "PT30S"
}
```

**生成/重生成计划**

```
POST /api/v1/tasks/{taskId}/plan
Authorization: Bearer {token}

{
  "forceRegenerate": false,
  "preferredCapability": "PLAN_ADVANCED | PLAN_BASIC"
}

Response 200:
{
  "taskId": "string",
  "planVersion": 1,
  "status": "DRAFT",
  "plan": {
    "summary": "string",
    "steps": [
      {
        "stepId": "string",
        "name": "string",
        "description": "string",
        "dependsOn": ["string"],
        "capability": "string",
        "tools": ["string"],
        "estimatedTokens": 0,
        "estimatedCost": 0.00
      }
    ],
    "totalEstimatedTokens": 0,
    "totalEstimatedCost": 0.00,
    "riskLevel": "LOW | MEDIUM | HIGH",
    "requiresApproval": true
  }
}
```

**确认计划**

```
POST /api/v1/tasks/{taskId}/confirm
Authorization: Bearer {token}

{
  "planVersion": 1,
  "approvedSteps": ["step-001", "step-002"],
  "modifications": {
    "step-002": {
      "toolOverrides": {
        "original": "git_reader",
        "replacement": "github_reader"
      }
    }
  }
}

Response 200:
{
  "taskId": "string",
  "planVersion": 1,
  "status": "CONFIRMED",
  "frozenAt": "2026-08-20T14:01:00Z"
}
```

**采纳 Artifact**

```
POST /api/v1/tasks/{taskId}/adopt
Authorization: Bearer {token}

{
  "artifactKeys": ["architecture.md", "module-summary.json"],
  "targetPath": "/output/project-docs/",
  "versionNote": "Initial architecture documentation"
}

Response 200:
{
  "taskId": "string",
  "adoptedArtifacts": [
    {
      "artifactKey": "architecture.md",
      "artifactId": "art-001",
      "version": 1,
      "contentHash": "sha256:abc123...",
      "storageRef": "s3://bucket/path/architecture.md",
      "adoptedAt": "2026-08-20T14:05:00Z"
    }
  ]
}
```

**SSE 进度推送**

```
GET /api/v1/tasks/{taskId}/events
Accept: text/event-stream

event: task.status.changed
data: {"taskId":"t-001","status":"RUNNING","stepId":"step-001"}

event: step.progress
data: {"stepId":"step-001","progress":50,"message":"Analyzing dependencies..."}

event: ai.call.started
data: {"callId":"ai-001","provider":"openai","model":"gpt-4","capability":"CODE_GENERATION"}

event: ai.call.completed
data: {"callId":"ai-001","inputTokens":1200,"outputTokens":800,"cost":0.036,"duration":2300}

event: artifact.draft.ready
data: {"artifactKey":"architecture.md","size":4096,"validatorPassed":true}

event: task.completed
data: {"taskId":"t-001","status":"COMPLETED","totalCost":0.12,"totalDuration":45000}

event: error
data: {"code":"MODEL_RATE_LIMITED","message":"Provider rate limit exceeded","retryable":true}
```

#### 18.36.2 错误码体系

| 错误码                          | HTTP Status | 说明                           |
| ------------------------------- | ----------- | ------------------------------ |
| `TASK_NOT_FOUND`                | 404         | 任务不存在                     |
| `TASK_ALREADY_CONFIRMED`        | 409         | 任务已确认，不可重复确认       |
| `TASK_NOT_CONFIRMED`            | 409         | 任务未确认，不可执行           |
| `PLAN_VERSION_MISMATCH`         | 409         | Plan 版本不匹配                |
| `ARTIFACT_NOT_FOUND`            | 404         | Artifact 不存在                |
| `ARTIFACT_ALREADY_ADOPTED`      | 409         | Artifact 已采纳                |
| `PROVIDER_UNAVAILABLE`          | 503         | 模型供应商不可用               |
| `PROVIDER_RATE_LIMITED`         | 429         | 模型供应商限流                 |
| `CAPABILITY_NOT_SUPPORTED`      | 400         | 请求的能力无可用模型           |
| `POLICY_VIOLATION`              | 403         | 策略拒绝（预算/数据等级/风险） |
| `BUDGET_EXCEEDED`               | 403         | 租户预算已耗尽                 |
| `DATA_CLASSIFICATION_VIOLATION` | 403         | 数据等级不允许发往该 Provider  |
| `MCP_TOOL_UNAUTHORIZED`         | 403         | MCP 工具未授权                 |
| `MCP_TOOL_REQUIRES_APPROVAL`    | 403         | MCP 工具需人工审批             |
| `MCP_SERVER_UNAVAILABLE`        | 503         | MCP Server 不可用              |
| `KNOWLEDGE_INDEX_UNAVAILABLE`   | 503         | 知识索引不可用                 |
| `PATH_TRAVERSAL_DETECTED`       | 400         | 路径穿越检测                   |
| `SCHEMA_VALIDATION_FAILED`      | 400         | Schema 校验失败                |
| `INJECTION_DETECTED`            | 400         | Prompt/Tool Injection 检测     |
| `AGENT_LOOP_LIMIT_EXCEEDED`     | 400         | Agent 循环限制超出             |
| `IDEMPOTENCY_CONFLICT`          | 409         | 幂等键冲突                     |
| `INTERNAL_ERROR`                | 500         | 内部错误                       |

#### 18.36.3 事件契约 (Event Schema)

**TaskStatusChangedEvent**

```json
{
  "eventId": "evt-001",
  "eventType": "TASK_STATUS_CHANGED",
  "timestamp": "2026-08-20T14:00:00Z",
  "tenantId": "tenant-001",
  "payload": {
    "taskId": "t-001",
    "previousStatus": "PENDING",
    "currentStatus": "RUNNING",
    "triggeredBy": "SYSTEM | USER",
    "stepId": "step-001"
  }
}
```

**ArtifactAdoptedEvent**

```json
{
  "eventId": "evt-002",
  "eventType": "ARTIFACT_ADOPTED",
  "timestamp": "2026-08-20T14:05:00Z",
  "tenantId": "tenant-001",
  "payload": {
    "taskId": "t-001",
    "artifactId": "art-001",
    "artifactKey": "architecture.md",
    "version": 1,
    "contentHash": "sha256:abc123...",
    "storageRef": "s3://bucket/path/architecture.md",
    "producedByStepId": "step-003",
    "modelSnapshot": {
      "provider": "openai",
      "model": "gpt-4",
      "capability": "ARCHITECTURE_DOC"
    },
    "promptVersion": "ARCHITECTURE_ANALYSIS:v3",
    "schemaVersion": "ARCHITECTURE_MD:v2"
  }
}
```

**AiCallCompletedEvent**

```json
{
  "eventId": "evt-003",
  "eventType": "AI_CALL_COMPLETED",
  "timestamp": "2026-08-20T14:02:00Z",
  "tenantId": "tenant-001",
  "payload": {
    "callId": "ai-001",
    "taskId": "t-001",
    "stepId": "step-001",
    "provider": "openai",
    "model": "gpt-4",
    "capability": "PLAN_ADVANCED",
    "inputTokens": 1200,
    "outputTokens": 800,
    "cost": 0.036,
    "duration": 2300,
    "promptVersion": "PLAN_GENERATION:v5",
    "schemaVersion": "PLAN_JSON:v2",
    "policyVersion": "DEFAULT:v1",
    "contextHash": "sha256:def456...",
    "routeSwitch": false,
    "fallbackReason": null,
    "cacheHit": false,
    "knowledgeRefs": ["kb-doc-001", "kb-doc-002"],
    "mcpCallRefs": []
  }
}
```

**McpToolInvokedEvent**

```json
{
  "eventId": "evt-004",
  "eventType": "MCP_TOOL_INVOKED",
  "timestamp": "2026-08-20T14:03:00Z",
  "tenantId": "tenant-001",
  "payload": {
    "callId": "mcp-001",
    "taskId": "t-001",
    "stepId": "step-002",
    "serverId": "github-mcp",
    "serverVersion": "1.2.0",
    "toolId": "get_repo_info",
    "toolVersion": "1.0.0",
    "riskLevel": "READ",
    "status": "SUCCESS",
    "duration": 450,
    "requestRef": "s3://audit/mcp-001-req.json",
    "resultRef": "s3://audit/mcp-001-res.json",
    "approvedBy": "SYSTEM | user-001",
    "approvalId": "appr-001"
  }
}
```

**KnowledgeIngestedEvent**

```json
{
  "eventId": "evt-005",
  "eventType": "KNOWLEDGE_INGESTED",
  "timestamp": "2026-08-20T14:00:00Z",
  "tenantId": "tenant-001",
  "payload": {
    "sourceId": "src-001",
    "documentId": "doc-001",
    "version": 1,
    "sourceType": "URL | FILE | REPOSITORY",
    "contentHash": "sha256:ghi789...",
    "chunkCount": 15,
    "embeddingModel": "text-embedding-3-small",
    "embeddingModelVersion": "v1",
    "indexedAt": "2026-08-20T14:00:30Z",
    "expiresAt": "2026-09-20T14:00:00Z",
    "trustLevel": "VERIFIED",
    "acl": {
      "readGroups": ["engineering", "architecture"],
      "dataClassification": "INTERNAL"
    }
  }
}
```

### 19. 状态机定义

#### 19.1 任务状态机

```
┌─────────┐    submit     ┌─────────┐   schedule    ┌──────────┐
│  IDLE   │ ────────────> │ PENDING │ ────────────> │ SCHEDULED│
└─────────┘               └─────────┘               └────┬─────┘
                                                         │ plan
                                                         ▼
┌──────────┐  adopt/     ┌───────────┐  confirm   ┌──────────────┐
│COMPLETED │ <────────── │WAIT_ADOPT │ <───────── │WAIT_APPROVAL │
└──────────┘             └───────────┘            └──────────────┘
      ▲                                                │
      │            execute                             │
┌──────────┐  reject    ┌──────────┐  fail    ┌──────────────┐
│ FAILED   │ <───────── │ RUNNING  │ <─────── │  EXECUTING   │
└──────────┘            └──────────┘          └──────────────┘
      │                       │
      │ retry                 │ cancel
      ▼                       ▼
┌──────────┐            ┌──────────┐
│ RETRYING │            │ CANCELLED│
└──────────┘            └──────────┘
```

| 状态              | 触发条件                        | 允许操作                      | 超时           |
| ----------------- | ------------------------------- | ----------------------------- | -------------- |
| **IDLE**          | 初始创建                        | submit                        | -              |
| **PENDING**       | 已提交，等待调度                | schedule / cancel             | 5min           |
| **SCHEDULED**     | 已分配 Worker                   | plan                          | 1min           |
| **WAIT_APPROVAL** | Plan 已生成，等待用户确认       | confirm / reject / regenerate | 无（用户驱动） |
| **EXECUTING**     | Plan 已确认，DAG 开始执行       | 自动推进                      | 按任务配置     |
| **RUNNING**       | 至少一个 Step 正在执行          | 自动推进 / cancel             | 按任务配置     |
| **WAIT_ADOPT**    | 所有 Step 完成，Artifact 待采纳 | adopt / reject                | 无（用户驱动） |
| **COMPLETED**     | 用户已采纳                      | -                             | -              |
| **FAILED**        | 不可恢复错误                    | retry / cancel                | -              |
| **RETRYING**      | 用户触发重试                    | schedule                      | 5min           |
| **CANCELLED**     | 用户或系统取消                  | -                             | -              |

**非法迁移**：任何未在上表中列出的状态迁移均视为非法，系统必须记录告警并拒绝。

#### 19.2 Step 状态机

```
┌─────────┐  dispatch  ┌──────────┐  complete  ┌───────────┐
│ PLANNED │ ─────────> │ RUNNING  │ ─────────> │ COMPLETED │
└─────────┘            └──────────┘            └───────────┘
                            │  │
                     fail   │  │  retry
                            ▼  ▼
                     ┌────────┐  ┌─────────┐
                     │ FAILED │  │ RETRYING│
                     └────────┘  └─────────┘
                            │
                     skip   │
                            ▼
                     ┌────────┐
                     │ SKIPPED│
                     └────────┘
```

| 状态          | 触发条件                      | 允许操作                   |
| ------------- | ----------------------------- | -------------------------- |
| **PLANNED**   | DAG 构建完成                  | dispatch（依赖全部完成后） |
| **RUNNING**   | Worker 开始执行               | complete / fail / skip     |
| **COMPLETED** | 执行成功，产出 Artifact Draft | -                          |
| **FAILED**    | 执行失败且重试次数耗尽        | retry（人工）/ skip        |
| **RETRYING**  | 重试中                        | complete / fail            |
| **SKIPPED**   | 人工跳过或降级跳过            | -                          |

#### 19.3 Artifact 状态机

```
┌──────────┐  validate  ┌──────────┐  adopt   ┌─────────┐
│GENERATING│ ─────────> │  DRAFT   │ ───────> │ ADOPTED │
└──────────┘            └──────────┘          └─────────┘
                             │
                      reject │
                             ▼
                        ┌─────────┐
                        │REJECTED │
                        └─────────┘
```

------

### 20. 并发与线程模型

#### 20.1 线程池分层

| 线程池                    | 类型                    | 用途                             | 配置                  |
| ------------------------- | ----------------------- | -------------------------------- | --------------------- |
| **VirtualThreadExecutor** | Virtual Thread (JDK 21) | AI 调用、MCP 调用、HTTP 外部调用 | 无上限（由 JVM 管理） |
| **TaskSchedulerPool**     | Fixed Thread Pool       | 任务调度、DAG 分发               | CPU 核数 × 2          |
| **DeterministicPool**     | Fixed Thread Pool       | 文件扫描、解析、指纹计算、校验   | CPU 核数              |
| **KnowledgeIngestPool**   | Fixed Thread Pool       | 知识导入、切片、向量化           | CPU 核数 × 2          |
| **EventPublishPool**      | Fixed Thread Pool       | Outbox 事件投递                  | 4 ~ 8                 |

#### 20.2 并发控制原则

1. **同一任务串行**：同一 `taskId` 的状态变更必须串行化（通过数据库乐观锁或 Redis 分布式锁）。
2. **跨任务并发**：不同 `taskId` 可完全并发。
3. **DAG 内并发**：无依赖关系的 Step 可并发执行，有依赖关系的严格按拓扑序。
4. **Worker 隔离**：每个 Worker 拥有独立的 `SubTaskContext`（Immutable），禁止跨 Worker 共享可变状态。
5. **背压**：当队列深度超过阈值时，新任务进入等待队列或直接拒绝（返回 429）。

#### 20.3 锁策略

| 场景                  | 锁类型           | 粒度                    | 超时 |
| --------------------- | ---------------- | ----------------------- | ---- |
| 任务状态变更          | 分布式锁 (Redis) | `task:{taskId}`         | 30s  |
| Plan 确认             | 乐观锁 (version) | `task_plan` 表          | -    |
| Artifact 采纳         | 乐观锁 (version) | `artifact` 表           | -    |
| 缓存防击穿            | 互斥锁 (Redis)   | `cache:{key}`           | 10s  |
| Provider 健康状态更新 | 分布式锁 (Redis) | `provider:{providerId}` | 5s   |

------

### 21. Token 预算与上下文裁剪算法

#### 21.1 预算分配模型

```
TotalBudget = ModelContextWindow × SafetyFactor(0.85)

ReservedForOutput = TotalBudget × 0.30  // 预留给模型输出
AvailableForInput = TotalBudget - ReservedForOutput

InputBudget 分配：
├── SystemPrompt:        固定 (约 500~2000 tokens)
├── TaskInstruction:     按需 (用户输入)
├── PatternRules:        固定 (来自 Pattern 模板)
├── KnowledgeChunks:     动态 (RAG 召回，按相关性排序截取)
├── ProjectContext:      动态 (本地分析摘要)
├── McpToolResults:      动态 (工具调用结果)
├── ConversationHistory: 动态 (多轮对话历史，按时间倒序截取)
└── OutputSchema:        固定 (JSON Schema 描述)
```

#### 21.2 裁剪优先级（从低到高，优先裁剪低优先级）

| 优先级   | 内容                | 裁剪策略                 |
| -------- | ------------------- | ------------------------ |
| 1 (最低) | ConversationHistory | 从最旧的消息开始截断     |
| 2        | McpToolResults      | 压缩/摘要，保留关键输出  |
| 3        | KnowledgeChunks     | 按相关性分数从低到高截断 |
| 4        | ProjectContext      | 按模块重要性截断         |
| 5        | TaskInstruction     | 不裁剪                   |
| 6        | SystemPrompt        | 不裁剪                   |
| 7 (最高) | OutputSchema        | 不裁剪                   |

#### 21.3 Token 计算

- 优先使用模型提供的 Tokenizer（如 `tiktoken`）。
- 无 Tokenizer 时，使用近似公式：`tokens ≈ chars / 3.5`（中英文混合场景）。
- 每次裁剪后必须重新计算总 Token 数，确保不超出 `AvailableForInput`。

------

### 22. 路径安全校验实现规范

#### 22.1 PathTraversalGuard 规则

```java
public class PathTraversalGuard {

    private static final Set<String> BLOCKED_SEGMENTS = Set.of(
        "..", ".", ":", "\\", "\0"
    );

    private static final Pattern ABSOLUTE_PATH_PATTERN =
        Pattern.compile("^(?:[A-Za-z]:)?[/\\\$$");

    public static void validate(String relativePath, String baseDir) {
        // 1. 禁止空路径
        if (relativePath == null || relativePath.isBlank()) {
            throw new PathTraversalException("Path must not be empty");
        }

        // 2. 禁止绝对路径
        if (ABSOLUTE_PATH_PATTERN.matcher(relativePath).find()) {
            throw new PathTraversalException("Absolute path not allowed: " + relativePath);
        }

        // 3. 禁止路径遍历片段
        for (String segment : relativePath.split("[/\\\$$")) {
            if (BLOCKED_SEGMENTS.contains(segment)) {
                throw new PathTraversalException("Blocked segment: " + segment);
            }
        }

        // 4. 规范化后必须在 baseDir 内
        Path resolved = Path.of(baseDir).resolve(relativePath).normalize();
        if (!resolved.startsWith(Path.of(baseDir).normalize())) {
            throw new PathTraversalException("Path escapes base directory");
        }
    }
}
```

#### 22.2 强制校验点

| 场景                  | 校验时机            |
| --------------------- | ------------------- |
| AI 返回 Artifact 路径 | JSON 解析后立即校验 |
| MCP Tool 返回文件路径 | 结果接收后立即校验  |
| 用户输入目标路径      | API 入口处校验      |
| 知识库导入文件路径    | 导入前校验          |

------

### 23. MCP 沙箱隔离规范

#### 23.1 沙箱维度

| 维度         | 限制手段               | 默认值                 |
| ------------ | ---------------------- | ---------------------- |
| **网络**     | 出站白名单（域名/IP）  | 仅允许 MCP Server 地址 |
| **文件系统** | 只读挂载指定目录       | 无                     |
| **命令执行** | 禁止 `exec` / `spawn`  | 禁止                   |
| **CPU**      | 单调用超时             | 30s                    |
| **内存**     | 结果大小限制           | 10MB                   |
| **并发**     | 单 Tool 最大并发调用数 | 5                      |
| **调用频率** | 单 Tool QPS 限制       | 10/s                   |

#### 23.2 沙箱模式

| 模式             | 适用场景                | 隔离级别           |
| ---------------- | ----------------------- | ------------------ |
| **Process**      | 自建 MCP Server (stdio) | 独立进程，资源限制 |
| **Container**    | 第三方 MCP Server       | Docker/Pod 隔离    |
| **Network-only** | 远程 MCP Server (HTTP)  | 网络白名单 + 超时  |

------

### 24. 审计日志结构规范

#### 24.1 统一审计事件结构

```json
{
  "auditId": "audit-uuid",
  "timestamp": "2026-08-20T14:00:00.000Z",
  "tenantId": "tenant-001",
  "userId": "user-001",
  "action": "AI_CALL | MCP_INVOKE | PLAN_CONFIRM | ARTIFACT_ADOPT | CONFIG_CHANGE | LOGIN",
  "resource": {
    "type": "TASK | ARTIFACT | MCP_TOOL | PROVIDER | CONFIG | KNOWLEDGE",
    "id": "resource-id",
    "version": "1"
  },
  "result": "SUCCESS | FAILURE | DENIED",
  "detail": {
    "provider": "openai",
    "model": "gpt-4",
    "inputTokens": 1200,
    "outputTokens": 800,
    "cost": 0.036,
    "duration": 2300,
    "promptVersion": "PLAN_GENERATION:v5",
    "schemaVersion": "PLAN_JSON:v2",
    "policyVersion": "DEFAULT:v1"
  },
  "context": {
    "taskId": "t-001",
    "stepId": "step-001",
    "traceId": "trace-001",
    "spanId": "span-001",
    "clientIp": "10.0.0.1",
    "userAgent": "web-client/1.0"
  },
  "sensitiveFieldsMasked": true
}
```

#### 24.2 必须审计的操作

| 操作类别          | 具体操作                                                     |
| ----------------- | ------------------------------------------------------------ |
| **AI 调用**       | 每次模型调用（含 input/output token、cost、model、provider） |
| **MCP 调用**      | 每次工具调用（含 tool、参数 hash、结果 hash、风险等级）      |
| **Plan 操作**     | 生成、修改、确认、拒绝                                       |
| **Artifact 操作** | 生成、校验、采纳、拒绝                                       |
| **配置变更**      | Prompt/Schema/Policy/Model Routing 的创建、修改、发布、回滚  |
| **知识操作**      | 导入、删除、刷新                                             |
| **MCP 管理**      | Server 注册、发布、禁用、Tool 授权变更                       |
| **安全事件**      | 注入检测、路径穿越、越权访问、策略拒绝                       |
| **认证授权**      | 登录、Token 刷新、权限变更                                   |

#### 24.3 日志保留策略

| 日志类型     | 保留周期       | 存储位置                 |
| ------------ | -------------- | ------------------------ |
| 审计日志     | 1 年（可配置） | 独立审计存储（不可篡改） |
| AI 调用日志  | 90 天          | 日志系统                 |
| MCP 调用日志 | 90 天          | 日志系统                 |
| Trace/Span   | 30 天          | 链路追踪系统             |
| 操作日志     | 180 天         | 日志系统                 |

------

### 25. 健康检查与熔断器配置

#### 25.1 健康检查策略

| 目标            | 检查方式                 | 间隔 | 超时 | 不健康阈值    |
| --------------- | ------------------------ | ---- | ---- | ------------- |
| **AI Provider** | 轻量级探测请求（非计费） | 30s  | 5s   | 连续 3 次失败 |
| **MCP Server**  | `tools/list` 调用        | 60s  | 10s  | 连续 3 次失败 |
| **Redis**       | PING                     | 10s  | 2s   | 连续 3 次失败 |
| **数据库**      | `SELECT 1`               | 10s  | 2s   | 连续 3 次失败 |
| **向量库**      | collection stats         | 30s  | 5s   | 连续 3 次失败 |
| **对象存储**    | HEAD bucket              | 30s  | 5s   | 连续 3 次失败 |

#### 25.2 熔断器配置

| 参数             | AI Provider                  | MCP Server | 存储      |
| ---------------- | ---------------------------- | ---------- | --------- |
| **失败率阈值**   | 50%                          | 50%        | 50%       |
| **慢调用阈值**   | 30s                          | 10s        | 5s        |
| **慢调用率阈值** | 80%                          | 80%        | 80%       |
| **窗口大小**     | 10 次调用                    | 10 次调用  | 10 次调用 |
| **熔断持续时间** | 60s                          | 30s        | 30s       |
| **半开探测数**   | 3                            | 3          | 3         |
| **状态转换**     | CLOSED→OPEN→HALF_OPEN→CLOSED | 同左       | 同左      |

#### 25.3 降级矩阵

| 组件故障                 | 降级策略                                 |
| ------------------------ | ---------------------------------------- |
| **主 Provider 不可用**   | 切换到备用 Provider（同能力档位）        |
| **所有 Provider 不可用** | 任务进入 WAITING，定时重试               |
| **MCP Server 不可用**    | 非关键 Tool 跳过；关键 Tool 任务失败     |
| **Redis 不可用**         | 降级到 DB 直查（性能下降，功能不受影响） |
| **向量库不可用**         | 降级为纯关键词检索                       |
| **对象存储不可用**       | Artifact Draft 暂存本地，恢复后异步上传  |
| **知识库不可用**         | 任务继续执行（不使用 RAG），记录告警     |

------

### 26. 幂等实现细节

#### 26.1 幂等键设计

| 操作            | 幂等键                                          | 存储        | TTL  |
| --------------- | ----------------------------------------------- | ----------- | ---- |
| 创建任务        | `idempotencyKey` (客户端生成)                   | Redis       | 24h  |
| 确认 Plan       | `taskId + planVersion`                          | DB 乐观锁   | -    |
| 采纳 Artifact   | `taskId + artifactKey + version`                | DB 唯一约束 | -    |
| AI 调用         | `taskUuid + stepId + inputHash + promptVersion` | Redis       | 7d   |
| MCP 调用 (READ) | `toolId + paramHash`                            | Redis       | 1h   |
| 事件消费        | `eventId`                                       | DB Inbox 表 | 30d  |

#### 26.2 幂等处理流程

```
1. 收到请求 → 提取幂等键
2. 查询幂等存储：
   ├── 命中且处理中 → 返回 409 CONFLICT (或等待)
   ├── 命中且已完成 → 返回上次结果 (200)
   └── 未命中 → 写入幂等记录 (状态=PROCESSING) → 执行业务 → 更新为 COMPLETED
3. 超时未完成的幂等记录自动清理
```

------

### 27. 缓存 Key 设计规范

#### 27.1 Key 命名规则

```
{namespace}:{domain}:{scope}:{identifier}:{version}
```

| 字段           | 说明     | 示例                                                         |
| -------------- | -------- | ------------------------------------------------------------ |
| **namespace**  | 系统标识 | `aiengine`                                                   |
| **domain**     | 业务域   | `pattern`, `semantic`, `artifact`, `embedding`, `retrieval`, `mcp` |
| **scope**      | 作用域   | `tenant:{tenantId}`, `project:{projectId}`                   |
| **identifier** | 唯一标识 | hash 值或业务 ID                                             |
| **version**    | 版本号   | `v1`, `v2`                                                   |

#### 27.2 各缓存 Key 示例

| 缓存类型        | Key 示例                                                     | TTL   |
| --------------- | ------------------------------------------------------------ | ----- |
| **Pattern L1**  | `aiengine:pattern:local:{fingerprintHash}:v3`                | 5min  |
| **Pattern L2**  | `aiengine:pattern:redis:tenant:t001:{fingerprintHash}:v3`    | 30min |
| **Semantic**    | `aiengine:semantic:tenant:t001:{intentHash}:{contextFingerprint}:v1` | 15min |
| **Artifact**    | `aiengine:artifact:tenant:t001:{inputHash}:{templateVersion}:v2` | 1h    |
| **Embedding**   | `aiengine:embedding:{contentHash}:{modelVersion}`            | 永久  |
| **Retrieval**   | `aiengine:retrieval:tenant:t001:{queryHash}:{indexVersion}:v1` | 5min  |
| **MCP Catalog** | `aiengine:mcp:catalog:{serverId}:{capabilityHash}`           | 10min |

#### 27.3 缓存失效策略

| 触发条件            | 失效范围                                   |
| ------------------- | ------------------------------------------ |
| Pattern 版本更新    | 清除该 Pattern 所有缓存                    |
| Prompt 版本发布     | 清除关联 Semantic Cache                    |
| 知识文档更新        | 清除关联 Retrieval Cache + Embedding Cache |
| MCP Server 版本更新 | 清除该 Server 的 Catalog Cache             |
| 租户配置变更        | 清除该租户所有 Semantic Cache              |

------

### 28. 配置热更新机制

#### 28.1 支持热更新的配置

| 配置类型               | 热更新方式              | 生效延迟 | 是否需要重启 |
| ---------------------- | ----------------------- | -------- | ------------ |
| **Model Routing 权重** | 事件通知                | < 5s     | 否           |
| **Provider 健康状态**  | 健康检查自动更新        | 实时     | 否           |
| **AiPolicy 规则**      | ConfigRegistry 发布事件 | < 5s     | 否           |
| **MCP Tool Policy**    | ConfigRegistry 发布事件 | < 5s     | 否           |
| **熔断器阈值**         | 配置中心推送            | < 5s     | 否           |
| **限流阈值**           | 配置中心推送            | < 5s     | 否           |
| **Prompt 模板**        | ConfigRegistry 发布事件 | < 5s     | 否           |
| **RAG Policy**         | ConfigRegistry 发布事件 | < 5s     | 否           |

#### 28.2 不支持热更新的配置

| 配置类型          | 原因                   |
| ----------------- | ---------------------- |
| **数据库连接**    | 需重建连接池           |
| **端口/网络配置** | 需重启服务             |
| **SPI 插件加载**  | 需重新加载 ClassLoader |
| **JVM 参数**      | 需重启进程             |

#### 28.3 热更新安全机制

1. 所有配置变更必须通过 ConfigRegistry，记录版本和变更人。
2. 配置变更先推送到灰度节点，验证通过后再全量推送。
3. 节点收到配置变更事件后，先校验 Schema 合法性，再应用。
4. 应用失败自动回滚到上一版本，并发送告警。

------

### 29. 前端对接指南

#### 29.1 任务创建与进度监听

```javascript
// 1. 创建任务
const task = await fetch('/api/v1/tasks', {
  method: 'POST',
  headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
  body: JSON.stringify({
    taskType: 'ARCHITECTURE_ANALYSIS',
    input: {
      source: { type: 'GITHUB', uri: 'https://github.com/org/repo', branch: 'main' },
      instruction: '分析项目架构并生成架构说明文档'
    },
    idempotencyKey: crypto.randomUUID()
  })
}).then(r => r.json());

// 2. 监听进度 (SSE)
const eventSource = new EventSource(`/api/v1/tasks/${task.taskId}/events`);

eventSource.addEventListener('task.status.changed', (e) => {
  const data = JSON.parse(e.data);
  updateTaskStatus(data.status);
});

eventSource.addEventListener('step.progress', (e) => {
  const data = JSON.parse(e.data);
  updateStepProgress(data.stepId, data.progress, data.message);
});

eventSource.addEventListener('artifact.draft.ready', (e) => {
  const data = JSON.parse(e.data);
  showArtifactPreview(data.artifactKey);
});

eventSource.addEventListener('task.completed', (e) => {
  const data = JSON.parse(e.data);
  showCompletionSummary(data);
  eventSource.close();
});

eventSource.addEventListener('error', (e) => {
  const data = JSON.parse(e.data);
  if (data.retryable) {
    showRetryDialog(data);
  } else {
    showError(data);
    eventSource.close();
  }
});
```

#### 29.2 Plan 确认流程

```javascript
// 获取 Plan
const plan = await fetch(`/api/v1/tasks/${taskId}/plan`).then(r => r.json());

// 展示 Plan 供用户审核
renderPlanEditor(plan);

// 用户确认后提交
await fetch(`/api/v1/tasks/${taskId}/confirm`, {
  method: 'POST',
  headers: { 'Authorization': `Bearer ${token}` },
  body: JSON.stringify({
    planVersion: plan.planVersion,
    approvedSteps: plan.plan.steps.map(s => s.stepId),
    modifications: {} // 用户修改的内容
  })
});
```

#### 29.3 Artifact 预览与采纳

```javascript
// 获取 Draft Artifact 预览
const draft = await fetch(`/api/v1/tasks/${taskId}/artifacts/draft`).then(r => r.json());

// 用户预览后采纳
await fetch(`/api/v1/tasks/${taskId}/adopt`, {
  method: 'POST',
  headers: { 'Authorization': `Bearer ${token}` },
  body: JSON.stringify({
    artifactKeys: ['architecture.md'],
    targetPath: '/output/project-docs/'
  })
});
```

------

### 30. 监控告警规则

#### 30.1 核心指标

| 指标                           | 类型      | 告警阈值               | 级别 |
| ------------------------------ | --------- | ---------------------- | ---- |
| `ai_call_error_rate`           | Gauge     | > 10% (5min 窗口)      | P1   |
| `ai_call_p95_latency`          | Histogram | > 30s                  | P2   |
| `ai_call_cost_per_hour`        | Counter   | > 预算 80%             | P2   |
| `mcp_tool_error_rate`          | Gauge     | > 5% (5min 窗口)       | P1   |
| `task_failure_rate`            | Gauge     | > 5% (15min 窗口)      | P1   |
| `task_queue_depth`             | Gauge     | > 1000                 | P2   |
| `cache_hit_rate`               | Gauge     | < 50% (1h 窗口)        | P3   |
| `knowledge_search_p95_latency` | Histogram | > 2s                   | P2   |
| `provider_health_degraded`     | Gauge     | 任一 Provider DEGRADED | P1   |
| `agent_loop_limit_hit`         | Counter   | > 0                    | P2   |
| `path_traversal_detected`      | Counter   | > 0                    | P0   |
| `injection_detected`           | Counter   | > 0                    | P0   |

#### 30.2 告警通道

| 级别          | 通道             | 响应时间 |
| ------------- | ---------------- | -------- |
| **P0 (安全)** | 电话 + 短信 + IM | 5min     |
| **P1 (严重)** | 短信 + IM        | 15min    |
| **P2 (警告)** | IM + 邮件        | 1h       |
| **P3 (通知)** | 邮件             | 次日     |

------

### 31. 性能基准

| 场景                    | 目标值      | 测试条件 |
| ----------------------- | ----------- | -------- |
| **Pattern L1 缓存命中** | < 1ms       | 10K QPS  |
| **Pattern L2 缓存命中** | < 10ms      | 5K QPS   |
| **任务创建 API**        | < 50ms P99  | 1K QPS   |
| **Plan 生成 (AI 调用)** | < 10s P95   | 单任务   |
| **知识检索 (混合)**     | < 500ms P95 | 100 QPS  |
| **Artifact 校验**       | < 100ms P99 | 单文件   |
| **SSE 事件推送延迟**    | < 500ms     | 单任务   |
| **任务状态变更**        | < 20ms P99  | 1K QPS   |
| **审计日志写入**        | < 5ms P99   | 5K QPS   |

------

### 32. 依赖清单

#### 32.1 核心框架

| 依赖             | 版本 | 用途                                      |
| ---------------- | ---- | ----------------------------------------- |
| **JDK**          | 21+  | Virtual Threads、Record、Pattern Matching |
| **Spring Boot**  | 3.3+ | Web、DI、AOP                              |
| **Spring AI**    | 1.0+ | AI Provider 抽象                          |
| **Resilience4j** | 2.x  | 熔断、限流、重试                          |

#### 32.2 存储

| 依赖                             | 用途                        | 是否必须     |
| -------------------------------- | --------------------------- | ------------ |
| **Redis**                        | 缓存、Draft、分布式锁       | 是           |
| **Caffeine**                     | L1 本地缓存                 | 是           |
| **MySQL / PostgreSQL**           | 关系数据持久化              | 是（二选一） |
| **Elasticsearch / OpenSearch**   | 全文检索 (BM25)             | 推荐         |
| **Milvus / PGVector / Weaviate** | 向量存储                    | 推荐         |
| **MinIO / S3**                   | 对象存储 (Artifact、大文件) | 推荐         |

#### 32.3 工具库

| 依赖                                | 用途                     |
| ----------------------------------- | ------------------------ |
| **JGit**                            | Git 仓库读取             |
| **Apache Tika**                     | 文档解析 (PDF/DOCX/PPTX) |
| **tiktoken-java**                   | Token 计算               |
| **Jackson**                         | JSON 序列化/Schema 校验  |
| **Networknt JSON Schema Validator** | JSON Schema 校验         |
| **Micrometer**                      | 指标采集                 |
| **OpenTelemetry**                   | 链路追踪                 |

------

### 33. 环境配置模板

#### 33.1 application.yml 核心配置

```yaml
ai-engine:
  # AI Gateway
  ai:
    default-capability-profile: PLAN_ADVANCED
    providers:
      - id: openai
        type: OPENAI_COMPATIBLE
        base-url: ${OPENAI_BASE_URL:https://api.openai.com/v1}
        credential-ref: openai-api-key
        models:
          - name: gpt-4
            capabilities: [REASONING_ADVANCED, FUNCTION_CALLING, STREAMING]
            context-window: 128000
            max-output-tokens: 4096
          - name: gpt-4o-mini
            capabilities: [REASONING_BASIC, FUNCTION_CALLING, STREAMING]
            context-window: 128000
            max-output-tokens: 16384
      - id: deepseek
        type: OPENAI_COMPATIBLE
        base-url: ${DEEPSEEK_BASE_URL:https://api.deepseek.com/v1}
        credential-ref: deepseek-api-key
        models:
          - name: deepseek-chat
            capabilities: [REASONING_ADVANCED, FUNCTION_CALLING, STREAMING]
            context-window: 64000
            max-output-tokens: 8192
    routing:
      strategy: COST_OPTIMIZED  # COST_OPTIMIZED | QUALITY_FIRST | LATENCY_FIRST
      fallback-enabled: true
      max-retries: 3

  # Policy Engine
  policy:
    default-data-classification: INTERNAL
    max-task-cost: 10.00
    max-daily-cost-per-tenant: 500.00
    require-approval-for: [DELETE, EXTERNAL_SIDE_EFFECT]

  # Cache
  cache:
    pattern:
      l1-ttl: 5m
      l1-max-size: 1000
      l2-ttl: 30m
    semantic:
      ttl: 15m
      max-size: 5000
    embedding:
      ttl: -1  # permanent

  # Task Execution
  task:
    max-concurrent-per-tenant: 10
    default-timeout: 300s
    checkpoint-enabled: true
    checkpoint-interval: 30s
    agent-loop:
      max-turns: 20
      max-tool-calls-per-turn: 10
      max-tool-calls-per-task: 50
      repeated-call-guard: true
      cost-guard: 5.00

  # Knowledge
  knowledge:
    default-top-k: 5
    rerank-enabled: true
    rerank-model: cross-encoder
    freshness-boost-factor: 1.2
    trust-level-weights:
      VERIFIED: 1.5
      COMMUNITY: 1.0
      AUTO_INDEXED: 0.8

  # MCP
  mcp:
    default-timeout: 30s
    max-result-size: 10MB
    sandbox-mode: NETWORK_ONLY  # PROCESS | CONTAINER | NETWORK_ONLY
    health-check-interval: 60s

  # Security
  security:
    path-traversal-guard: true
    ssrf-guard: true
    injection-detection: true
    sensitive-field-patterns:
      - "api[_-]?key"
      - "password"
      - "secret"
      - "token"
      - "credential"

  # Observability
  observability:
    trace-sampling-rate: 1.0
    audit-log-enabled: true
    cost-attribution-enabled: true
```

------

### 34. 常见问题排查指南

| 问题                  | 可能原因                        | 排查步骤                                                |
| --------------------- | ------------------------------- | ------------------------------------------------------- |
| **任务卡在 PENDING**  | Worker 池满 / 队列积压          | 检查 `task_queue_depth` 指标；检查 Worker 健康状态      |
| **Plan 生成超时**     | 模型响应慢 / Context 过大       | 检查 AI 调用延迟；检查 Token 预算是否接近上限           |
| **Artifact 校验失败** | AI 返回非法路径 / Schema 不匹配 | 查看校验日志；检查 `schemaVersion` 是否匹配             |
| **知识检索无结果**    | 索引未构建 / ACL 过滤 / 过期    | 检查文档索引状态；检查用户权限；检查 `expiresAt`        |
| **MCP 工具调用失败**  | Server 不可用 / 未授权 / 超时   | 检查 Server 健康状态；检查 Tool Policy；检查超时配置    |
| **缓存命中率低**      | Key 设计问题 / 版本频繁变更     | 检查 Key 组成；检查配置变更频率                         |
| **成本异常升高**      | 模型路由异常 / Agent 循环       | 检查成本归因；检查 `agent_loop_limit_hit` 指标          |
| **Provider 频繁切换** | 主 Provider 不稳定              | 检查 Provider 健康日志；检查熔断器状态                  |
| **任务恢复失败**      | Checkpoint 损坏 / 版本不兼容    | 检查 Checkpoint 完整性；检查 `promptVersion` 是否仍可用 |
| **数据泄露告警**      | 敏感信息进入 Prompt             | 检查 `sensitive-field-patterns` 配置；检查日志脱敏规则  |

------

### 35. 术语表

| 术语               | 定义                                                         |
| ------------------ | ------------------------------------------------------------ |
| **Artifact**       | 系统产出的结构化交付物（代码、文档、配置、图表等）           |
| **Capability**     | 模型能力标签（如 `PLAN_ADVANCED`、`CODE_GENERATION`），用于路由而非模型名 |
| **Checkpoint**     | 任务执行过程中的持久化快照，用于断点恢复                     |
| **Context Budget** | 分配给 AI 调用的 Token 预算上限                              |
| **DAG**            | 有向无环图，描述 Step 之间的依赖关系                         |
| **Draft**          | 草稿态数据，存储在 Redis，未经验证和用户确认                 |
| **Adopted**        | 采纳态数据，已持久化到正式存储                               |
| **HITL**           | Human-In-The-Loop，人工审批环节                              |
| **MCP**            | Model Context Protocol，模型上下文协议，标准化 AI 与外部工具的交互 |
| **Outbox**         | 发件箱模式，保证业务事务与事件投递的最终一致性               |
| **Pattern**        | 项目模式，描述特定类型项目的特征、规则和 Prompt 模板         |
| **Provider**       | AI 模型供应商（如 OpenAI、DeepSeek、Azure）                  |
| **RAG**            | Retrieval-Augmented Generation，检索增强生成                 |
| **Skill**          | 可复用的能力单元（如 GitHub Reader、Local File Reader）      |
| **SPI**            | Service Provider Interface，服务提供者接口，用于插件化扩展   |
| **Step**           | Plan 中的单个执行单元，对应 DAG 中的一个节点                 |
| **Trace**          | 全链路追踪，从用户请求到最终 Artifact 的完整调用链           |
| **Worker**         | 任务执行器，负责执行 DAG 中的 Step                           |

------

### 36. 变更日志

| 版本       | 日期       | 变更内容                                                     | 作者 |
| ---------- | ---------- | ------------------------------------------------------------ | ---- |
| V1.0       | -          | 初始版本：基础任务编排、单模型支持                           | -    |
| V2.0       | -          | 程序优先原则、Plan-HITL、DAG 执行、Artifact 校验             | -    |
| V3.0       | -          | 多 Provider 支持、AiGateway、Capability 路由                 | -    |
| V3.1       | -          | 知识库 RAG、MCP 平台、策略引擎、配置版本化                   | -    |
| V3.1_Final | 2026-08-20 | 生产化增强：Checkpoint/Resume、评测中心、灰度 A/B、全链路 Trace、数据治理、安全加固、完整接口契约、状态机、性能基准 | -    |

------

至此，本需求规格说明书已完整覆盖从架构决策到开发落地的全部内容，开发团队可直接基于本文档进行编码实施。