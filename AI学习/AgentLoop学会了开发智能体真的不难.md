## 为什么需要 Agent Loop

### 大模型的三种用法

用大模型做一件事，有三层递进的用法：

| 维度 | 直接调用 | Workflow（固定工作流） | Agent Loop（智能体循环） |
| --- | --- | --- | --- |
| 做法 | 拼好提示词调一次 API（模型接口），拿结果 | 把任务拆成多步，每步调一次模型，步骤之间由你的代码控制流转 | 把决策权交给模型：模型说要调工具就执行，结果喂回去再问 |
| 决策者 | 用户 | 你的代码 | 模型 |
| 模型调用次数 | 1 次 | N 次（由代码写死） | 不确定（由模型输出决定） |
| 核心工作 | 写提示词 | 设计流程 | 定义工具和循环 |
| 典型场景 | 翻译、摘要、问答 | 文档流水线、RAG（检索增强生成） | 编程助手、自动化任务 |

直接调用和 Workflow 里，下一步做什么是你写死的；到了 Agent 模式， **步骤之间的流转由模型的输出内容驱动** 。代码只做两件事：把用户输入和工具结果喂给模型；模型输出里有工具调用就执行，没有就认为可以停了。

「什么时候停」也不是模型说的，而是一条人类定义的规则： **模型一次输出里不再包含工具调用，就认为任务结束。**

### 最简循环：十几行

剥掉产品特性，一个能用的 Agent Loop 只要一个 `while`（循环）：调模型 → 有工具调用就执行并回填 → 再调模型 → 没有工具调用就退出。

```
// 最简 Agent Loop（伪代码）
while (true) {
  const response = await callModel(model, messages, tools);
  messages.push(response);
  if (response.stopReason !== "toolUse") return messages;
  for (const call of response.toolCalls) {
    messages.push(await executeTool(call));
  }
}
```

### 真实产品会多出什么

十几行能跑通 demo（演示），但天天用的 Coding Agent（编程智能体）还会同时碰上这些情况：

| 真实场景 | 最简循环缺什么 | Pi 的叠加 |
| --- | --- | --- |
| 模型还在写报告，用户补一句「金额单位是分，别算错了」 | 插话没有入口 | **steering（插话）队列** ：轮初、轮末取紧急消息 |
| 模型已经说写完了，用户才说「再加一张表」 | 已经退出，只能外面另起一次 | **follow-up（追加）外层循环** ：同一 Trace（一次完整运行）内续跑 |
| 工具参数写到一半被 token（词元）上限截断，半截 JSON（结构化参数）还能解析 | 参数能解析就执行 | **截断保护** ：`length`（输出达上限）且带工具调用则整批不执行 |
| 对话太长要换摘要；或想按任务难度换模型 | 没有「两轮之间」的固定时机 | **`prepareNextTurn`（准备下一轮）钩子** ：换上下文、模型、思考档位 |
| 「报告里必须写数据口径」是业务完成条件 | 只会用「没有工具调用」判断结束 | **`finishTurn`（本轮收尾）钩子** ：可要求再走一轮或立刻停 |
| 统计脚本退出码不是 0；用户按了中断 | 异常打断循环，分不清该不该重试 | **失败分类** ：工具失败写成 `toolResult`（工具结果消息）交回模型；请求失败 / 中断直接退出循环，交给产品层决定 |

把这些情况压成一句话：\<font color="red"> **哪些是循环必须知道的控制流，哪些只是外面想在某个时刻插一脚？** \</font> 前者留在内核，后者做成钩子。Pi 用 **模板方法模式** （Template Method，父类定骨架、子类填步骤）固定循环骨架，用 **策略模式** （Strategy，运行时注入可变算法）把可变步骤交给外层注入：

| 模式角色 | Pi 中的对应物 |
| --- | --- |
| 模板方法（固定骨架） | `runLoop`（循环骨架函数，`packages/agent/src/agent-loop.ts`）：固定步骤顺序与循环条件 |
| 可变步骤（钩子） | `AgentLoopConfig`（循环配置）上的 `prepareNextTurn`、`prepareRequest`、`transformContext`、`convertToLlm`、`beforeToolCall`、`afterToolCall`、`finishTurn` |
| 具体策略（谁来填） | `pi-coding-agent`（编码智能体产品层）注入的实现：压缩、会话投影、模型路由、权限审核、业务验收 |
| 事件通知（观察者） | `emit`（发事件）逐个 `await`（等待）监听器，只通知订阅者，不改变循环走向 |

## 几个核心概念

### Trace、Turn、Message、ToolExecution

读源码之前，先把四个反复出现的词定清楚： **Trace（一次完整运行）、Turn（一轮）、Message（消息）、ToolExecution（一次工具执行）** 。它们从小到大逐层嵌套，边界全部由 `pi-agent-core`（内核包）的事件与类型定义（`packages/agent/src/types.ts`）给出。先看下面的嵌套图，重点盯两处：最外层「Session（会话）活动」里可能装着两个 Trace（重试后的第二次运行）；每个 Turn 只有一次模型调用。后文的全流程图会沿用同样的紫色框来画 Trace 与 Turn。

### 四层嵌套关系图

![一次会话活动里，Trace、Turn、Message、ToolExecution 怎么嵌套](../Typora-Images/external/640.svg+xml)

四个词逐条对齐：

- **Trace（一次完整运行）** ：从 `agent_start`（运行开始事件）到 `agent_end`（运行结束事件）的一次底层运行，由一个或多个 Turn 组成。代码里没有名为 `Trace` 的类，它是按事件边界定义的逻辑单位：`Agent.runWithLifecycle`（运行生命周期包装）包住 `runAgentLoop`（发起运行的入口函数）。
- **Turn（一轮）** ：一次模型调用，加上这次调用触发的整批工具执行。边界是 `turn_start`（本轮开始）/ `turn_end`（本轮结束），落在 `runLoop` 内层的一圈。 **一个 Turn 只有一次模型调用** ；把工具结果喂回去再请求，已经进入下一个 Turn。
- **Message（消息）** ：循环内部流转的是 `AgentMessage`（内核消息），到模型边界才经 `convertToLlm`（转模型消息钩子）变成模型能收的 `Message`（模型消息）。边界事件是 `message_start`（消息开始）/ `message_update`（流式分片）/ `message_end`（消息定稿）。
- **ToolExecution（一次工具执行）** ：一次工具调用从开始处理到定稿，包含查找、校验、审核、执行、回填。边界是 `tool_execution_start`（工具开始）/ `tool_execution_update`（工具进度）/ `tool_execution_end`（工具结束），代码落点是 `prepareToolCall`（准备工具调用）+ `runToolCall`（执行单个工具调用）。

### 会话投影是什么

上面出现的「会话投影」概念，它是产品层注入的众多策略之一，这里先说明白，后面第 6 课再完整展开。

> **会话投影** ： **它是「这次请求要发给模型的那份上下文」，且是每次请求前先算出来的** 。
> 
> Pi 把全部历史当成一棵只追加的会话树（写侧，事实），每次请求前用 `buildSessionProjection` 按当前 `leafId` 沿父指针挑出一条路径，再叠加压缩摘要、`context_edit` 排除或替换，重建成 `messages / model / thinkingLevel`（读侧，视图）。这个动作被安排在 `prepareRequest` 钩子里，是请求发出前的最后一次对齐——所以发出去的永远是投影，不是内存里碰巧留下的那个数组。
> 
> 回退、分叉、压缩都只改「看哪条路径」，不改历史本身。

![会话投影：请求前重算的当前视图](../Typora-Images/external/640-17979899487962.svg+xml)

## 如何实现 Agent Loop

Pi 的循环只有一个骨架 `runLoop`（循环骨架函数），一圈按固定顺序走完。先看全流程总图，所有概念都标在图上： **最外层紫色实线框是 Trace，内层紫色虚线框是 Turn，绿色横条与绿色文字是事件通知** 。

### Agent Loop 全流程图

![Agent Loop 全流程：内核骨架、钩子与事件](../Typora-Images/external/640-17979899528314.svg+xml)

看图时分清五种框线就够了：

- **紫色框：Trace 与 Turn 的边界。** 最外层实线框是 Trace（`agent_start` → `agent_end`）；虚线框是 Turn（`turn_start` → `turn_end`，一圈 = 一次模型调用 + 整批工具）。外层 `while`（循环）框也在 Trace 内，所以 follow-up 续跑不换 Trace；只有产品层重试、溢出恢复再调一次 `runAgentLoop`，才会另开新 Trace。
- **蓝色：内核自己做。** 判断 `stopReason`（停止原因）、写上下文、调度工具、算内外层循环条件——这些是循环必须知道的控制流。
- **橙色：等外部钩子返回。** 内核 `await` 外部注入的函数，返回值直接改变这一轮怎么走：换上下文、换模型、审核、决定去留，都是外部做决策。
- **绿色：只发事件通知。** `emit` 逐个通知订阅者，不改变循环走向；图上每条绿色横条、每句绿色文字都是一次或一组事件。
- **红色：失败出口。** `error`（请求失败）/ `aborted`（收到中断信号） **直接退出循环** （图上标作「硬退出」，红卡 A）——不执行工具、不取队列，立刻 `return`；`length` 且带工具调用则整批失败（红卡 B）。

一圈的顺序可以记成一句话： **①问外部要不要换上下文和模型 → ②把排队消息写进上下文 → ③请求前最后一次修改 → ④流式拿回答 → ⑤看 `stopReason` → ⑥有工具调用就执行并回填 → ⑦外部决定本轮去留 → ⑧轮末再取插话，决定内层是否再转** ；内层停稳后，外层看 follow-up 与显式续跑标记，都没有就发 `agent_end`。事件跟着步骤走：`turn_start` 在 ① 之后、`turn_end` 在 ⑦ 之后，`agent_end` 在 Trace 框底部。

### 核心机制详解

全流程讲的是「先发生什么、后发生什么」。下面按图上的位置把关键设计逐个拆开：先用两个紫框把 Trace 与 Turn 说清，再顺着 ④⑤⑥ 讲停止原因、截断保护、失败分类，最后讲两条队列、钩子时机和绿色事件条。每个机制开头都配一张从全流程图上摘出来的 **简化局部图** ，先看图抓重点，再看文字。

#### Trace 与 Turn

![Trace 与 Turn：图上两个紫框，代码里没有这两个类](../Typora-Images/external/640-17979899573956.svg+xml)

**图上看哪里** ：最外层紫色实线框是 Trace，从启动条上的 `agent_start` 一直到框底的 `agent_end`；内层紫色虚线框是 Turn，从 `turn_start` 绿条包到 `turn_end` 绿条，正好是 ②–⑦ 这六步。

**为什么代码里搜不到 Trace / Turn 类** ：它们是按事件边界划出来的逻辑单位，不是数据结构：

- **Trace（一次完整运行）** = 一次 `runAgentLoop`（发起运行）调用，由 `Agent.runWithLifecycle`（运行生命周期包装）包住；第一个事件是 `agent_start`，最后一个事件是 `agent_end`。续跑入口 `runAgentLoopContinue`（不带新消息继续运行）同样以 `agent_start` → `turn_start` 开局。
- **Turn（一轮）** = 内层 `while` 转一圈 = 一次模型调用 + 它触发的整批工具；第一个事件是 `turn_start`，最后一个事件是 `turn_end`。`types.ts` 的注释写得很直白：a turn is one assistant response + any tool calls/results（一轮 = 一次助手回答 + 它引发的工具调用与结果）。

**图上三个容易看错的地方** ：

- 第 1 圈的 `turn_start` 在启动条上发（`runAgentLoop` 里 `agent_start` 之后紧跟着就发）；① `prepareNextTurn` 只在第 2 圈起才调，之后每圈在 ① 之后发 `turn_start`。
- 外层 `while` 框在 Trace 框内：follow-up 续跑、`explicitContinuation`（显式续跑标记）续跑都还在同一个 Trace 里，不会再发 `agent_start`；所以一个 Trace 可以包含多个 Turn。
- 硬退出也守边界：红卡 A 里 `error` / `aborted` 已经发过本圈的 `turn_start`，退出前必须补发 `turn_end`，再发 `agent_end`。

对照图 02 的四层嵌套：一个 Trace 含多个 Turn，每个 Turn 只有一次模型调用；Turn 里再套 Message 与 ToolExecution 的边界事件。

#### stopReason：循环唯一的信号灯

![stopReason：循环唯一的信号灯](../Typora-Images/external/640-17979899634118.svg+xml)

**真实场景** ：模型每轮返回的 `AssistantMessage`（助手消息）都带一个 `stopReason`（停止原因），循环靠它决定继续还是退出。

**难点** ：模型不会说「我要停了」。它只是 token（词元）预测器，不知道自己任务做完了没有。`stopReason` 的值来自两个地方——模型 API（模型接口）真正返回的只有三种，另外两种是框架流式层在异常时兜底注入的：

| stopReason | 含义 | 谁给的 |
| --- | --- | --- |
| `toolUse`（要用工具） | 模型输出了工具调用 | 模型 API |
| `stop`（正常结束） | 正常生成结束，没有工具调用 | 模型 API |
| `length`（达到上限） | 达到输出上限被截断 | 模型 API |
| `error`（调用出错） | 调用异常（网络断、API 报错） | 流式层 catch 块注入 |
| `aborted`（中断） | 收到中断信号（`AbortSignal` 触发：用户按停止、超时取消、外层调 `abort()`） | 流式层 catch 块注入 |

**图上的走向** ：⑤ 只认 `stopReason` 做分支；真正推动下一轮的条件是「`toolCalls`（工具调用列表）非空，且这批工具没有全部 `terminate`（终止）」——是 `every`（每一个都满足）不是 `some`（存在一个满足），\<font color="red"> **只要有一个工具还在正常工作就不停** \</font>。对应到图上的三条路：

- `stop` / `length` 且没有工具调用 → 不执行工具，沿左侧箭头绕过 ⑥ 进入 ⑦ `finishTurn` 判断去留；
- `error` / `aborted` → 红卡 A 硬退出：`finishTurn` → `turn_end` → `agent_end`，不执行工具、不看队列；
- 有工具调用 → 进入 ⑥ 执行（`length` 例外，见下一节）。

#### 截断保护：半截参数不执行

![截断保护：length 且带 toolCall，整批不执行](../Typora-Images/external/640-179798996699510.svg+xml)

**真实场景** ：工具参数写到一半，输出被 token（词元）上限截断。

**难点** ：流式解析器可能拼出一个语法合法、内容却不完整的参数，看「能不能解析」会误判；一旦执行，就是拿半截路径去写文件。

**图上的走向** ：⑤ 只看整条回答的 `stopReason === "length"`，整批工具调用走红卡 B 的 `failToolCallsFromTruncatedMessage`（截断消息的工具调用整批失败）： **不执行** ，每个调用仍按顺序拿到自己的事件——`tool_execution_start`（工具开始）→ `tool_execution_end`（工具结束，`isError` 为真）→ `toolResult` 的 `message_start`、`message_end`，然后照常进入 ⑦；不跑 `beforeToolCall` / `afterToolCall` 钩子，也不会发 `tool_execution_update`（工具进度）。模型下一轮看到错误结果，重发完整参数。

这条是内核硬规则，业务不可关闭。

#### 失败的处理：崩之前错误交给谁

![失败分类：工具失败写回结果，请求失败或中断直接退出循环](../Typora-Images/external/640-179798997057012.svg+xml)

**真实场景** （两类失败各一个，正好对应图上两条泳道）：

- **工具失败** ：模型调用 `bash` 跑统计脚本，脚本因为路径写错以退出码 1 结束。工具正常执行完了，只是结果不如意——\<font color="red">这是工具层面的失败，模型下一轮需要知道\</font>。
- **请求失败 / 中断** ：模型请求刚发出去，网络断了、服务端返回 500，或者用户按了 Esc 点了停止。这一轮 **连模型回答都没拿到** ，没有产出任何可用的内容。

**难点** ：两类失败在日志里都显示为「出错了」，但内核要回答的是两个不同的问题——\<font color="red"> **这条错误该给谁看？下一步该由谁决定？** \</font>

- **工具失败 → 给模型看。** 命令写错、文件不存在、审核没通过，这些模型下一轮自己能改：换个路径、换个参数、换条命令。内核只需把错误写成一条 `toolResult` 放进上下文；如果直接抛异常打断循环，模型就失去了自我修正的机会。
- **请求失败 / 中断 → 给产品层看。** 重试、降级到备用模型、转人工，这些是产品策略，内核不替产品做决定。而且这一轮根本没有模型回答，也谈不上「哪个工具失败了」。若硬写成 `toolResult` 交回模型，模型会以为只是某次工具调用不顺利，于是再发一次请求——用户明明按了停止，循环却又跑了一轮。

**Pi 怎么做** ：两条路，一条写回结果，一条直接退出：

| 对比项 | 工具失败 | 请求失败 / 中断 |
| --- | --- | --- |
| 图上位置 | ⑥ 执行工具批次内 | ⑤ 看 `stopReason` |
| 触发条件 | 缺工具、参数校验失败、`beforeToolCall` 审核拦截、`tool.execute` 抛错 | `stopReason` 为 `error`（请求失败）或 `aborted`（收到中断信号） |
| 内核处理 | 写成 `isError`（出错）的 `toolResult` 写进上下文，循环继续下一轮 | 直接退出循环（红卡 A 的「硬退出」）：`finishTurn` → `turn_end` → `agent_end` → `return`，不执行工具、不看队列 |
| 错误给谁看 | 模型 | 产品层（`agent_end` 之后读 `errorMessage`） |
| 下一步谁决定 | 模型（下一轮自己换方案） | 产品层（重试 / 降级 / 转人工） |

一句话记： **模型该知道的错误 → 写进结果，循环继续；产品该决定的错误 → 退出循环，外层接手。**

#### 两条队列：steering 与 follow-up

![两条队列：steering 插话 与 follow-up 追加](../Typora-Images/external/640-179798997462014.svg+xml)

**真实场景** ：模型工作中用户补一句「也检查一下测试文件」；模型停下后系统追加「顺便跑个测试」。

**难点** ：两种话的时机不同——前者要插队，后者要等当前任务停稳。直接改 `messages`（消息数组）还会在工具执行到一半时插进消息，打断 `toolCall`（工具调用）与 `toolResult`（工具结果）的配对。

**Pi 怎么做** ：两条队列，由循环在固定取水口取。图上能看到三个取水口：启动条先查一次、① 里轮初补查、⑧ 里轮末再取（都是 steering）；外层 A 取 follow-up。

| 维度 | steering（插话） | follow-up（追加） |
| --- | --- | --- |
| 图上位置 | 启动条先查一次；① 轮初补查（`pendingMessages` 为空才查）；⑧ 轮末再取 | 外层 A：内层循环全部退出后 |
| 检查时机 | 轮初补查一次 + 轮末再取一次 | 内层循环全部结束后 |
| 语义 | 紧急插队 | 排队等叫号 |
| 典型场景 | 运行中批注、坐席接管 | 结束后追加要求 |

打个比方：steering 是开会时有人递进来一张纸条「紧急，先看这个」；follow-up 是开完会翻信箱「不急，但要处理」。

![steering 与 follow-up 在什么时候被取走](../Typora-Images/external/640-179798997833216.svg+xml)

#### 7个钩子：确保外层可扩展

![钩子时机：七个钩子固定在约定时刻](../Typora-Images/external/640-179798998234618.svg+xml)

**真实场景** ：压缩、投影对齐、权限审核、业务验收都要改或要看「这一轮」。

**要解决的问题** ：这些动作如果随便在什么时候做，会互相打架——压缩不能在模型输出到一半时改上下文；会话投影必须在请求发出前最后一次对齐，否则发出去的不是最终值；审核必须在工具执行前；业务验收必须在 `turn_end` 之前、循环决定去留时。

**Pi 怎么做** ：给每个动作一个固定时刻，时机由内核写死，外部只填「做什么」。图上的橙框就是七个时刻：`prepareNextTurn` 只在两轮之间（①）；`prepareRequest` 是本次请求最后一次修改（③）；`transformContext`、`convertToLlm`、`streamFn` 在发请求的链路里（④）；`beforeToolCall` 在工具执行前、`afterToolCall` 在结果回填前（⑥）；`finishTurn` 在 `turn_end` 之前（⑦）。这正是模板方法模式的作用——顺序留在内核，步骤交给策略，新增行为挂到既有步骤上，不改 `runLoop`。

#### 事件通知：只通知不决策

![事件通知：10 个事件，只通知不决策](../Typora-Images/external/640-179798998619520.svg+xml)

**图上看哪里** ：启动条、① 末尾、②、④、⑥、⑦ 后、⑧、Trace 框底部都有绿色事件文字或绿色横条；右栏「事件通知（10 个）」按四层边界列全。

**关键点一：十个事件与四层边界一一对应。**

| 边界 | 事件 | 中文注释 |
| --- | --- | --- |
| Trace（一次运行） | `agent_start` / `agent_end` | 运行开始 / 运行结束（带全部新消息） |
| Turn（一轮） | `turn_start` / `turn_end` | 本轮开始 / 本轮结束（带助手消息与工具结果） |
| Message（消息） | `message_start` / `message_update` / `message_end` | 消息开始 / 流式分片（仅助手消息）/ 消息定稿 |
| ToolExecution（一次工具执行） | `tool_execution_start` / `tool_execution_update` / `tool_execution_end` | 工具开始 / 工具进度 / 工具结束（带是否出错与耗时） |

**关键点二：每个位置发什么。**

- 启动条：`agent_start` → `turn_start` → 初始消息逐条 `message_start`、`message_end`；
- ②：排队消息逐条 `message_start`、`message_end`（`declareToolChanges` 声明工具增减补的工具变更系统消息也走这里）；
- ④：`message_start`（流开始）→ 多次 `message_update`（text 文本 / thinking 思考 / toolcall 工具调用的 start·delta·end 共 9 种分片）→ `message_end`（done 完成 / error 出错时定稿）；
- ⑥：每个调用先发 `tool_execution_start`（准备之前就发）→ 0 到多次 `tool_execution_update` → `tool_execution_end`（带 `durationMs` 耗时）→ 再发 `toolResult` 的 `message_start`、`message_end`；
- ⑦ 之后：`turn_end`；退出外层后：`agent_end`。

**关键点三：三条容易漏的规则。**

- `turn_start` 与 `turn_end` 必须成对：红卡 A 硬退出也补发 `turn_end`，再发 `agent_end`。
- 并行执行时，`tool_execution_end` 按工具完成顺序发，`toolResult` 消息仍按调用原序发；串行时每个调用走完「开始 → 进度 → 结束 → 结果消息」再轮到下一个。
- 流式层没发 start 就直接结束时，补发 `message_start` 再发 `message_end`；钩子或流抛异常逃出循环时，由 `Agent.handleRunFailure`（运行失败兜底）补发 `message_start`、`message_end`、`turn_end`、`agent_end`。

**为什么只通知** ：`emit` 逐个 `await`（等待）监听器，监听器不改变循环走向；订阅者按粒度消费——界面只订 `message_update` 刷新流式文字，审计只订 `tool_execution_end` 记耗时，测试只等 `agent_end`。

### 具体代码实现分析

> 这部分仅作为了解即可，可以不用看。

概念和机制讲完，最后回到源码。下面这段是 `runLoop`（循环骨架函数）的控制结构骨架（省略类型标注和配置合并），对照上面的全流程图读：每个注释对应图上的一个时刻，重点看两个问题——外层 `while (true)`（无限循环）在什么条件下退出，内层 `while` 的两个条件分别来自哪里。

```java
// packages/agent/src/agent-loop.ts:172-330（节选）
while (true) {                                              // 外层：follow-up / 显式续跑
  let hasMoreToolCalls = true;
  while (hasMoreToolCalls || pendingMessages.length > 0) {  // 内层：工具结果 / steering
    if (lastCompletedTurn) {
      const snapshot = await config.prepareNextTurn?.(lastCompletedTurn);   // 可换 context / model
      if (pendingMessages.length === 0) pendingMessages = (await config.getSteeringMessages?.()) || [];
      await emit({ type: "turn_start" });
    }
    // 写入排队消息 → prepareRequest → streamAssistantResponse
    if (message.stopReason === "error" || message.stopReason === "aborted") {
      await config.finishTurn?.(...); await emit({ type: "turn_end", ... }); await emit({ type: "agent_end", ... }); return;
    }
    const toolCalls = message.content.filter((c) => c.type === "toolCall");
    if (toolCalls.length > 0) {
      const batch = message.stopReason === "length"
        ? await failToolCallsFromTruncatedMessage(toolCalls, emit)          // 整批不执行
        : await executeToolCalls(currentContext, message, config, signal, emit);
      hasMoreToolCalls = !batch.terminate;                                  // 每个结果都 terminate 才停
    }
    const decision = await config.finishTurn?.(lastCompletedTurn, signal);  // end / continue / undefined
    await emit({ type: "turn_end", message, toolResults });
    if (decision?.action === "end") { await emit({ type: "agent_end", ... }); return; }
    explicitContinuation = decision?.action === "continue";
    pendingMessages = (await config.getSteeringMessages?.()) || [];
    if (hasMoreToolCalls || pendingMessages.length > 0) explicitContinuation = false;  // 已被自然满足，不额外请求
  }
  const followUps = (await config.getFollowUpMessages?.()) || [];
  if (followUps.length > 0) { explicitContinuation = false; pendingMessages = followUps; continue; }
  if (explicitContinuation) { explicitContinuation = false; continue; }
  break;
}
```

> 源码：`packages/agent/src/agent-loop.ts:172-330`

把这段代码按「内核 / 外层」拆开看，分工一目了然：

| 流程环节 | 内核 `pi-agent-core`（循环内核）做了什么 | 外层 `pi-coding-agent`（编码智能体产品层）扩展了什么 |
| --- | --- | --- |
| 上一轮结束后 | 在轮初调 `prepareNextTurn`（准备下一轮），用返回值替换 context（上下文）/ model（模型）/ thinkingLevel（思考档位）；补查 steering | 返回压缩后的上下文、切换模型、刷新提示词与工具声明 |
| 请求前 | 调 `prepareRequest`（准备请求），作为本次请求最后一次修改 | 对齐会话投影、确定虚拟模型路由 |
| 接收回答 | `transformContext`（转换上下文）→ `convertToLlm`（转模型消息）→ `normalizeContext`（归一化上下文）→ `streamFn`（调模型）；流式分片用 `partial`（部分快照）原位替换；`convertToLlm` 默认实现滤掉内部消息 | 提供压缩的 `transformContext`；注入具体的 `streamFn`（模型协议在适配器层，见第 2 课） |
| 检查回答 | `error` / `aborted` 硬退出；`length` 且有工具调用整批失败；其余找 `toolCall`（工具调用块） | 不可覆盖，内核硬规则 |
| 执行工具 | 默认并行、任一工具声明 `sequential`（串行）则整批串行；先逐个查找、校验、过审再执行；结果按调用原序写回；每个结果都 `terminate`（终止）才停 | `beforeToolCall` 审核、`afterToolCall` 后处理；工具实现本身 |
| 决定去留 | 发 `turn_end`；调 `finishTurn`（本轮收尾），按 `end`（结束）/ `continue`（继续）/ `undefined`（不干预）决定立刻结束或再走一轮；已被自然满足就清掉 `explicitContinuation`（显式续跑标记） | 用 `finishTurn` 做业务验收、预算上限，返回 `end / continue` |
| 队列与退出 | 内层 `while` 看 `hasMoreToolCalls`（还有工具调用）/ `pendingMessages`（排队消息）；外层 `while` 看 `followUps`（追加消息）/ `explicitContinuation`；发 `agent_end` | 提供 `getSteeringMessages` / `getFollowUpMessages` 的队列内容 |

对照最初的「最简循环」：内核保留的只有内层循环、`stopReason` 判断、工具执行和 `turn_end`；steering 只是给内层条件多加了一个 `pendingMessages`，follow-up 是套在外面的第二个 `while`，七个钩子是每轮前后留出的固定位置。\<font color="red"> **内核是通用法则，叠加是产品选择** \</font>——做简单 Agent 时，外层循环和钩子都可以不要。

## 这样设计得到了什么，代价是什么

一句话总结：这套设计把「每加一个业务策略就改一次循环、循环随业务线 fork（分叉）成 N 份」的乘法，拆成了「内核骨架只写一次 + 每个策略各挂一个钩子」的加法； **代价是调用链跨内核与产品两层、钩子顺序成了不能随便动的契约，而且内核只给位置、不给业务兜底** 。

### 得到了什么

**收益一：循环骨架只写一次，新增业务行为不改内核。**

- **依据** ：`runLoop` 的七个时刻里没有任何「压缩」「权限」「验收」的业务概念，只有七个钩子位；压缩、投影对齐、审核、验收分别由 `pi-coding-agent` 注入的钩子实现。
- **直接结果** ：新增一种业务策略，只需实现对应钩子，循环、工具调度、队列一行不改。若用 `if`（条件分支）写法，各类情况各写一段塞进 `while`，每加一个策略都要改内核；而且「压缩」和「插话」都改 `messages`（消息数组）时，先后顺序只能靠读代码猜。

**收益二：失败分类是内核硬规则，所有工具、所有产品一致生效。**

- **依据** ：`stopReason === "length"` 且有工具调用时走 `failToolCallsFromTruncatedMessage`，整批不执行；`error` / `aborted` 直接 `finishTurn` → `turn_end` → `agent_end` 返回，不执行工具、不看队列；缺工具、校验失败、审核拦截、执行抛错都写成 `toolResult`。
- **直接结果** ：截断保护与中断语义只需在内核实现一次，业务不可关闭，也不会漏。若每条业务线自己写循环，每个循环都要重新实现这三条判断，漏一处就是半截参数被执行，或者用户按了中断又被自动请求一次。

**收益三：终止条件可以按业务编程。**

- **依据** ：`finishTurn` 返回 `end / continue / undefined`；`terminate`（终止标记）控制一批工具之后是否继续，工具结果每个都 `terminate` 才停。
- **直接结果** ：「报告里必须写数据口径」「预算用完必须停」这类条件可以写成一个 `finishTurn` 策略；常规循环只会用「没有工具调用」判断结束，要表达业务验收只能改循环本身。

**收益四：中途干预有固定入口，不破坏消息配对。**

- **依据** ：steering 与 follow-up 两条队列，在启动时、轮初补查、轮末再取，由循环写入 `messages`，业务不直接改数组。
- **直接结果** ：运行中批注、坐席接管走 steering，结束后追加要求走 follow-up，`toolCall`（工具调用）与 `toolResult`（工具结果）始终成对；对比在外部直接 `messages.push(...)`，很容易在工具执行到一半时插进一条消息，把配对关系打乱。

**收益五：事件边界统一，上层按粒度消费。**

- **依据** ：Trace / Turn / Message / ToolExecution 四层边界由 `types.ts`（类型定义）与 `agent-loop.ts`（循环实现）定义，对应 `agent_start / agent_end`、`turn_start / turn_end`、`message_*`（消息类事件）、`tool_execution_*`（工具执行类事件）。
- **直接结果** ：界面只订 `message_update` 刷新流式文字，审计只订 `tool_execution_end` 记耗时，测试只等 `agent_end`；换一个产品不用重写一套事件顺序判断。

### 代价是什么

代价不是一句「多一层抽象」，每一条都有具体的触发场景：

- **排错要跨两层看** ：同一个行为可能由内核步骤和产品钩子共同决定。比如「下一轮为什么又发了一次请求」，要同时看内层 `hasMoreToolCalls` / `pendingMessages`、外层 `followUps` / `explicitContinuation` 和 `finishTurn` 的返回值。比起十几行的单层循环，定位问题需要同时读 `pi-agent-core` 与 `pi-coding-agent` 两层代码。
- **\<font color="red">钩子调用顺序本身是契约\</font>** ：七个钩子的调用时机写死在骨架里——`prepareNextTurn` 只在两轮之间调，不在模型输出时调；`prepareRequest` 是本次请求最后一次修改；`finishTurn` 在 `turn_end` 之前。平台升级一旦调整顺序或时机，业务策略行为会跟着变，\<font color="red">必须版本化、变更通告并补回归用例，否则升级即事故\</font>。
- **用 `finishTurn` 做验收要防死循环** ：无条件返回 `continue` 会把一次任务拖成无限请求；缓解手段是叠加次数、token（词元）、金额三重上限兜底，上限之外还得有强制结束并标记原因的路径。
- **插话不打断已启动的工具** ：steering 只在启动时、轮初和轮末被取，模型正在执行的工具批次不会因为一句插话停下来。企业若要求「立刻停手」，只能靠 `abort`（中断）加幂等/补偿，不能指望队列即时生效。
- **继续条件分散在四处** ：内层两个条件（`hasMoreToolCalls`、`pendingMessages`）、外层两个条件（`followUps`、`explicitContinuation`），再加一条「已被自然满足就清掉显式续跑标记」的规则。读代码时容易漏看，自己扩展循环条件时也容易写出多打一次模型请求的 `bug`（缺陷）。

### 什么时候这套设计划算

- **单一产品、一套固定流程、不接多业务线** ：十几行的常规循环就够，两层循环 + 七个钩子 + 两条队列只付代价、不拿收益。
- **满足任一条件就值得** ：循环要被多条业务线共用；业务有预算、合规验收等自定义终止条件；需要运行中插话或结束后追加；需要截断与中断语义对所有工具统一生效；需要上层按粒度订阅事件。
- **一句话判断** ：只有一个业务、一套终止条件、从不中途干预，就不需要把循环做成平台资产；只要「终止条件、预算、验收、干预」里有一项要由业务决定，就该把它们挂到固定位置上。

## 企业级架构参考价值

### 边界：哪些不能照搬

- **钩子调用顺序本身是契约** 。 平台升级若改变调用顺序或时机，业务策略行为会跟着变；需要版本化、变更通告与回归用例。
- **用 `finishTurn` 做验收要防死循环。** 无条件返回 `continue` 会把一次任务拖成无限请求，必须叠加次数、token（词元）、金额三重上限兜底。
- **内核小不等于运行时小。** 多租户、SLA（服务等级协议）、持久化、可观测这些企业能力不能因此缺位，它们属于运行时外围，不要塞回循环。
- **插话不打断已启动的工具。** 企业若要求「立刻停手」，要用 `abort`（中断）加幂等/补偿，而不是指望队列即时生效。
- **不是所有钩子和事件都要实现，更不是都要对业务开放。** 七个钩子、两条队列、十个事件是 Pi 给产品层的全部可扩展位，不是企业平台第一版的交付清单；哪些是建议基线、哪些按业务判断、哪些留在平台，下面逐节拆开。

### 企业 Agent 运行时参考架构

核心在于结合业务需求的取舍， **要判断出哪些是必须的，哪些是可以不要的** ：

- **中间三档** ：蓝色「必备内核」建议实现，且业务不可改；绿色「建议基线」默认装上，由平台统一实现；橙色「按业务判断」按需实现，业务没有这个场景就不做、不开放。
- **右侧四级** ：默认开放、申请开放、平台保留、按产品形态开放；开放的是申请过的策略位，模型接入（`streamFn`）与出域闸门（`convertToLlm`）留在平台。
- **底部横切** ：超时与取消用 `AbortSignal`（中断信号）穿透模型请求、工具执行与审核等待；模型网关、工具网关、会话存储、审计与可观测是平台依赖，不塞进循环。
![企业 Agent 运行时：内核必备，钩子与事件按需](../Typora-Images/external/640-179799001984422.svg+xml)

方才也建立了Agent学习交流群，有需要的伙伴后台踢我加入。

收录于零基础Agent开发系列教程

# Java 最小 Agent Loop 示例

配合 study-notes 里《AgentLoop学会了，开发智能体真的不难》食用。单文件、无第三方依赖，JDK 17+ 即可。

```Java
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 最小可运行的 Agent Loop 示例（单文件，无第三方依赖，JDK 17+）。
 *
 * 核心就一件事，循环三步：
 *   1. 把对话历史 + 工具清单发给模型；
 *   2. 模型要么直接回答（结束），要么要求调用工具；
 *   3. 程序执行工具，把结果塞回对话历史，回到第 1 步。
 *
 * 这里的模型是 MockModel（假模型，按剧本决策），所以不需要 API Key 就能跑。
 * 真实项目里把 MockModel 换成调大模型 API 的实现即可，循环本身不用改。
 *
 * 运行：javac -encoding UTF-8 AgentLoopDemo.java && java AgentLoopDemo
 */
public class AgentLoopDemo {

    // ---------- 数据结构 ----------

    /** 一条对话消息。role 取值：user / assistant / tool */
    record Message(String role, String content) {}

    /** 模型要求调用的一次工具：工具名 + 参数 */
    record ToolCall(String name, Map<String, String> args) {}

    /** 模型一次回复：要么有最终文本，要么有一批工具调用（二选一） */
    record ModelResponse(String text, List<ToolCall> toolCalls) {
        static ModelResponse answer(String text) {
            return new ModelResponse(text, List.of());
        }
        static ModelResponse callTools(ToolCall... calls) {
            return new ModelResponse(null, List.of(calls));
        }
        boolean wantsTool() {
            return !toolCalls.isEmpty();
        }
    }

    // ---------- 两个可替换的接口 ----------

    /** 模型：看对话历史和工具清单，决定下一步。真实项目里这里调大模型 API。 */
    interface ChatModel {
        ModelResponse chat(List<Message> messages, List<Tool> tools);
    }

    /** 工具：就是你平时写的 Service 方法，只是多了一份给模型看的说明书。 */
    interface Tool {
        String name();
        String description(); // 模型靠这句描述决定要不要用这个工具
        String execute(Map<String, String> args);
    }

    // ---------- Agent Loop 本体（全文最核心的二十几行） ----------

    static class AgentLoop {
        private static final int MAX_TURNS = 10; // 安全阀：防止模型无限循环调工具

        private final ChatModel model;
        private final Map<String, Tool> tools;

        AgentLoop(ChatModel model, List<Tool> tools) {
            this.model = model;
            this.tools = new java.util.HashMap<>();
            for (Tool tool : tools) {
                this.tools.put(tool.name(), tool);
            }
        }

        String run(String userInput) {
            List<Message> messages = new ArrayList<>();
            messages.add(new Message("user", userInput));

            for (int turn = 1; turn <= MAX_TURNS; turn++) {
                // 第 1 步：问模型
                ModelResponse response = model.chat(messages, List.copyOf(tools.values()));

                // 第 2 步：模型没要求用工具 => 任务完成，这就是停止条件
                if (!response.wantsTool()) {
                    System.out.println("  [第" + turn + "轮] 模型直接回答，循环结束");
                    return response.text();
                }

                // 第 3 步：执行模型要求的工具，结果塞回历史，再问模型
                for (ToolCall call : response.toolCalls()) {
                    System.out.println("  [第" + turn + "轮] 模型要求调用工具: "
                            + call.name() + call.args());
                    String result;
                    try {
                        Tool tool = tools.get(call.name());
                        if (tool == null) {
                            throw new IllegalArgumentException("没有这个工具: " + call.name());
                        }
                        result = tool.execute(call.args());
                    } catch (Exception e) {
                        // 文章里的关键原则：工具执行失败是"模型该知道的错误"，
                        // 把错误写进结果喂回去，让模型自己决定重试还是换方法，
                        // 而不是让整个程序崩掉。
                        result = "工具执行失败: " + e.getMessage();
                    }
                    System.out.println("           工具结果: " + result);
                    messages.add(new Message("tool", call.name() + " -> " + result));
                }
            }
            return "达到最大轮数 " + MAX_TURNS + "，强制结束（防止无限循环）";
        }
    }

    // ---------- 两个示例工具 ----------

    static class WeatherTool implements Tool {
        public String name() { return "get_weather"; }
        public String description() { return "查询某个城市今天的天气，参数 city"; }
        public String execute(Map<String, String> args) {
            // 真实项目里这里调天气 API，这里写死假数据
            return switch (args.getOrDefault("city", "")) {
                case "西安" -> "西安今天多云转晴，-3~6°C";
                case "北京" -> "北京今天晴，-5~2°C";
                default -> throw new IllegalArgumentException(
                        "查不到城市「" + args.get("city") + "」的天气");
            };
        }
    }

    static class CalculatorTool implements Tool {
        public String name() { return "calculate"; }
        public String description() { return "做加减乘除，参数 a、op（+ - * /）、b"; }
        public String execute(Map<String, String> args) {
            double a = Double.parseDouble(args.get("a"));
            double b = Double.parseDouble(args.get("b"));
            double r = switch (args.get("op")) {
                case "+" -> a + b;
                case "-" -> a - b;
                case "*" -> a * b;
                case "/" -> {
                    if (b == 0) throw new ArithmeticException("除数不能为 0");
                    yield a / b;
                }
                default -> throw new IllegalArgumentException("不支持的运算符: " + args.get("op"));
            };
            return a + " " + args.get("op") + " " + b + " = " + r;
        }
    }

    // ---------- 假模型：按剧本"决策"，模拟真实大模型的行为 ----------

    static class MockModel implements ChatModel {
        public ModelResponse chat(List<Message> messages, List<Tool> tools) {
            String userInput = messages.get(0).content();
            List<String> toolResults = messages.stream()
                    .filter(m -> m.role().equals("tool"))
                    .map(Message::content)
                    .toList();

            // 还没有任何工具结果 => 先调工具（真实模型是自己判断的，这里按关键词演）
            if (toolResults.isEmpty()) {
                if (userInput.contains("火星")) {
                    return ModelResponse.callTools(
                            new ToolCall("get_weather", Map.of("city", "火星")));
                }
                // 一次要求两个工具，演示并行工具调用
                return ModelResponse.callTools(
                        new ToolCall("get_weather", Map.of("city", "西安")),
                        new ToolCall("calculate", Map.of("a", "6", "op", "-", "b", "-3")));
            }

            // 已经拿到工具结果 => 汇总成最终回答（包括工具失败的情况）
            String joined = String.join("；", toolResults);
            if (joined.contains("失败")) {
                return ModelResponse.answer("抱歉，这个我查不到。工具返回：" + joined);
            }
            return ModelResponse.answer("查好了：" + joined);
        }
    }

    // ---------- 入口：跑两个演示 ----------

    public static void main(String[] args) {
        AgentLoop agent = new AgentLoop(new MockModel(),
                List.of(new WeatherTool(), new CalculatorTool()));

        System.out.println("演示一：正常调工具（一次调两个）");
        System.out.println("用户: 西安今天天气怎么样？顺便算一下 6 减 -3 等于多少");
        System.out.println("智能体: " + agent.run("西安今天天气怎么样？顺便算一下 6 减 -3 等于多少"));

        System.out.println();
        System.out.println("演示二：工具失败，错误喂回模型处理");
        System.out.println("用户: 火星今天天气怎么样？");
        System.out.println("智能体: " + agent.run("火星今天天气怎么样？"));
    }
}
```

## 怎么跑

```bash
javac -encoding UTF-8 AgentLoopDemo.java
java AgentLoopDemo
```

不需要 API Key：里面的模型是 `MockModel`（假模型，按关键词演决策过程），目的是让你先看清循环本身怎么转。预期输出大致是：

```
演示一：正常调工具（一次调两个）
用户: 西安今天天气怎么样？顺便算一下 6 减 -3 等于多少
  [第1轮] 模型要求调用工具: get_weather{city=西安}
           工具结果: 西安今天多云转晴，-3~6°C
  [第1轮] 模型要求调用工具: calculate{a=6, op=-, b=-3}
           工具结果: 6.0 - -3.0 = 9.0
  [第2轮] 模型直接回答，循环结束
智能体: 查好了：get_weather -> 西安今天多云转晴，-3~6°C；calculate -> 6.0 - -3.0 = 9.0

演示二：工具失败，错误喂回模型处理
...
智能体: 抱歉，这个我查不到。工具返回：get_weather -> 工具执行失败: 查不到城市「火星」的天气
```

## 文章概念和代码的对应关系

| 文章里的概念                   | 代码里在哪                                                   |
| ------------------------------ | ------------------------------------------------------------ |
| Agent Loop 循环骨架            | `AgentLoop.run()` 的 for 循环，就是问模型 → 执行工具 → 结果喂回去 |
| 停止条件（模型不再要求工具）   | `if (!response.wantsTool()) return ...`                      |
| 工具 = 带说明书的函数          | `Tool` 接口：`name()` + `description()` 给模型看，`execute()` 是你写的业务逻辑 |
| 模型决定调哪个工具、传什么参数 | `ChatModel.chat()` 返回的 `ToolCall`（工具名 + 参数 Map）    |
| 工具错误喂回模型、不要崩程序   | `run()` 里的 try/catch：异常转成「工具执行失败: ...」塞回消息历史 |
| 防止无限循环                   | `MAX_TURNS = 10` 安全阀                                      |
| Turn / Trace                   | 一轮 for 循环是一个 Turn；一次 `run()` 全过程是一个 Trace    |

## 怎么换成真实大模型

循环不用改，只换 `MockModel` 一个类：

1. 实现 `ChatModel` 接口，`chat()` 里用 `java.net.http.HttpClient` 调大模型 API（如 DeepSeek、通义千问、OpenAI 兼容接口）；
2. 把 `messages` 转成 API 要的 JSON，把每个 `Tool` 的 `name/description` 和参数说明转成 API 的 tools 字段（这一步真实模型才知道有哪些工具可用、参数长什么样）；
3. 解析 API 返回：如果含 tool_calls，就组装成 `ModelResponse.callTools(...)`；否则把文本组装成 `ModelResponse.answer(...)`。

换完之后，模型会自己根据用户问题决定调不调工具、调哪个、参数填什么——这正是 Agent 和普通 Workflow 的区别。

## 可以自己改着玩的三个练习

1. 加一个新工具（比如 `get_time` 查当前时间），在 `MockModel` 里加一条关键词规则，看循环不用改就能用上新工具；
2. 把演示一改成需要两轮工具的任务：先查天气拿到温度，再用计算器算温差（MockModel 第二轮再返回一个 ToolCall）；
3. 故意让 `MockModel` 永远返回工具调用，看 `MAX_TURNS` 怎么兜底。