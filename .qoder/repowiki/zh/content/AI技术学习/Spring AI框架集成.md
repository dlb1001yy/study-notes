# Spring AI框架集成

<cite>
**本文引用的文件**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [EventSource的原理和使用.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)
- [JavaScript长连接.md](file://前端笔记/JavaScript基础学习/JavaScript长连接.md)
- [SpringBoot配置文件加载顺序.md](file://后端笔记/springboot/SpringBoot配置文件加载顺序.md)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本技术文档围绕Spring AI框架在Spring Boot项目中的集成实践展开，重点覆盖以下主题：
- Spring AI的核心理念与统一抽象能力
- OpenAI兼容模式的实现原理与配置要点
- 在Spring Boot中集成AI功能的完整流程：依赖配置、API密钥管理、客户端初始化
- 文本生成、对话交互与内容处理的调用示例
- 流式响应处理机制：SSE（Server-Sent Events）与WebSocket的实现思路
- 错误处理、重试机制与性能优化策略
- 实际集成案例与最佳实践

## 项目结构
本仓库中与Spring AI集成相关的内容主要分布在以下区域：
- AI学习：包含Spring AI与OpenAI兼容模式的集成说明与示例
- 后端笔记：Spring Boot配置、SSE与WebSocket相关实践
- 前端笔记：EventSource与长连接通信的实现与对比

```mermaid
graph TB
subgraph "AI学习"
A1["Spring宣布接入DeepSeek.md"]
A2["借助deepseek完成python的Deoldfiy黑白照着色工具.md"]
A3["如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md"]
A4["爆肝整理DeepSeek平替网址合集.md"]
end
subgraph "后端笔记"
B1["SpringCloudAlibabaAI简介.md"]
B2["SpringBoot配置文件加载顺序.md"]
end
subgraph "前端笔记"
C1["EventSource的原理和使用.md"]
C2["JavaScript长连接.md"]
end
A1 --> B1
A1 --> C1
B1 --> C1
B2 --> C1
```

图表来源
- [Spring宣布接入DeepSeek.md:1-168](file://AI学习/Spring宣布接入DeepSeek.md#L1-L168)
- [SpringCloudAlibabaAI简介.md:1-812](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md#L1-L812)
- [EventSource的原理和使用.md:1-389](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L1-L389)
- [JavaScript长连接.md:56-95](file://前端笔记/JavaScript基础学习/JavaScript长连接.md#L56-L95)
- [SpringBoot配置文件加载顺序.md:51-688](file://后端笔记/springboot/SpringBoot配置文件加载顺序.md#L51-L688)

章节来源
- [Spring宣布接入DeepSeek.md:1-168](file://AI学习/Spring宣布接入DeepSeek.md#L1-L168)
- [SpringCloudAlibabaAI简介.md:1-812](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md#L1-L812)
- [EventSource的原理和使用.md:1-389](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L1-L389)
- [JavaScript长连接.md:56-95](file://前端笔记/JavaScript基础学习/JavaScript长连接.md#L56-L95)
- [SpringBoot配置文件加载顺序.md:51-688](file://后端笔记/springboot/SpringBoot配置文件加载顺序.md#L51-L688)

## 核心组件
- Spring AI Starter（OpenAI与Ollama）：提供统一的ChatClient与模型调用抽象，屏蔽不同AI服务提供商的差异
- OpenAI兼容模式：通过将第三方服务（如DeepSeek）的OpenAI式端点与密钥注入，实现与OpenAI SDK一致的调用体验
- Ollama本地化部署：在本地或内网部署模型，通过Ollama客户端进行调用，降低对外部网络的依赖
- 流式响应：通过SSE或WebSocket实现服务端到客户端的实时数据推送，满足对话与内容生成的即时反馈需求

章节来源
- [Spring宣布接入DeepSeek.md:23-168](file://AI学习/Spring宣布接入DeepSeek.md#L23-L168)
- [SpringCloudAlibabaAI简介.md:5-27](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md#L5-L27)

## 架构总览
Spring AI在Spring Boot中的典型集成架构如下：

```mermaid
graph TB
FE["前端应用<br/>Vue/React/Angular"] --> API["Spring Boot 控制器层"]
API --> SVC["业务服务层<br/>ChatClient/Model调用"]
SVC --> OPENAI["OpenAI兼容模式<br/>DeepSeek/第三方服务"]
SVC --> OLLAMA["Ollama本地模型"]
API --> SSE["SSE/长轮询<br/>实时流式响应"]
API --> WS["WebSocket<br/>双向实时通信"]
WS --> FE
SSE --> FE
```

图表来源
- [Spring宣布接入DeepSeek.md:29-151](file://AI学习/Spring宣布接入DeepSeek.md#L29-L151)
- [EventSource的原理和使用.md:35-154](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L35-L154)

## 详细组件分析

### OpenAI兼容模式集成
- 依赖配置：引入spring-ai-openai-spring-boot-starter，简化OpenAI式端点与模型参数的配置
- 配置要点：设置base-url为第三方服务的OpenAI式端点，配置api-key与模型名称
- 调用方式：通过ChatClient构建请求，支持同步与流式响应
- 覆盖默认配置：在调用时可临时覆盖模型与参数，实现灵活切换

```mermaid
sequenceDiagram
participant Client as "前端"
participant Controller as "Spring Boot 控制器"
participant Service as "业务服务"
participant OpenAI as "OpenAI兼容端点<br/>DeepSeek"
participant SSE as "SSE/长轮询"
Client->>Controller : "GET /ai/chat?message=..."
Controller->>Service : "构建Prompt并调用ChatClient"
Service->>OpenAI : "POST /chat/completions"
OpenAI-->>Service : "流式响应片段"
Service-->>Controller : "Flux<String>"
Controller-->>SSE : "返回SSE流"
SSE-->>Client : "逐步推送片段"
```

图表来源
- [Spring宣布接入DeepSeek.md:61-88](file://AI学习/Spring宣布接入DeepSeek.md#L61-L88)
- [Spring宣布接入DeepSeek.md:129-151](file://AI学习/Spring宣布接入DeepSeek.md#L129-L151)
- [EventSource的原理和使用.md:10-33](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L10-L33)

章节来源
- [Spring宣布接入DeepSeek.md:29-88](file://AI学习/Spring宣布接入DeepSeek.md#L29-L88)

### Ollama本地化部署集成
- 依赖配置：引入spring-ai-ollama-spring-boot-starter，配置本地Ollama服务地址与模型名称
- 调用方式：通过ChatClient.stream()获取Flux<String>，实现本地模型的流式响应
- 优势：无需公网访问，降低延迟与隐私风险

```mermaid
sequenceDiagram
participant Client as "前端"
participant Controller as "Spring Boot 控制器"
participant Service as "业务服务"
participant Ollama as "Ollama本地服务"
participant SSE as "SSE/长轮询"
Client->>Controller : "GET /ai/chat?message=..."
Controller->>Service : "构建Prompt并调用ChatClient.stream()"
Service->>Ollama : "POST /api/generate"
Ollama-->>Service : "流式响应片段"
Service-->>Controller : "Flux<String>"
Controller-->>SSE : "返回SSE流"
SSE-->>Client : "逐步推送片段"
```

图表来源
- [Spring宣布接入DeepSeek.md:100-151](file://AI学习/Spring宣布接入DeepSeek.md#L100-L151)

章节来源
- [Spring宣布接入DeepSeek.md:92-151](file://AI学习/Spring宣布接入DeepSeek.md#L92-L151)

### 流式响应处理（SSE与WebSocket）
- SSE（Server-Sent Events）：基于HTTP长连接，服务端向客户端单向推送事件流，适合对话与内容生成的增量输出
- WebSocket：全双工通信，适合需要双向交互的场景（如实时协作、游戏等）

```mermaid
flowchart TD
Start(["开始"]) --> SSE["SSE/长轮询"]
Start --> WS["WebSocket"]
SSE --> Push["服务端推送事件流"]
WS --> Bidirect["双向通信"]
Push --> Render["前端渲染增量内容"]
Bidirect --> Render
Render --> End(["结束"])
```

图表来源
- [EventSource的原理和使用.md:35-154](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L35-L154)
- [JavaScript长连接.md:56-95](file://前端笔记/JavaScript基础学习/JavaScript长连接.md#L56-L95)

章节来源
- [EventSource的原理和使用.md:1-389](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L1-L389)
- [JavaScript长连接.md:56-95](file://前端笔记/JavaScript基础学习/JavaScript长连接.md#L56-L95)

### 错误处理与重试机制
- 前端错误处理：基于Axios拦截器统一处理超时、网络错误与业务错误码，提供友好的提示与重试策略
- 后端错误处理：在控制器与服务层捕获异常，结合SSE/长轮询的onerror回调进行重连或降级处理
- 重试策略：指数退避、最大重试次数、超时控制，避免雪崩效应

```mermaid
flowchart TD
Req["请求发起"] --> Resp["响应拦截"]
Resp --> Ok{"状态码=200?"}
Ok --> |是| Done["成功返回"]
Ok --> |否| Err["错误处理"]
Err --> Retry{"是否可重试?"}
Retry --> |是| Backoff["指数退避"]
Backoff --> Req
Retry --> |否| Notify["提示与日志"]
Notify --> Done
```

图表来源
- [SpringBoot配置文件加载顺序.md:51-688](file://后端笔记/springboot/SpringBoot配置文件加载顺序.md#L51-L688)
- [EventSource的原理和使用.md:176-182](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L176-L182)

章节来源
- [SpringBoot配置文件加载顺序.md:51-688](file://后端笔记/springboot/SpringBoot配置文件加载顺序.md#L51-L688)
- [EventSource的原理和使用.md:176-182](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L176-L182)

## 依赖分析
- OpenAI兼容模式依赖：spring-ai-openai-spring-boot-starter
- Ollama本地化依赖：spring-ai-ollama-spring-boot-starter
- 流式响应依赖：Spring MVC的SSE支持与前端EventSource/WebSocket库
- 配置与自动装配：Spring Boot自动配置负责加载application.yml中的AI相关配置

```mermaid
graph LR
A["spring-ai-openai-spring-boot-starter"] --> B["ChatClient/OpenAI式端点"]
C["spring-ai-ollama-spring-boot-starter"] --> D["ChatClient/Ollama本地模型"]
B --> E["SSE/长轮询"]
D --> E
E --> F["前端渲染"]
```

图表来源
- [Spring宣布接入DeepSeek.md:29-110](file://AI学习/Spring宣布接入DeepSeek.md#L29-L110)

章节来源
- [Spring宣布接入DeepSeek.md:29-110](file://AI学习/Spring宣布接入DeepSeek.md#L29-L110)

## 性能考虑
- 流式响应：优先使用SSE或WebSocket，减少一次性大响应带来的延迟
- 超时与重试：合理设置请求超时与重试策略，避免长时间阻塞
- 本地化部署：在内网或本地部署模型，降低网络抖动与带宽限制的影响
- 配置优化：结合Spring Boot配置项，优化MVC、HTTP与线程池等参数

## 故障排查指南
- OpenAI兼容模式无法连接：检查base-url与api-key配置，确认第三方服务可用性
- Ollama本地模型不可用：确认Ollama服务运行状态与模型名称正确
- SSE连接失败：检查CORS配置与Content-Type头，确保前端EventSource正确初始化
- WebSocket连接失败：确认跨域与握手配置，检查防火墙与代理设置
- 前端错误提示：利用Axios拦截器统一处理错误，提供明确的用户提示

章节来源
- [Spring宣布接入DeepSeek.md:47-58](file://AI学习/Spring宣布接入DeepSeek.md#L47-L58)
- [EventSource的原理和使用.md:10-33](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md#L10-L33)

## 结论
Spring AI通过统一抽象与自动配置，显著降低了在Spring Boot中集成AI服务的复杂度。OpenAI兼容模式与Ollama本地化部署为开发者提供了灵活的接入方式；配合SSE与WebSocket，可实现流畅的流式响应体验。结合完善的错误处理与重试机制，可在生产环境中获得稳定可靠的AI集成效果。

## 附录
- 实际集成案例与最佳实践建议
  - 优先采用OpenAI兼容模式，快速对接第三方服务
  - 在内网或本地部署模型时，使用Ollama集成，保障隐私与性能
  - 使用SSE实现对话与内容生成的实时增量输出
  - 在需要双向交互的场景下，采用WebSocket
  - 统一错误处理与重试策略，提升用户体验与系统稳定性