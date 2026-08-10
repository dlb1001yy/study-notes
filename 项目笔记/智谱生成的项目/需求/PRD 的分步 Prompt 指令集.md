为了确保大语言模型（LLM）在生成代码时能够保持**高准确度、零冗余、代码不偷懒**，这份分步 Prompt 指令集将整体重构计划拆解为 **5 个循序渐进的阶段**。



您可以直接将下方框内的提示词**按顺序、逐阶段**发送给 AI。



## 阶段一：基础骨架与统一规范建设

> **目的**：建立项目的全局异常处理、标准响应格式与基础配置，确定包结构。

Plaintext

```
【角色】你是一位资深 Java 架构师。
【任务】请根据下方 PRD 要求，为 Spring Boot 3.x 项目建立基础骨架与全局契约。

【PRD 需求契约】
1. 统一 API 响应格式 Result<T>，包含 code, message, data, timestamp。
2. 统一全局异常处理 GlobalExceptionHandler，捕获自定义业务异常 BusinessException 和参数校验异常 MethodArgumentNotValidException。
3. 提供基础的 application.yml 配置文件示例（包含 MySQL, Redis, MyBatis-Plus 逻辑删除与自动填充配置）。

【要求】
- 代码使用 JDK 17/21 语法（如 Record 或 Lombok）。
- 注意：Spring Boot 3 必须使用 jakarta.servlet.* 而不是 javax.servlet.*。
- 请提供完整的类文件，包含 package 和 import 声明。
```

## 阶段二：数据库 Entity 与 MyBatis-Plus 模版

> **目的**：落地数据库规范，完成 Entity、Mapper 以及自动填充逻辑。

Plaintext

```
【角色】你是一位资深 Java 架构师。
【任务】基于刚才建立的框架，请根据 PRD 数据库演进规范，生成文章表（article）的数据库 DDL 和对应的 MyBatis-Plus 代码。

【PRD 需求契约】
1. 文章表包含字段：id, title, content, category_id, tags, status, is_deleted, create_time, update_time。
2. 必须遵循逻辑删除（is_deleted，0正常/1已删）。
3. 必须包含创建时间与更新时间的自动填充。

【输出内容】
1. MySQL 8.0 DDL 语句（包含合理索引定义）。
2. Article Entity 类（使用 Lombok + MyBatis-Plus 注解）。
3. CustomMetaObjectHandler（实现 BaseEntity 自动填充 create_time 和 update_time）。
4. ArticleMapper 接口。
```

## 阶段三：策略模式重构——云存储模块 (Storage Service)

> **目的**：利用策略模式完成本地上传与阿里云 OSS 的解耦与条件装配。

Plaintext

```
【角色】你是一位资深 Java 架构师。
【任务】请根据 PRD 模块 B 的要求，采用【策略模式】实现多环境文件上传服务。

【PRD 需求契约】
1. 定义抽象接口 FileStorageService，包含 FileUploadResult upload(MultipartFile file, String path)。
2. 实现 LocalFileStorageServiceImpl（本地存储）。
3. 实现 AliyunOssStorageServiceImpl（阿里云 OSS 存储）。
4. 使用 @ConditionalOnProperty 配合 application.yml 中的 storage.type (local|oss) 实现动态 Bean 装配。
5. 编写 StorageController 暴露 /api/v1/storage/upload 接口，统一返回 Result<FileUploadResult>。

【要求】
- 必须包含配置类 StorageAutoConfiguration 统一管理 Bean 装配。
- 逻辑清晰，包含完整的异常抛出（如文件空、上传失败处理）。
```

## 阶段四：安全与鉴权机制 (JWT + XSS 防护)

> **目的**：集成 JWT 双 Token 续期架构以及 Jsoup 防 XSS 注入。

Plaintext

```
【角色】你是一位资深 Java 架构师。
【任务】请根据 PRD 模块 A 的要求，实现 JWT 双 Token 验证与评论/富文本 XSS 过滤。

【PRD 需求契约】
1. 实现 JwtUtils：生成/解析 AccessToken（30分钟）与 RefreshToken（7天），支持 Redis 黑名单校验。
2. 实现 Spring Security 拦截器 JwtAuthenticationFilter，提取 Header 中的 Authorization: Bearer <token> 进行鉴权。
3. 编写 JsoupXssUtil 工具类，提供 cleanHtml(String content) 方法，使用 Safelist.relaxed() 过滤富文本和评论。

【要求】
- 请提供完整的 Spring Security 6.x SecurityConfig 配置类。
- 保证无状态 Session（SessionCreationPolicy.STATELESS）。
```

## 阶段五：高并发限流与 ES 全文检索

> **目的**：通过 Redis+Lua 实现接口限流，并通过事件监听实现 Elasticsearch 索引同步。

Plaintext

```
【角色】你是一位资深 Java 架构师。
【任务】请根据 PRD 模块 C 的要求，实现 Redis 接口限流与 Elasticsearch 索引同步。

【PRD 需求契约】
1. 自定义限流注解 @RateLimit(key, time, count)。
2. 编写 RateLimitAspect 切面，结合 Redis + Lua 脚本实现滑动窗口/令牌桶限流，超限抛出 RateLimitException。
3. 编写 ArticlePublishedEvent 文章发布/更新事件。
4. 使用 Spring Event Listener 监听该事件，异步（@Async）将数据同步更新至 Elasticsearch 索引 blog_article。

【要求】
- 提供完整的 Lua 脚本字符串或文件定义。
- 提供 Spring Data Elasticsearch 的 Document 实体定义与 Repository 接口。
```

## 💡 使用小贴士

1. **增量提问**：发完阶段一后，检查 AI 生成的代码无误再发阶段二。若发现 AI 导错了包（例如用了 `javax` 而不是 `jakarta`），可在发送下一阶段前先提示：“*请修正上一段代码中的包路径，改为 Spring Boot 3 规范的 jakarta.servlet*”。
2. **结合 IDE 工具**：如果您使用的是 **Cursor** 或 **Windsurf**，可以直接将 PRD 保存为 `.md` 文件放在项目中，然后在 Prompt 中直接通过 `@PRD.md` 引用该文档。