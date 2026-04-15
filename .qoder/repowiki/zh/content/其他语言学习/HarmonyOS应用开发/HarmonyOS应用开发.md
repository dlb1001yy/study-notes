# HarmonyOS应用开发

<cite>
**本文引用的文件**
- [app.json5配置文件.md](file://其他语言笔记/HarmonyOS/app.json5配置文件.md)
- [module.json5配置文件.md](file://其他语言笔记/HarmonyOS/module.json5配置文件.md)
- [构建第一个ArkTS应用（Stage模型）.md](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md)
- [ArkTS学习总结.md](file://其他语言笔记/HarmonyOS/ArkTS/ArkTS学习总结.md)
- [Java工程师，怎样学习鸿蒙系统，设计一个学习计划.md](file://其他语言笔记/HarmonyOS/Java工程师，怎样学习鸿蒙系统，设计一个学习计划.md)
- [学习资料收集.md](file://其他语言笔记/HarmonyOS/学习资料收集.md)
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
本指南面向Java开发者与初学者，系统讲解HarmonyOS应用开发，围绕ArkTS语言特性与语法基础、组件与状态管理、应用配置文件（app.json5、module.json5）、从零构建首个Stage模型ArkTS应用、系统集成与权限管理、跨设备协同开发、最佳实践与性能优化、以及Java开发者迁移路径展开。文档以仓库中的HarmonyOS相关笔记为基础，辅以可视化图示帮助理解。

## 项目结构
HarmonyOS工程（Stage模型）采用模块化组织，典型结构如下：
- AppScope > app.json5：应用全局配置（包名、版本、图标、label、最小/目标API版本、多设备差异化配置、多开模式、字体跟随系统等）
- entry模块：
  - src/main/ets：ArkTS源码
  - src/main/ets/entryability：应用入口（EntryAbility）
  - src/main/ets/pages：页面
  - src/main/resources：资源（媒体、字符串、布局等）
  - src/main/module.json5：模块配置（模块名、类型、设备类型、页面路由、abilities、extensionAbilities、权限、metadata、路由表等）
  - build-profile.json5：模块构建配置
  - hvigorfile.ts：模块级构建脚本
  - obfuscation-rules.txt：混淆规则
  - oh-package.json5：包信息与依赖
- 工程根目录：
  - build-profile.json5：工程级配置（签名、产品配置）
  - hvigorfile.ts：工程级构建脚本
  - oh-package.json5：全局依赖覆盖与参数化配置

```mermaid
graph TB
A["AppScope<br/>app.json5"] --> B["entry 模块<br/>module.json5"]
B --> C["src/main/ets<br/>ArkTS源码"]
C --> C1["entryability<br/>EntryAbility"]
C --> C2["pages<br/>页面"]
B --> D["resources<br/>媒体/字符串/布局"]
B --> E["build-profile.json5<br/>模块构建配置"]
B --> F["hvigorfile.ts<br/>模块构建脚本"]
B --> G["oh-package.json5<br/>包与依赖"]
```

图表来源
- [构建第一个ArkTS应用（Stage模型）.md:19-38](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L19-L38)

章节来源
- [构建第一个ArkTS应用（Stage模型）.md:19-38](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L19-L38)

## 核心组件
- ArkTS语言特性与语法
  - 静态类型与严格null-check，减少运行时开销，提升性能与稳定性
  - 与TypeScript/JavaScript互通，支持跨语言调用
  - 编程规范（命名、格式、数组类型、空对象ESObject使用建议等）
- 组件与状态管理
  - 声明式UI（@Entry、@Component、@State、@Prop、@Provide/@Consume等）
  - 页面路由与导航（router.pushUrl、router.back）
- 应用配置
  - app.json5：应用级配置（bundleName、version、min/target API、图标、label、多设备差异化、多开模式、字体跟随系统等）
  - module.json5：模块级配置（name/type、deviceTypes、pages、abilities、extensionAbilities、permissions、metadata、routerMap等）

章节来源
- [ArkTS学习总结.md:1-13](file://其他语言笔记/HarmonyOS/ArkTS/ArkTS学习总结.md#L1-L13)
- [ArkTS学习总结.md:787-935](file://其他语言笔记/HarmonyOS/ArkTS/ArkTS学习总结.md#L787-L935)
- [app.json5配置文件.md:47-81](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L47-L81)
- [module.json5配置文件.md:74-110](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L74-L110)

## 架构总览
HarmonyOS应用采用Stage模型，以模块（HAP）为单位构建，entry模块负责UI入口与页面路由，资源与配置文件共同定义应用行为与外观。

```mermaid
graph TB
subgraph "应用层"
AB["EntryAbility<br/>UI入口"] --> PAGES["Pages<br/>页面"]
AB --> NAV["Navigation/Routing<br/>页面导航"]
end
subgraph "配置层"
APP["app.json5<br/>应用全局配置"]
MOD["module.json5<br/>模块配置"]
end
subgraph "资源层"
RES["resources<br/>媒体/字符串/布局"]
end
APP --> MOD
MOD --> AB
AB --> RES
```

图表来源
- [构建第一个ArkTS应用（Stage模型）.md:19-38](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L19-L38)
- [module.json5配置文件.md:210-303](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L210-L303)
- [app.json5配置文件.md:7-41](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L7-L41)

## 详细组件分析

### ArkTS语言特性与语法
- 静态类型与严格null-check
  - ArkTS强制静态类型，减少运行时类型检查，提升性能
  - 严格null-safety，避免运行时访问undefined/null导致的异常
- 与TypeScript/JavaScript互通
  - ESObject仅在跨语言调用场景使用，避免非必要性能开销
  - 支持TS/JS语法（API 11+），但遵循方舟运行时限制（如禁止eval、with等）
- 编程规范
  - 命名风格（UpperCamelCase、lowerCamelCase、常量全大写）
  - 格式化（空格缩进、行宽、大括号、空格使用、数组类型T[]）
  - 性能与稳定性建议（避免ESObject、优先使用数组方法、finally约束等）

章节来源
- [ArkTS学习总结.md:787-935](file://其他语言笔记/HarmonyOS/ArkTS/ArkTS学习总结.md#L787-L935)
- [ArkTS学习总结.md:13-513](file://其他语言笔记/HarmonyOS/ArkTS/ArkTS学习总结.md#L13-L513)

### 组件与状态管理
- 声明式UI与状态
  - @Entry标记页面入口，@Component定义组件，@State管理组件内部状态
  - 通过@Prop/@Provide/@Consume实现父子/跨层数据传递与状态共享
- 页面路由与导航
  - 使用router.pushUrl跳转页面，router.back返回上一页
  - 可结合Navigation实现转场动画与更丰富的导航体验

```mermaid
sequenceDiagram
participant U as "用户"
participant IDX as "Index 页面"
participant RT as "router"
participant SEC as "Second 页面"
U->>IDX : 点击“Next”
IDX->>RT : pushUrl({ url : 'pages/Second' })
RT-->>SEC : 加载目标页面
U->>SEC : 点击“Back”
SEC->>RT : back()
RT-->>IDX : 返回首页
```

图表来源
- [构建第一个ArkTS应用（Stage模型）.md:174-291](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L174-L291)

章节来源
- [构建第一个ArkTS应用（Stage模型）.md:40-116](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L40-L116)
- [构建第一个ArkTS应用（Stage模型）.md:174-291](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L174-L291)

### 应用配置文件：app.json5
- 关键字段
  - bundleName、versionCode/versionName、min/target API、icon/label/description
  - 设备差异化配置（tablet/tv/car/wearable/default）
  - 多开模式（multiAppMode：multiInstance/appClone）
  - 字体跟随系统（configuration）
  - 进程/多进程（maxChildProcess、isolationMode）
- 示例与说明
  - 提供配置示例与字段含义、取值范围、缺省值说明

章节来源
- [app.json5配置文件.md:7-41](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L7-L41)
- [app.json5配置文件.md:47-81](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L47-L81)
- [app.json5配置文件.md:120-136](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L120-L136)
- [app.json5配置文件.md:137-160](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L137-L160)

### 模块配置文件：module.json5
- 关键字段
  - name/type、deviceTypes、pages（路由与窗口配置）
  - abilities（UIAbility配置：launchType、skills、startWindowIcon/background、orientation、窗口模式等）
  - extensionAbilities（各类扩展能力：form、service、dataShare、push等）
  - permissions（definePermissions/requestPermissions）
  - metadata（自定义元信息、shortcuts、distributionFilter等）
  - routerMap（路由表）
- 示例与说明
  - 提供abilities、skills、extensionAbilities、shortcuts、distributionFilter等配置示例与字段说明

章节来源
- [module.json5配置文件.md:74-110](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L74-L110)
- [module.json5配置文件.md:210-303](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L210-L303)
- [module.json5配置文件.md:365-425](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L365-L425)
- [module.json5配置文件.md:427-531](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L427-L531)
- [module.json5配置文件.md:532-660](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L532-L660)
- [module.json5配置文件.md:761-800](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L761-L800)

### 从零构建首个ArkTS应用（Stage模型）
- 创建工程与模板选择
- 工程目录结构与职责
- 构建第一个页面（文本、按钮、样式）
- 构建第二个页面与路由配置
- 页面间跳转（router.pushUrl/router.back）
- 真机运行与签名配置

```mermaid
flowchart TD
S["开始"] --> C["创建工程<br/>选择模板"]
C --> D["查看目录结构"]
D --> P1["创建Index页面"]
P1 --> P2["创建Second页面"]
P2 --> R["配置路由"]
R --> N["实现跳转<br/>router.pushUrl/back"]
N --> RUN["真机运行/签名"]
RUN --> E["完成"]
```

图表来源
- [构建第一个ArkTS应用（Stage模型）.md:3-323](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L3-L323)

章节来源
- [构建第一个ArkTS应用（Stage模型）.md:3-323](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L3-L323)

### 系统集成机制、权限管理与跨设备协同
- 权限管理
  - definePermissions：系统资源定义的权限
  - requestPermissions：运行时申请的权限集合
  - abilities/extensionAbilities中permissions字段用于组件级权限控制
- 跨设备协同
  - 分布式能力通过软总线连接设备，实现任务调度、数据同步与UI协同
  - Java在FA模型中可实现后台服务与权限配置，ArkTS在Stage模型中承担UI与声明式状态管理
- 分布式API与调试
  - 使用DevEco Studio进行分布式调试与性能分析

章节来源
- [module.json5配置文件.md:91-93](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L91-L93)
- [module.json5配置文件.md:223-224](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L223-L224)
- [Java工程师，怎样学习鸿蒙系统，设计一个学习计划.md:91-113](file://其他语言笔记/HarmonyOS/Java工程师，怎样学习鸿蒙系统，设计一个学习计划.md#L91-L113)

### Java开发者迁移指南
- 学习路径
  - 阶段一：基础知识（系统概述、DevEco Studio、ArkTS/Kotlin/Java）
  - 阶段二：应用开发（Ability、UI、数据存储）
  - 阶段三：分布式能力（软总线、分布式数据、任务调度）
  - 阶段四：实战项目与认证
- 迁移要点
  - UI开发主推ArkTS（声明式），Java适合FA模型后台服务
  - 混合开发：ArkTS构建UI，Java处理业务逻辑
  - 分布式开发优先掌握软总线与KvManager等API

章节来源
- [Java工程师，怎样学习鸿蒙系统，设计一个学习计划.md:36-173](file://其他语言笔记/HarmonyOS/Java工程师，怎样学习鸿蒙系统，设计一个学习计划.md#L36-L173)

## 依赖分析
- 配置文件依赖
  - app.json5定义应用全局能力与设备差异化
  - module.json5定义模块能力、页面路由、组件与权限
- 源码依赖
  - 页面通过router与导航组件相互依赖
  - @Provide/@Consume实现跨组件状态共享
- 构建与脚本
  - hvigorfile.ts与build-profile.json5控制编译与产物

```mermaid
graph LR
APP["app.json5"] --> MOD["module.json5"]
MOD --> SRC["ArkTS 源码"]
SRC --> PAGES["Pages"]
SRC --> NAV["Navigation/Routing"]
MOD --> RES["resources"]
```

图表来源
- [app.json5配置文件.md:7-41](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L7-L41)
- [module.json5配置文件.md:74-110](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L74-L110)
- [构建第一个ArkTS应用（Stage模型）.md:19-38](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L19-L38)

章节来源
- [app.json5配置文件.md:7-41](file://其他语言笔记/HarmonyOS/app.json5配置文件.md#L7-L41)
- [module.json5配置文件.md:74-110](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L74-L110)
- [构建第一个ArkTS应用（Stage模型）.md:19-38](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L19-L38)

## 性能考量
- ArkTS静态类型与严格null-check减少运行时开销，提升启动速度与能耗表现
- 避免不必要的跨语言调用（ESObject），优先使用ArkTS原生类型
- UI层面减少布局层级、避免过度绘制；合理使用@State与@Provide/@Consume，避免频繁重渲染
- 构建阶段开启混淆与压缩（obfuscation-rules.txt），Release模式优化产物体积与性能

章节来源
- [ArkTS学习总结.md:787-935](file://其他语言笔记/HarmonyOS/ArkTS/ArkTS学习总结.md#L787-L935)
- [构建第一个ArkTS应用（Stage模型）.md:303-323](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L303-L323)

## 故障排查指南
- 页面跳转异常
  - 检查pages配置与路由路径是否一致
  - 确认router.pushUrl的url与pages/src一致
- 权限相关问题
  - 在module.json5中正确配置requestPermissions与definePermissions
  - abilities/extensionAbilities中permissions字段用于组件级权限控制
- 真机运行失败
  - 确认签名配置（Support HarmonyOS、Automatically generate signature）
  - 检查设备USB调试与驱动

章节来源
- [module.json5配置文件.md:91-93](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L91-L93)
- [module.json5配置文件.md:223-224](file://其他语言笔记/HarmonyOS/module.json5配置文件.md#L223-L224)
- [构建第一个ArkTS应用（Stage模型）.md:303-323](file://其他语言笔记/HarmonyOS/构建第一个ArkTS应用（Stage模型）.md#L303-L323)

## 结论
通过本指南，读者可系统掌握HarmonyOS应用开发的核心要素：ArkTS语言特性与语法、组件与状态管理、配置文件结构与用途、从零构建首个Stage模型应用、系统集成与权限管理、跨设备协同开发，以及最佳实践与迁移路径。建议结合仓库中的示例与配置文件进行实操演练，逐步完成从入门到进阶的开发旅程。

## 附录
- 学习资料与官方文档链接
  - [HarmonyOS 官方文档](https://developer.huawei.com/consumer/cn/doc/)
  - [HarmonyOS 开发者官网](https://developer.huawei.com/consumer/cn/)
  - [HarmonyOS 认证](https://developer.huawei.com/consumer/cn/training/certification)

章节来源
- [学习资料收集.md:3-11](file://其他语言笔记/HarmonyOS/学习资料收集.md#L3-L11)