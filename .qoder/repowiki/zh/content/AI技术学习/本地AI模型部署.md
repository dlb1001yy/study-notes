# 本地AI模型部署

<cite>
**本文引用的文件**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考量](#性能考量)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本指南围绕本地AI模型部署展开，聚焦Ollama等本地推理服务的安装与配置、GPU优化（CUDA版本选择、显存管理、性能调优）、模型选择与量化、推理加速、安全与访问控制、监控与维护、以及可复用的部署脚本与配置示例。内容基于仓库中与AI模型部署、容器化、Shell自动化、监控可观测性相关的材料整理而成，旨在帮助读者从零到一完成本地AI推理服务的搭建与运维。

## 项目结构
仓库中与本地AI部署直接相关的内容主要分布在以下区域：
- AI学习：包含Ollama GPU配置、Spring接入DeepSeek、Python图像处理工具等
- 工具笔记/docker：Docker与docker-compose的安装与使用
- 其他语言笔记/shell：大量Shell脚本，可用于自动化部署、监控与维护
- 后端笔记/springcloud：API网关监控与日志记录，便于构建可观测性

```mermaid
graph TB
subgraph "AI学习"
A1["Ollama GPU配置<br/>如何设置ollama使用GPU并提高GPU使用率"]
A2["Spring接入DeepSeek<br/>Spring宣布接入DeepSeek"]
A3["Python图像处理工具<br/>借助deepseek完成python的Deoldfiy黑白照着色工具"]
end
subgraph "工具笔记/Docker"
B1["Docker简介与安装<br/>dokcer简介和安装"]
B2["Docker Compose安装<br/>docker-compose简介与安装"]
end
subgraph "其他语言笔记/Shell"
C1["18个工作中常用Shell脚本"]
end
subgraph "后端笔记/Spring Cloud"
D1["API网关监控与日志<br/>API网关详解"]
end
A1 --> B1
A2 --> B1
A3 --> B1
B1 --> B2
B2 --> C1
C1 --> D1
```

**图表来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

**章节来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

## 核心组件
- 本地推理服务（Ollama）：通过环境变量指定GPU后端，实现本地模型推理
- 模型运行与调用（Spring AI + Ollama）：在Spring应用中通过Ollama启动的本地模型提供对话能力
- 图像处理工具（Python + DeOldify）：本地推理图像上色，演示推理服务在图形任务中的应用
- 容器化（Docker + docker-compose）：将服务打包为容器，便于部署与扩展
- 自动化与运维（Shell脚本）：用于监控、日志轮转、服务启停、安全防护等
- 可观测性（API网关监控与日志）：采集请求量、响应时间、错误率、资源使用等指标

**章节来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

## 架构总览
本地AI部署的整体架构由“推理服务（Ollama）—应用（Spring AI）—容器（Docker）—自动化（Shell）—可观测性（API网关监控）”构成。推理服务负责模型加载与推理；应用通过Spring AI调用本地或远端模型；容器化便于标准化部署；Shell脚本负责自动化运维；可观测性保障运行稳定性。

```mermaid
graph TB
subgraph "本地推理层"
OLL["Ollama 本地推理服务"]
DE["DeOldify 图像上色工具"]
end
subgraph "应用层"
SPR["Spring AI 应用"]
CFG["Spring 配置Ollama/OpenAI"]
end
subgraph "容器化"
DKR["Docker 容器"]
DCMP["docker-compose 编排"]
end
subgraph "运维与监控"
SH["Shell 脚本监控/日志/安全"]
MON["API网关监控与日志"]
end
OLL --> SPR
DE --> SPR
CFG --> SPR
SPR --> DKR
DKR --> DCMP
DCMP --> SH
SH --> MON
```

**图表来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)

## 详细组件分析

### Ollama本地推理与GPU优化
- 环境变量配置：通过设置GPU后端与可见GPU设备，确保推理在GPU上执行，显著降低CPU占用
- 验证与监控：通过命令行查看进程与GPU使用率，确认推理在GPU上运行
- 日志与问题定位：通过查看服务日志，辅助定位推理异常

```mermaid
flowchart TD
Start(["开始"]) --> CheckGPU["检查显卡是否支持<br/>查看CUDA版本与驱动"]
CheckGPU --> InstallCUDA["安装CUDA Toolkit本地安装"]
InstallCUDA --> VerifyCUDA["验证CUDA安装nvcc --version"]
VerifyCUDA --> SetEnv["设置环境变量<br/>OLLAMA_GPU_LAYER=CUDA<br/>CUDA_VISIBLE_DEVICES=GPU UUID"]
SetEnv --> LaunchOllama["启动Ollama本地推理服务"]
LaunchOllama --> VerifyGPU["使用命令行查看进程与GPU使用率"]
VerifyGPU --> LogCheck["查看服务日志进行问题定位"]
LogCheck --> End(["结束"])
```

**图表来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)

**章节来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)

### Spring AI与Ollama集成
- 依赖与配置：通过Spring AI的Ollama Starter，配置本地Ollama服务地址与模型名称
- 控制器调用：在控制器中发起对话请求，返回流式响应
- 切换与扩展：可灵活切换不同模型或参数，保持业务代码稳定

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Spring 控制器"
participant ChatClient as "ChatClient"
participant Ollama as "Ollama 本地服务"
participant Model as "本地模型"
Client->>Controller : GET /ai/chat?message=...
Controller->>ChatClient : prompt(message).stream()
ChatClient->>Ollama : 推理请求
Ollama->>Model : 加载并推理
Model-->>Ollama : 推理结果
Ollama-->>ChatClient : 流式响应
ChatClient-->>Controller : 流式内容
Controller-->>Client : 200 OK流式响应
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)

### Python图像处理工具（DeOldify）
- 环境与依赖：安装依赖库与模型，注意加载模型时的安全参数调整
- 设备选择：优先使用GPU，否则回退到CPU
- 界面与打包：使用tkinter构建简单界面，使用Nuitka打包为可执行文件
- 模型与渲染：通过渲染因子控制上色细节程度

```mermaid
flowchart TD
Start(["开始"]) --> Setup["安装依赖与模型"]
Setup --> Adjust["调整模型加载安全参数"]
Adjust --> DeviceSel["选择设备GPU/CPU"]
DeviceSel --> Run["运行图像上色"]
Run --> Save["保存结果图像"]
Save --> End(["结束"])
```

**图表来源**
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

**章节来源**
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)

### 容器化与编排（Docker + docker-compose）
- Docker基础：镜像、容器、仓库、守护进程等概念
- docker-compose：通过单一模板文件定义与编排多容器应用
- 网络与代理：可配置镜像加速与网络桥接，便于容器互联

```mermaid
graph TB
IMG["镜像 Images"] --> CON["容器 Containers"]
CON --> NET["网络 Network"]
DKR["Docker 守护进程"] --> IMG
DKR --> CON
DCMP["docker-compose 编排"] --> CON
DCMP --> NET
```

**图表来源**
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)

**章节来源**
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)

### 自动化与运维（Shell脚本）
- 常用脚本：文件一致性检测、定时清空日志、网卡流量监控、异常IP封禁、进程管理等
- 可用于：日志轮转、服务健康检查、安全防护、批量任务调度

```mermaid
flowchart TD
Start(["开始"]) --> Choose["选择脚本场景"]
Choose --> Exec["执行脚本如：监控/封禁/清空日志"]
Exec --> Report["生成报告/日志"]
Report --> End(["结束"])
```

**图表来源**
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)

**章节来源**
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)

### 可观测性（API网关监控与日志）
- 指标采集：请求量、响应时间、错误率、资源使用率、队列长度、流量趋势
- 日志记录：请求/响应日志、错误日志、安全日志、性能日志、跟踪日志
- 工具与实践：Prometheus/Grafana、ELK Stack等

```mermaid
flowchart TD
Start(["开始"]) --> Collect["采集指标与日志"]
Collect --> Store["存储与索引"]
Store --> Visual["可视化与告警"]
Visual --> Alert["异常告警与处置"]
Alert --> End(["结束"])
```

**图表来源**
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

**章节来源**
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

## 依赖分析
- 组件耦合：Spring AI依赖Ollama本地服务；DeOldify依赖Python推理库与模型；容器化依赖Docker生态；Shell脚本用于运维支撑；可观测性贯穿全链路
- 外部依赖：CUDA驱动与Toolkit、NVIDIA GPU、Docker与docker-compose、Spring AI Starter、Python生态（torch/tkinter/Nuitka等）

```mermaid
graph TB
SPR["Spring AI"] --> OLL["Ollama"]
DE["DeOldify"] --> PY["Python生态"]
OLL --> CUDA["CUDA/驱动"]
DKR["Docker"] --> DCMP["docker-compose"]
SH["Shell脚本"] --> DKR
MON["API网关监控"] --> SPR
```

**图表来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

**章节来源**
- [Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)
- [docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
- [API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

## 性能考量
- GPU优先：通过环境变量强制Ollama使用GPU后端，显著降低CPU占用与推理延迟
- 显存管理：合理选择模型尺寸与批处理参数，避免显存溢出；必要时降低渲染因子或模型精度
- 推理加速：在Spring应用中使用流式响应，减少等待时间；结合容器资源限制与亲和性调度
- 系统优化：Shell脚本定期清理日志与缓存，避免磁盘与内存压力；监控CPU/GPU使用率，及时扩容或降载

[本节为通用指导，无需特定文件引用]

## 故障排除指南
- GPU未生效：检查CUDA安装与驱动版本，确认环境变量设置，使用命令行验证GPU使用率
- 模型加载失败：调整模型加载安全参数，确保依赖库版本匹配
- 容器启动异常：检查镜像与网络配置，确认端口映射与卷挂载
- 日志定位：查看服务日志，结合Shell脚本的监控输出，定位异常时间段与异常指标
- 安全防护：利用Shell脚本封禁异常IP，结合防火墙策略与访问控制

**章节来源**
- [如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
- [借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)

## 结论
通过Ollama本地推理、Spring AI集成、Python图像处理工具、Docker容器化与docker-compose编排、Shell自动化脚本以及API网关监控，可构建一套完整的本地AI模型部署与运维体系。建议在部署前完成硬件与驱动评估、模型与量化策略制定、安全与访问控制设计，并建立完善的监控与维护流程，以确保系统稳定、高效、可扩展。

[本节为总结性内容，无需特定文件引用]

## 附录
- 部署脚本与配置示例路径（以文件路径代替具体代码内容）
  - Ollama GPU配置与验证：[如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md](file://AI学习/如何设置ollama使用GPU并提高GPU使用率，不让你的CPU满载，不会出现卡顿.md)
  - Spring AI与Ollama集成：[Spring宣布接入DeepSeek.md](file://AI学习/Spring宣布接入DeepSeek.md)
  - Python图像处理工具（DeOldify）：[借助deepseek完成python的Deoldfiy黑白照着色工具.md](file://AI学习/借助deepseek完成python的Deoldfiy黑白照着色工具.md)
  - Docker与docker-compose安装：[docker入门到实践/dokcer简介和安装.md](file://工具笔记/docker/docker入门到实践/dokcer简介和安装.md)、[docker入门到实践/docker-compose简介与安装.md](file://工具笔记/docker/docker入门到实践/docker-compose简介与安装.md)
  - Shell自动化脚本：[18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)
  - API网关监控与日志：[API网关详解.md](file://后端笔记/springcloud/API网关详解.md)

[本节为索引性内容，无需特定文件引用]