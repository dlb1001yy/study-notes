# AI技术学习

<cite>
**本文引用的文件**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [爆肝整理DeepSeek平替网址合集.md](file://AI学习/爆肝整理DeepSeek平替网址合集.md)
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)
</cite>

## 目录
1. [引言](#引言)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考量](#性能考量)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 引言
本学习指南围绕AI技术的最新趋势与应用展开，聚焦大语言模型、机器学习与深度学习的核心要点，系统梳理Spring AI框架的集成方法（OpenAI兼容模式、本地模型部署、流式响应处理），并提供DeepSeek、Ollama等主流工具的使用指南与实践案例。同时结合Python在图像处理领域的典型应用（如黑白照片着色），强调AI技术在安全与伦理方面的注意事项，帮助读者构建从理论到实践的完整知识体系。

## 项目结构
本仓库中与AI学习相关的内容主要集中在“AI学习”“后端笔记/springcloud”“前端笔记/JavaScript基础学习/EventSource”等目录。核心文件包括：
- Spring AI与DeepSeek集成指南
- Ollama本地部署与GPU优化
- Python图像处理（Deoldify黑白照片着色）
- Spring Cloud Alibaba AI生态与示例
- 前端EventSource/Server-Sent Events实时推送

```mermaid
graph TB
A["AI学习<br/>Spring AI集成/本地部署/模型平替"] --> B["后端笔记/springcloud<br/>Spring Cloud Alibaba AI"]
A --> C["前端笔记/JavaScript基础学习/EventSource<br/>SSE/实时推送"]
A --> D["Python图像处理<br/>Deoldify黑白照片着色"]
B --> E["Spring Cloud Alibaba AI示例<br/>聊天/文生图/文生语音"]
C --> F["前端Vue/HTML示例<br/>SSE聊天室"]
D --> G["Python依赖/模型/打包工具"]
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实实时聊天的小例子.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

## 核心组件
- Spring AI框架：提供统一的AI模型抽象、跨提供商API、向量存储集成与Spring Boot自动装配能力，简化大模型接入与配置。
- DeepSeek模型：支持OpenAI兼容端点与本地Ollama部署，便于快速集成与离线使用。
- Ollama本地部署：提供模型拉取、运行与GPU优化配置，显著降低推理延迟与CPU占用。
- Deoldify图像处理：基于Python与深度学习模型，实现黑白照片自动着色，支持GUI与打包为可执行工具。
- 前端SSE/EventSource：实现后端流式数据的实时推送，支撑聊天、状态更新等场景。

**章节来源**
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)

## 架构总览
下图展示了从浏览器到后端服务，再到AI模型（OpenAI兼容/本地Ollama）的整体调用链路与数据流。

```mermaid
sequenceDiagram
participant Browser as "浏览器/前端"
participant SSE as "SSE/EventSource"
participant Backend as "Spring Boot后端"
participant SpringAI as "Spring AI客户端"
participant Provider as "AI模型提供方/OpenAI兼容/本地Ollama"
Browser->>SSE : "建立SSE连接"
SSE-->>Browser : "接收流式事件"
Browser->>Backend : "发起AI请求"
Backend->>SpringAI : "封装Prompt/Options"
SpringAI->>Provider : "调用模型API"
Provider-->>SpringAI : "返回流式/非流式响应"
SpringAI-->>Backend : "封装响应"
Backend-->>SSE : "推送事件/数据"
SSE-->>Browser : "实时更新UI"
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)

## 详细组件分析

### Spring AI与DeepSeek集成（OpenAI兼容模式）
- 统一接口：通过Spring AI的OpenAI Starter，以OpenAI风格的端点与参数调用DeepSeek，降低迁移成本。
- 配置要点：设置base-url为DeepSeek的OpenAI兼容端点、API密钥与模型名称；必要时通过代理站点规避充值限制。
- 调用方式：在控制器中注入ChatClient，构造Prompt并调用，支持同步与流式响应。
- 参数覆盖：可在调用时临时覆盖默认模型与温度等参数，满足不同场景需求。

```mermaid
flowchart TD
Start(["开始"]) --> AddDep["添加OpenAI Starter依赖"]
AddDep --> Config["配置application.yml<br/>base-url/api-key/model"]
Config --> Controller["编写控制器<br/>注入ChatClient"]
Controller --> Call["构造Prompt并调用"]
Call --> SyncOrStream{"是否需要流式响应？"}
SyncOrStream --> |否| SyncResp["返回同步响应"]
SyncOrStream --> |是| StreamResp["返回Flux流式响应"]
SyncResp --> End(["结束"])
StreamResp --> End
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)

### Spring AI与DeepSeek集成（本地Ollama部署）
- 本地化优势：无需外部网络与API密钥，适合隐私敏感与离线场景。
- 部署步骤：通过Ollama拉取DeepSeek模型，配置本地base-url与模型名称。
- 代码调用：与OpenAI兼容模式类似，但指向本地服务，适合内网或边缘部署。

```mermaid
flowchart TD
OllamaStart["Ollama启动"] --> PullModel["拉取DeepSeek模型"]
PullModel --> LocalConfig["配置application.yml<br/>本地base-url/model"]
LocalConfig --> Controller["控制器调用ChatClient"]
Controller --> LocalCall["调用本地Ollama服务"]
LocalCall --> Resp["返回响应"]
Resp --> End(["结束"])
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)

### Ollama本地部署与GPU优化
- 显卡支持：先确认显卡计算能力，使用nvidia-smi查看CUDA版本与GPU状态。
- CUDA安装：下载并安装CUDA Toolkit，验证nvcc版本。
- 环境变量：设置OLLAMA_GPU_LAYER与CUDA_VISIBLE_DEVICES（推荐使用UUID），确保模型在GPU上运行。
- 验证与监控：通过ollama ps观察CPU/GPU使用占比，结合任务管理器直观对比性能差异。

```mermaid
flowchart TD
CheckGPU["查看显卡参数"] --> InstallCUDA["安装CUDA Toolkit"]
InstallCUDA --> EnvVar["设置环境变量<br/>OLLAMA_GPU_LAYER/CUDA_VISIBLE_DEVICES(UUID)"]
EnvVar --> Verify["验证GPU运行<br/>ollama ps + 任务管理器"]
Verify --> Optimize["根据日志优化参数"]
Optimize --> Done(["完成"])
```

**图表来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)

**章节来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)

### Python图像处理：Deoldify黑白照片着色
- 环境与依赖：安装Deoldify及相关依赖，下载训练模型（可能需要代理）。
- 运行与修复：首次运行可能因torch.load安全策略报错，按提示调整参数后即可运行。
- GUI与交互：使用tkinter构建滑动条调节渲染因子、按钮选择图片路径，生成着色结果。
- 打包与分发：使用Nuitka将Python脚本打包为Windows可执行文件，注意将models文件夹与exe置于同一路径。

```mermaid
flowchart TD
Setup["安装Python/依赖/模型"] --> Run["运行Deoldify"]
Run --> Fix["修复torch.load安全问题"]
Fix --> GUI["构建tkinter界面<br/>滑动条+按钮"]
GUI --> Transform["调用模型进行着色"]
Transform --> Save["保存结果图片"]
Save --> Package["Nuitka打包为exe"]
Package --> Done(["完成"])
```

**图表来源**
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

**章节来源**
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

### Spring Cloud Alibaba AI生态与示例
- 能力概览：支持多提供商模型、聊天与文生图/文生语音等多模态应用，提供OutParser、Prompt Template等实用能力。
- 快速开始：创建父工程与子工程，引入Spring Cloud Alibaba AI Starter，配置API Key。
- 示例场景：单轮对话、多轮对话、文生图、文生语音，配套前后端示例代码，便于快速落地。

```mermaid
classDiagram
class Controller {
+completion(message)
+multi(message)
+genImg(prompt)
+genAudio(text)
}
class Service {
<<abstract>>
+completion(message)
+multiCompletion(message)
+genImg(prompt)
+genAudio(text)
}
class Impl {
+completion(message)
+multiCompletion(message)
+genImg(prompt)
+genAudio(text)
}
Controller --> Service : "依赖"
Service <|-- Impl : "实现"
```

**图表来源**
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)

**章节来源**
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)

### 前端SSE/EventSource实时推送
- 原理：基于HTTP长连接，服务器向客户端推送事件数据，适合聊天、监控等单向实时场景。
- 后端：使用SseEmitter/Spring MVC，注册用户、发送消息、广播在线用户列表。
- 前端：创建EventSource对象，监听onmessage事件，处理数据并更新UI；支持错误重连。

```mermaid
sequenceDiagram
participant FE as "前端Vue"
participant SSE as "EventSource"
participant BE as "后端SseEmitter"
FE->>SSE : "new EventSource(url)"
SSE-->>FE : "onmessage事件"
FE->>BE : "发送消息/获取在线用户"
BE-->>SSE : "推送事件数据"
SSE-->>FE : "更新聊天/状态"
```

**图表来源**
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)

**章节来源**
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)

## 依赖分析
- Spring AI与OpenAI兼容：通过OpenAI Starter简化第三方模型接入，统一配置与调用方式。
- Spring Cloud Alibaba AI：提供国内模型（通义系列）的适配与示例，降低本地化门槛。
- Ollama：本地模型运行与管理，结合CUDA环境变量实现GPU加速。
- Deoldify：Python生态中的图像着色工具，依赖torch与模型权重。
- 前端SSE：浏览器原生EventSource，配合后端SseEmitter实现低耦合实时推送。

```mermaid
graph LR
SpringAI["Spring AI"] --> OpenAI["OpenAI兼容端点"]
SpringAI --> Ollama["Ollama本地模型"]
SpringCloud["Spring Cloud Alibaba AI"] --> Tongyi["通义系列模型"]
Deoldify["Deoldify图像处理"] --> Torch["PyTorch/模型权重"]
FE["前端EventSource"] --> SSE["SseEmitter后端"]
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [SpringCloudAlibabaAI简介.md](file://后端笔记/springcloud/SpringCloudAlibabaAI简介.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

## 性能考量
- GPU加速：通过设置OLLAMA_GPU_LAYER与CUDA_VISIBLE_DEVICES（UUID）将模型调度至GPU，显著降低推理时延，避免CPU高负载。
- 模型参数：合理设置温度、上下文长度等参数，平衡生成质量与性能。
- 本地部署：在内网或边缘侧部署模型，减少网络抖动与带宽消耗，提升交互流畅度。
- 前端SSE：在高频事件推送场景下，注意连接生命周期与错误重连策略，避免资源泄漏。

[本节为通用指导，无需特定文件引用]

## 故障排查指南
- DeepSeek API充值限制：可通过代理站点继续使用，关注官方状态与替代方案。
- Ollama GPU未启用：检查CUDA安装、环境变量配置与GPU可见性，使用ollama ps与任务管理器核对运行状态。
- Deoldify运行报错：按提示调整torch.load安全参数，确保模型权重可加载。
- 前端SSE连接失败：确认CORS配置、后端SseEmitter回调与前端EventSource.onerror重连逻辑。

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md](file://前端笔记/JavaScript基础学习/EventSource/EventSource的原理和使用——结合eladmin实现实时聊天的小例子.md)

## 结论
通过Spring AI与Spring Cloud Alibaba AI的统一抽象，开发者可以快速接入DeepSeek等主流模型，并在OpenAI兼容模式与本地Ollama部署之间灵活切换。结合Ollama的GPU优化与Deoldify的图像处理能力，可构建从后端推理到前端实时展示的完整AI应用闭环。同时，遵循安全与伦理准则，重视数据隐私与算法公平，是AI应用可持续发展的基石。

[本节为总结性内容，无需特定文件引用]

## 附录
- DeepSeek平替服务导航：涵盖多平台接入与使用入口，便于快速体验与对比。
- 模型选择与参数调优：根据任务类型（对话/图像/语音）选择合适模型与参数组合。
- 实际应用案例：聊天、图像生成、语音合成与图像处理等场景的端到端实现思路。

**章节来源**
- [爆肝整理DeepSeek平替网址合集.md](file://AI学习/爆肝整理DeepSeek平替网址合集.md)