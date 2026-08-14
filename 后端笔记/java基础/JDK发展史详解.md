# JDK发展史详解（重构补全版）

> 本文基于原《JDK发展史详解》进行重构、纠错和补全。
>
> 重构原则：保留原文的“按版本讲发展”的主线，同时补充 **JVM、GC、语言特性、模块化、LTS、发布节奏、现代并发、AOT** 等长期演进主线。
>
> 版本范围：**1991 Green/Oak → JDK 26（2026）**。
>
> 对 JDK 9 之后的版本，重点依据 Oracle Java SE/JDK 官方资料核对；Preview、Incubator、Deprecated、Removed 等状态单独说明，避免把试验性功能当成正式特性。

---

# 一、先理解 Java、JDK、JRE、JVM

## 1. JVM

JVM（Java Virtual Machine）是 Java 字节码的运行环境。

典型流程：

```text
Hello.java
    ↓ javac
Hello.class
    ↓ JVM
解释执行 / JIT 编译
    ↓
机器码
```

Java 的跨平台能力来自：

```text
Java 源代码
    ↓
统一字节码
    ↓
不同平台上的 JVM
    ↓
Windows / Linux / macOS / ARM ...
```

所以 “Write Once, Run Anywhere” 的核心基础是：

> **统一字节码 + 不同平台的 JVM 实现。**

---

## 2. JRE

JRE（Java Runtime Environment）可以理解为：

```text
JVM
+
Java 核心类库
+
运行 Java 程序需要的运行时组件
```

它主要解决“运行 Java 程序”的问题。

---

## 3. JDK

JDK（Java Development Kit）是 Java 开发工具包。

可以粗略理解为：

```text
JDK
├── JVM
├── Java 类库
└── 开发工具
    ├── javac
    ├── java
    ├── javadoc
    ├── jdb
    ├── jcmd
    ├── jstack
    ├── jmap
    └── ...
```

所以：

> **JDK = 开发、运行、诊断 Java 应用的一整套平台工具。**

---

# 二、Java 的起源：Green → Oak → Java

## 1. 1991 年：Green Project

1991 年，Sun Microsystems 启动 Green Project。

最初目标并不是开发互联网语言，而是研究面向消费电子、嵌入式设备的通用软件技术。

James Gosling 等工程师参与了该项目。

最初考虑过 C++，但团队认为 C++ 在目标场景下过于复杂，因此开始设计新的语言。

---

## 2. Oak：Java 的前身

新语言最初叫：

> **Oak（橡树）**

Oak 的设计理念已经包含后来 Java 的很多核心思想：

- 面向对象
- 自动内存管理
- 跨平台
- 安全
- 网络环境适应性
- 尽量降低底层平台差异

---

## 3. HotJava 与互联网

随着互联网快速发展，Sun 发现 Oak 很适合网络环境。

HotJava 浏览器成为 Java 早期推广的重要载体。

Java 的发展方向由：

```text
嵌入式设备
    ↓
网络
    ↓
浏览器
    ↓
企业应用
    ↓
服务器
    ↓
云计算
    ↓
高并发服务
```

逐步变化。

---

# 三、1995 年：Java 正式诞生

1995 年，Oak 更名为：

> **Java**

Sun 在 SunWorld 会议上正式发布 Java，并宣传：

> **Write Once, Run Anywhere**

Java 从此开始成为独立的平台技术。

核心模型：

```text
Java
 ↓
javac
 ↓
.class 字节码
 ↓
JVM
 ↓
不同操作系统
```

---

# 四、JDK 1.0：Java 第一个正式时代

**发布时间：1996 年**

JDK 1.0 是 Java 第一个正式开发工具包。

主要能力：

- JVM
- AWT
- Applet
- 基础 Java 类库
- 基础开发工具

这一时期 Java 的定位主要是：

> **跨平台桌面应用 + Web 浏览器小程序。**

---

# 五、JDK 1.1：企业 Java 的基础开始形成

**发布时间：1997 年**

主要增加：

- JDBC
- RMI
- JavaBeans
- 内部类
- 反射相关能力
- 序列化
- 新事件模型

## JDBC

Java 开始拥有统一数据库访问能力：

```text
Java Application
       ↓
     JDBC
       ↓
MySQL / Oracle / DB2 / ...
```

JDBC 后来成为 Java 企业应用最重要的基础之一。

## RMI

RMI（Remote Method Invocation）支持 Java 对象远程调用，是 Java 早期分布式计算的重要技术。

---

# 六、JDK 1.2：Java 2 时代

**发布时间：1998 年 12 月**

这是 Java 早期的重要分水岭。

开始形成：

- J2SE
- J2EE
- J2ME

后来逐渐演变为：

- Java SE
- Java EE
- Java ME

## 1. Collections Framework

正式形成现代 Java 集合体系：

```text
Collection
├── List
├── Set
└── Queue

Map
```

这是今天 Java 业务代码最常用的基础类库之一。

## 2. JIT

JIT（Just-In-Time Compiler）开始成为 Java 性能体系的重要组成部分。

```text
字节码
 ↓
解释执行
 ↓
识别热点代码
 ↓
JIT 编译
 ↓
本地机器码
```

Java 性能由“解释执行为主”开始走向“解释 + 编译”。

## 3. Swing / Java 2D

Java 桌面 GUI 能力继续增强。

## 4. HotSpot

1999 年，HotSpot JVM 发布。

HotSpot 的核心思想之一：

> **运行时识别热点代码，并针对热点代码进行优化。**

后来的：

- JIT
- C1/C2
- 分层编译
- 内联
- 逃逸分析
- 去虚拟化

等 JVM 优化能力都与这条路线密切相关。

---

# 七、JDK 1.3：性能与基础类库继续增强

**发布时间：2000 年 5 月**

主要内容：

- JavaSound
- JAR Index
- Timer
- 类库优化
- JVM 性能优化

此时 Java 开始从早期浏览器技术向大型应用平台转型。

---

# 八、JDK 1.4：Java 企业开发的重要基础

**发布时间：2002 年 2 月**

主要增加：

- 正则表达式
- 异常链
- NIO
- Logging API
- XML
- XSLT
- 断言
- JDBC 3.0
- IPv6
- Java Web Start
- Image I/O

## NIO 是这一版本的重要分水岭

传统 IO：

```text
InputStream
OutputStream
Reader
Writer
```

NIO：

```text
Buffer
Channel
Selector
```

形成：

```text
Channel
   ↓
Buffer
   ↓
Selector
```

这为后来的高性能网络编程奠定了基础，并深刻影响 Netty、Tomcat 等服务器技术。

---

# 九、JDK 5：Java 第一次语言大革命

**发布时间：2004 年 9 月**

原名 JDK 1.5，后来正式采用：

> **Java 5 / JDK 5**

这是 Java 语言史上最重要的版本之一。

## 1. 泛型

```java
List<String> list;
```

解决大量类型转换和类型安全问题。

## 2. 增强 for

```java
for (String name : names) {
    System.out.println(name);
}
```

## 3. 自动装箱与拆箱

```java
Integer a = 10;
int b = a;
```

## 4. 枚举

```java
enum Status {
    ENABLE,
    DISABLE
}
```

## 5. 注解

```java
@Override
```

后来 Spring、MyBatis、JUnit 等框架大量依赖注解体系。

## 6. 可变参数

```java
void method(String... args)
```

## 7. 静态导入

```java
import static java.lang.Math.*;
```

---

# 十、JDK 6：Java 进入成熟阶段

**发布时间：2006 年 12 月**

主要内容：

- JDBC 4.0
- Java Compiler API
- 脚本语言支持
- Web Services
- 类库增强
- 性能优化

## OpenJDK

2006 年 Sun 推动 Java/OpenJDK 开源计划，OpenJDK 成为 Java SE 参考实现的重要开源基础。

后来的 Java 生态形成多个 JDK 发行版：

```text
OpenJDK
├── Oracle JDK
├── Eclipse Temurin
├── Amazon Corretto
├── Azul Zulu
├── BellSoft Liberica
├── Microsoft Build of OpenJDK
└── ...
```

因此需要区分：

> **Java SE / OpenJDK 项目 / JDK 发行版 / JVM 实现**

它们不是完全相同的概念。

---

# 十一、JDK 7：Project Coin 与语言简化

**发布时间：2011 年 7 月**

> 原文这里存在明显错误：JDK 7 不是 2009 年 2 月发布，而是 **2011 年 7 月发布**。

另外：

```text
2009：Oracle 宣布收购 Sun
2010：收购完成
2011：JDK 7 发布
```

因此不能把 2009 年和 JDK 7 发布时间混为一谈。

## 1. Diamond Operator

```java
List<String> list = new ArrayList<>();
```

## 2. try-with-resources

```java
try (InputStream in = ...) {
    ...
}
```

自动关闭资源。

## 3. 多异常捕获

```java
try {
    ...
} catch (IOException | SQLException e) {
    ...
}
```

## 4. switch 支持 String

```java
switch (name) {
    case "Tom":
        ...
        break;
}
```

## 5. 数字字面量增强

```java
int number = 1_000_000;
```

## 6. NIO.2

JDK 7 引入新的文件系统 API：

```text
java.nio.file
Path
Files
FileSystem
WatchService
```

现代 Java 文件操作大量使用这一套 API。

---

# 十二、JDK 8：第二次语言革命

**发布时间：2014 年 3 月**

JDK 8 是 Java 历史上最重要的版本之一。

## 1. Lambda

```java
list.forEach(x -> System.out.println(x));
```

Java 从传统命令式编程进入函数式编程时代。

## 2. 方法引用

```java
list.forEach(System.out::println);
```

## 3. Stream API

```java
list.stream()
    .filter(x -> x > 10)
    .map(x -> x * 2)
    .collect(Collectors.toList());
```

## 4. 函数式接口

典型接口：

```text
Function
Consumer
Supplier
Predicate
UnaryOperator
BinaryOperator
```

## 5. Optional

```java
Optional<String>
```

用于表达可能存在或不存在的值。

## 6. 接口默认方法

```java
default void method() {
}
```

解决接口演进问题。

## 7. 新日期时间 API

```text
LocalDate
LocalDateTime
Instant
Duration
Period
ZonedDateTime
```

## 8. Nashorn

JDK 8 引入 Nashorn JavaScript 引擎。

注意：

> Nashorn 后来被废弃并最终移出 JDK，因此不能把它当成现代 Java 的核心能力。

---

# 十三、JDK 9：模块化时代

**发布时间：2017 年 9 月**

最重要的特性：

> **JPMS / Java Platform Module System**

也就是 Project Jigsaw。

## 为什么需要模块系统？

早期 Java：

```text
大量 JAR
 ↓
Classpath
 ↓
ClassLoader
```

容易出现：

- JAR Hell
- 依赖冲突
- 类路径过大
- 封装能力不足
- JDK 本身过于庞大

于是 JDK 9 引入：

```java
module-info.java
```

例如：

```java
module com.example.app {
    requires java.sql;
    exports com.example.api;
}
```

## JShell

```bash
jshell
```

Java 正式拥有 REPL 交互工具。

---

# 十四、JDK 9：发布节奏改变

这是原文缺少的重要历史背景。

JDK 8 之前：

```text
大版本
 ↓
较长周期
```

JDK 9 之后：

> **Java 开始采用大约每 6 个月发布一个 Feature Release 的节奏。**

因此出现：

```text
JDK 9
JDK 10
JDK 11
JDK 12
...
```

与此同时：

> **LTS（Long-Term Support）版本成为企业选择的重要依据。**

---

# 十五、JDK 10：var

**发布时间：2018 年 3 月**

最重要的语言特性：

> **局部变量类型推断**

```java
var name = "Java";
var list = new ArrayList<String>();
```

注意：

> `var` 不是动态类型，编译器仍然在编译期确定真实类型。

---

# 十六、JDK 11：现代企业 Java 的重要 LTS

**发布时间：2018 年 9 月**

主要内容：

- HTTP Client API
- String API 增强
- Files API 增强
- Lambda 参数支持 `var`
- ZGC 实验性引入
- Flight Recorder
- 安全增强
- 删除/废弃部分旧组件

## HTTP Client

```text
HttpClient
HttpRequest
HttpResponse
```

现代 Java 开始具备官方 HTTP 客户端。

注意：

> JDK 11 的 ZGC 属于实验性能力，之后持续演进。

---

# 十七、JDK 12：Preview 机制开始成为重要发展方式

**发布时间：2019 年 3 月**

主要方向：

- Switch Expressions Preview
- JVM Constants API
- Shenandoah GC
- G1 优化
- CDS/AOT 相关优化

Java 后来的特性经常采用：

```text
Preview
 ↓
收集反馈
 ↓
继续修改
 ↓
再次 Preview
 ↓
正式发布
```

因此阅读新版本特性时，必须区分：

```text
Permanent
Preview
Incubator
Deprecated
Removed
```

---

# 十八、JDK 13：Text Blocks 等开始演进

**发布时间：2019 年 9 月**

主要内容：

- Switch Expressions Preview 继续演进
- Text Blocks Preview
- Dynamic CDS Archives
- ZGC 优化
- Socket API 重实现

Text Blocks 后来成为正式特性：

```java
String json = """
        {
          "name": "Java"
        }
        """;
```

---

# 十九、JDK 14：Records 与 Pattern Matching 开始出现

**发布时间：2020 年 3 月**

重要内容：

- Switch Expressions 正式
- Records Preview
- Pattern Matching for instanceof Preview
- Helpful NullPointerExceptions

其中 Records 后来成为现代 Java 数据建模的重要能力。

---

# 二十、JDK 15：Text Blocks 正式发布

**发布时间：2020 年 9 月**

主要内容：

- Text Blocks 正式
- Sealed Classes Preview
- Hidden Classes
- ZGC / Shenandoah 持续演进

Text Blocks：

```java
String html = """
        <html>
            <body>Hello</body>
        </html>
        """;
```

---

# 二十一、JDK 16：Records 正式发布

**发布时间：2021 年 3 月**

## 1. Records 正式成为 Java SE 特性

```java
public record User(Long id, String name) {
}
```

适合：

- DTO
- Value Object
- 不可变数据载体
- 简单数据模型

## 2. Pattern Matching for instanceof 正式发布

```java
if (obj instanceof String s) {
    System.out.println(s.length());
}
```

## 3. JVM / GC / 网络栈继续优化

JDK 16 不是 LTS，但对 JDK 17 的形成非常重要。

---

# 二十二、JDK 17：现代 Java 的重要 LTS

**发布时间：2021 年 9 月**

核心语言特性：

> **Sealed Classes 正式发布**

```java
public sealed interface Shape
    permits Circle, Rectangle {
}
```

作用：

> 限制一个类型允许哪些子类或实现类。

JDK 17 的另一个重要意义：

> **大量企业系统开始从 JDK 8 向现代 LTS 版本迁移。**

---

# 二十三、JDK 18：UTF-8 成为默认字符集

**发布时间：2022 年 3 月**

重要变化：

> **UTF-8 成为 Java SE API 的默认字符集。**

这减少了不同操作系统、locale 和配置导致的编码差异。

同时：

- Simple Web Server
- Javadoc `@snippet`
- Finalization 废弃准备
- Pattern Matching 继续 Preview

---

# 二十四、JDK 19：Virtual Threads 开始 Preview

**发布时间：2022 年 9 月**

最值得关注的是：

> **Virtual Threads Preview**

传统模型：

```text
Java Thread
    ↓
OS Thread
```

成本较高。

虚拟线程：

```text
Virtual Thread
      ↓
JVM 调度
      ↓
Platform Thread
      ↓
OS
```

目标：

> 让 Java 更容易编写高并发、I/O 密集型应用。

这是 Project Loom 的重要成果。

---

# 二十五、JDK 20：Loom 继续推进

**发布时间：2023 年 3 月**

重要方向：

- Virtual Threads Preview
- Scoped Values Preview
- Record Patterns Preview
- Pattern Matching for switch Preview
- Foreign Function & Memory API
- Structured Concurrency Preview

现代 Java 并发模型逐渐形成：

```text
Virtual Threads
+
Structured Concurrency
+
Scoped Values
```

---

# 二十六、JDK 21：现代 Java 的核心 LTS

**发布时间：2023 年 9 月**

这是现代 Java 极其重要的 LTS。

## 1. Virtual Threads 正式发布

```java
Thread.startVirtualThread(() -> {
    // business logic
});
```

也可以：

```java
try (var executor =
         Executors.newVirtualThreadPerTaskExecutor()) {

    executor.submit(() -> doSomething());
}
```

意义：

> Java 并发编程逐渐从“管理线程”转向“管理任务”。

## 2. Record Patterns 正式发布

```java
if (obj instanceof User(Long id, String name)) {
    ...
}
```

## 3. Pattern Matching for switch 正式发布

```java
return switch (obj) {
    case Integer i -> ...
    case String s -> ...
    default -> ...
};
```

## 4. Sequenced Collections

新增：

```text
SequencedCollection
SequencedSet
SequencedMap
```

统一处理有顺序集合的：

```text
first
last
reversed
```

---

# 二十七、JDK 22：Unnamed Variables & Patterns

**发布时间：2024 年 3 月**

正式特性：

> **Unnamed Variables & Patterns**

使用 `_` 表示明确不使用的变量或模式。

同时继续推进：

- Foreign Function & Memory API
- Stream Gatherers Preview
- Statements before `super(...)` Preview
- String Templates Preview
- Implicitly Declared Classes Preview

---

# 二十八、JDK 23：Stream Gatherers 等继续演进

**发布时间：2024 年 9 月**

重点：

- Stream Gatherers Preview
- Primitive Types in Patterns Preview
- Module Import Declarations Preview
- Implicitly Declared Classes Preview

Stream Gatherers 的目标是让 Stream 可以拥有更加灵活的自定义中间操作。

注意：

> JDK 23 的 Gatherers 仍是 Preview，不能写成已经稳定的正式 API。

---

# 二十九、JDK 24：Generational ZGC + Class-File API

**发布时间：2025 年 3 月**

## 1. Generational ZGC

JDK 24 中：

> **Generational ZGC 成为默认模式，非分代模式被移除。**

这说明 ZGC 的发展已经从实验性的低延迟 GC 走向更加成熟的分代实现。

## 2. Virtual Threads without Pinning

改善虚拟线程与 `synchronized` 等机制配合时的可扩展性。

## 3. Class-File API

提供标准 API，用于：

```text
解析 class
生成 class
转换 class
```

这对：

- 字节码工具
- Java Agent
- 编译器
- 框架
- 动态代码生成

都非常重要。

---

# 三十、JDK 25：新的 LTS

**发布时间：2025 年 9 月**

JDK 25 是：

```text
JDK 8
JDK 11
JDK 17
JDK 21
JDK 25
```

这一条 LTS 主线上的新成员。

## 1. Module Import Declarations

简化模块导入。

## 2. Compact Source Files and Instance main Methods

让简单 Java 程序减少模板代码，降低初学者入门门槛。

## 3. Flexible Constructor Bodies

允许在显式：

```java
super(...)
```

或：

```java
this(...)
```

之前执行符合规则的语句。

## 4. Primitive Types in Patterns

JDK 25 中仍然属于 Preview。

因此不能把它写成 JDK 25 的正式语言特性。

---

# 三十一、JDK 26：2026 年最新发展

**发布时间：2026 年 3 月**

JDK 26 不是 LTS。

## 1. Primitive Types in Patterns

继续推进：

```text
instanceof
switch
pattern matching
```

对 primitive type 的支持。

JDK 26 中该能力仍然属于 Preview。

## 2. HTTP/3

Java HTTP Client 增强，对 HTTP/3 提供支持。

## 3. AOT Object Caching

现代 HotSpot 的启动与预热优化开始形成：

```text
Interpreter
+
JIT
+
CDS
+
AOT
+
AOT Cache
```

组合优化体系。

## 4. Applet API 正式移除

Applet API 在 JDK 17 已经标记为准备移除。

JDK 26：

> **Applet API 正式移除。**

这标志着 Java 早期浏览器时代的一项历史技术退出 JDK。

---

# 三十二、JDK 完整时间线

| 版本 | 时间 | 类型 | 核心关键词 |
|---|---|---|---|
| JDK 1.0 | 1996 | 早期 | JVM、AWT、Applet |
| JDK 1.1 | 1997 | 早期 | JDBC、RMI、JavaBeans、内部类 |
| JDK 1.2 | 1998 | Java 2 | Collections、JIT、Swing |
| JDK 1.3 | 2000 | 早期 | JavaSound、性能优化 |
| JDK 1.4 | 2002 | 成熟 | NIO、正则、Logging、XML |
| JDK 5 | 2004 | **语言革命** | 泛型、注解、枚举、装箱、foreach |
| JDK 6 | 2006 | 成熟 | JDBC 4、Compiler API、脚本 |
| JDK 7 | 2011 | Coin | try-with-resources、Diamond、NIO.2 |
| JDK 8 | 2014 | **LTS** | Lambda、Stream、Optional、日期时间 |
| JDK 9 | 2017 | 模块化 | JPMS、JShell |
| JDK 10 | 2018 | Feature | var |
| JDK 11 | 2018 | **LTS** | HTTP Client、ZGC Preview、Flight Recorder |
| JDK 12 | 2019 | Feature | Switch Preview、GC 优化 |
| JDK 13 | 2019 | Feature | Text Blocks Preview、Dynamic CDS |
| JDK 14 | 2020 | Feature | Records Preview、Pattern Matching Preview |
| JDK 15 | 2020 | Feature | Text Blocks、Sealed Classes Preview |
| JDK 16 | 2021 | Feature | Records、instanceof Pattern Matching |
| JDK 17 | 2021 | **LTS** | Sealed Classes |
| JDK 18 | 2022 | Feature | UTF-8 默认字符集 |
| JDK 19 | 2022 | Feature | Virtual Threads Preview |
| JDK 20 | 2023 | Feature | Loom、FFM、Structured Concurrency |
| JDK 21 | 2023 | **LTS** | Virtual Threads、Record Patterns、Pattern switch |
| JDK 22 | 2024 | Feature | Unnamed Variables、FFM、Gatherers Preview |
| JDK 23 | 2024 | Feature | Gatherers Preview、Primitive Patterns Preview |
| JDK 24 | 2025 | Feature | Generational ZGC、Class-File API |
| JDK 25 | 2025 | **LTS** | Compact Source、Flexible Constructor Bodies |
| JDK 26 | 2026 | Feature | HTTP/3、AOT、Applet 移除、Primitive Patterns Preview |

---

# 三十三、LTS 版本发展史

重点 LTS：

```text
JDK 8
  ↓
JDK 11
  ↓
JDK 17
  ↓
JDK 21
  ↓
JDK 25
```

可以这样理解：

```text
JDK 8
├── Lambda
├── Stream
├── Optional
└── 新日期时间

JDK 11
├── HTTP Client
├── JVM/工具现代化
└── 新 GC 能力

JDK 17
├── Sealed Classes
├── 现代 JVM
└── 企业迁移的重要版本

JDK 21
├── Virtual Threads
├── Record Patterns
└── Pattern Matching switch

JDK 25
├── 语言继续简化
├── 新 LTS
└── JVM/AOT 持续演进
```

---

# 三十四、Java 语言发展主线

不要只背版本号，可以按语言范式理解。

## 第一阶段：面向对象

```text
JDK 1.0 ~ 1.4
```

关键词：

```text
Class
Object
Inheritance
Interface
Exception
```

## 第二阶段：类型安全与语法增强

```text
JDK 5
```

关键词：

```text
Generics
Annotation
Enum
Autoboxing
foreach
Varargs
```

## 第三阶段：函数式编程

```text
JDK 8
```

关键词：

```text
Lambda
Functional Interface
Method Reference
Stream
Optional
```

## 第四阶段：模块化

```text
JDK 9
```

关键词：

```text
Module
JPMS
JShell
```

## 第五阶段：现代类型系统

```text
JDK 10 ~ 17
```

关键词：

```text
var
Record
Sealed Class
Pattern Matching
Text Block
```

## 第六阶段：现代并发

```text
JDK 19 ~ 21
```

关键词：

```text
Virtual Thread
Structured Concurrency
Scoped Values
```

## 第七阶段：持续简化 + JVM 优化

```text
JDK 22 ~ 26
```

关键词：

```text
Unnamed Variables
Gatherers
Class-File API
Generational ZGC
AOT
Compact Source Files
HTTP/3
```

---

# 三十五、JVM 发展主线

JDK 发展史不能只看 Java 语法。

真正支撑 Java 长期生命力的是 JVM。

## 1. 解释执行

```text
Bytecode
   ↓
Interpreter
   ↓
Machine
```

优点是实现简单、跨平台。

缺点是性能有限。

## 2. JIT

```text
Bytecode
   ↓
Interpreter
   ↓
Hot Code
   ↓
JIT
   ↓
Native Code
```

Java 性能因此大幅提升。

## 3. HotSpot

HotSpot 逐渐形成：

```text
热点检测
+
内联
+
逃逸分析
+
循环优化
+
分层编译
```

的 JVM 优化体系。

## 4. CDS

Class Data Sharing 用于减少：

- JVM 启动时间
- 类加载成本
- 内存占用

## 5. AOT

现代 Java 开始重新重视 Ahead-of-Time：

```text
解释器
+
JIT
+
CDS
+
AOT
```

不是简单地“JIT 取代一切”，而是根据启动、预热、吞吐、延迟等目标组合优化。

---

# 三十六、GC 发展主线

可以粗略理解为：

```text
早期 GC
 ↓
Serial
 ↓
Parallel
 ↓
CMS
 ↓
G1
 ↓
ZGC / Shenandoah
 ↓
Generational ZGC
```

## Serial GC

特点：

```text
单线程
简单
适合小堆
```

## Parallel GC

重点：

> **吞吐量**

## CMS

重点：

> **降低老年代 GC 停顿**

后来 CMS 被废弃并移除。

## G1

G1 将堆划分为大量 Region：

```text
+---+---+---+---+
| R | R | R | R |
+---+---+---+---+
| R | R | R | R |
+---+---+---+---+
```

逐渐成为服务器应用的重要 GC。

## ZGC

目标：

> **低停顿、适合大堆和延迟敏感应用。**

## Generational ZGC

现代 ZGC 又吸收分代思想。

JDK 24 后：

> **Generational ZGC 成为默认模式。**

---

# 三十七、Java 并发模型发展

## 第一代

```text
Thread
Runnable
synchronized
wait/notify
```

## 第二代

```text
Executor
ExecutorService
Future
BlockingQueue
ConcurrentHashMap
Atomic*
Lock
```

## 第三代：JDK 8

```text
CompletableFuture
Lambda
Stream
```

## 第四代：JDK 21

```text
Virtual Thread
```

进一步围绕 Loom：

```text
Virtual Threads
+
Structured Concurrency
+
Scoped Values
```

这代表 Java 并发模型从：

> **管理线程**

逐渐转向：

> **管理任务和任务之间的结构化关系。**

---

# 三十八、Java Web / 企业开发发展主线

Java 企业技术可以单独看成：

```text
Applet
 ↓
Servlet
 ↓
JSP
 ↓
EJB
 ↓
Spring
 ↓
Spring MVC
 ↓
Spring Boot
 ↓
微服务
 ↓
云原生
```

其中：

- JDK 1.1：JDBC/RMI 等企业基础
- JDK 1.4：NIO/XML/Logging
- JDK 5：Annotation 为框架发展提供基础
- JDK 8：Lambda/Stream 改变业务代码
- JDK 9：模块化
- JDK 11/17/21：企业 LTS 迁移
- JDK 21：Virtual Threads 开始影响高并发服务设计

---

# 三十九、为什么 JDK 8 仍然非常重要

JDK 8 到今天依然是大量传统企业系统的重要基础。

因为它包含：

```text
Lambda
Stream
Optional
CompletableFuture
新日期时间 API
接口默认方法
```

大量：

- Spring
- MyBatis
- Netty
- Dubbo
- 中间件
- 企业内部系统

都经历了 JDK 8 时代的长期生态积累。

因此：

> **JDK 8 是现代 Java 的重要分水岭。**

---

# 四十、为什么企业从 JDK 8 向 JDK 17 / 21 迁移

迁移价值不只是“语法更漂亮”。

## JVM

- GC 优化
- JIT 优化
- CDS
- AOT
- 启动优化
- 内存优化

## 语言

- var
- Record
- Sealed Class
- Pattern Matching
- Text Blocks

## 并发

- Virtual Threads
- Structured Concurrency
- Scoped Values

## 类库

- HTTP Client
- NIO
- Stream 演进
- 安全 API 增强

---

# 四十一、Java class 文件版本

Java 编译后的 `.class` 文件包含版本信息。

常见对应关系：

| Java | Class Major |
|---|---:|
| JDK 8 | 52 |
| JDK 11 | 55 |
| JDK 17 | 61 |
| JDK 21 | 65 |
| JDK 25 | 69 |
| JDK 26 | 70 |

例如：

```text
Unsupported class file major version 65
```

通常表示：

> 当前运行环境无法运行由 JDK 21 编译出来的 class 文件。

这是 Java 项目升级中非常常见的版本兼容问题。

---

# 四十二、几个最重要的历史分水岭

## 分水岭 1：JDK 1.2

```text
Java 2
Collections
JIT
Swing
```

Java 开始形成完整平台体系。

## 分水岭 2：JDK 5

```text
Generics
Annotation
Enum
Autoboxing
foreach
```

Java 第一次大规模语言现代化。

## 分水岭 3：JDK 8

```text
Lambda
Stream
Optional
Functional Interface
Date/Time
```

现代 Java 编程方式真正形成。

## 分水岭 4：JDK 9

```text
Module
JPMS
6个月发布节奏
```

Java 进入快速迭代时代。

## 分水岭 5：JDK 17

```text
Sealed Class
现代 JVM
企业 LTS
```

大量企业开始从 JDK 8 向现代 Java 迁移。

## 分水岭 6：JDK 21

```text
Virtual Thread
Record Pattern
Pattern Matching switch
```

现代 Java 并发模型发生重要变化。

## 分水岭 7：JDK 25

```text
新的 LTS
语言继续简化
JVM/AOT 持续优化
```

Java 进入新的 LTS 周期。

---

# 四十三、完整发展路线图

```text
1991
Green Project
    ↓
Oak
    ↓
1995 Java
    ↓
1996 JDK 1.0
    ↓
1997 JDK 1.1
    ↓
1998 JDK 1.2
    ↓
Collections + JIT + Java 2
    ↓
2002 JDK 1.4
    ↓
NIO + XML + Logging
    ↓
2004 JDK 5
    ↓
Generics + Annotation + Enum
    ↓
2006 JDK 6
    ↓
OpenJDK
    ↓
2011 JDK 7
    ↓
语言简化 + NIO.2
    ↓
2014 JDK 8
    ↓
Lambda + Stream + Optional
    ↓
2017 JDK 9
    ↓
JPMS + 6个月发布节奏
    ↓
2018 JDK 10
    ↓
var
    ↓
2018 JDK 11 LTS
    ↓
现代 JVM / HTTP Client / GC
    ↓
2020 JDK 14/15
    ↓
Records / Pattern Matching / Sealed Classes
    ↓
2021 JDK 17 LTS
    ↓
现代 Java 企业基线
    ↓
2022 JDK 19
    ↓
Virtual Threads Preview
    ↓
2023 JDK 21 LTS
    ↓
Virtual Threads 正式发布
    ↓
2024 JDK 22/23
    ↓
Unnamed Variables / Gatherers / Pattern 演进
    ↓
2025 JDK 24
    ↓
Generational ZGC + Class-File API
    ↓
2025 JDK 25 LTS
    ↓
语言继续简化 + JVM/AOT 演进
    ↓
2026 JDK 26
    ↓
HTTP/3 + AOT + Applet 移除
```

---

# 四十四、对原文的重点纠错与补充

## 1. JDK 7 发布时间错误

原文写成：

> 2009 年 02 月 JDK 7 发布

正确：

> **JDK 7 于 2011 年 7 月发布。**

## 2. Oracle 收购 Sun 的时间需要拆开

正确历史关系：

```text
2009：Oracle 宣布收购 Sun
2010：交易完成
2011：JDK 7 发布
```

## 3. JDK 6 与 OpenJDK 的关系需要更准确

不能简单写：

> JDK 6 发布 = Java 第一次开源

更准确：

> Sun 在 2006 年推动 Java/OpenJDK 开源计划，OpenJDK 后来成为 Java SE 参考实现的重要开源基础。

## 4. JDK 11 的 ZGC 状态

应该写：

> **ZGC 在 JDK 11 以实验性能力出现，之后持续演进。**

不要把 JDK 11 的 ZGC 直接描述成已经成熟稳定的最终形态。

## 5. 原文最大缺口是 JDK 12～26

原文到 JDK 11 基本结束。

这会漏掉 Java 最近几年最重要的一批变化：

```text
JDK 12：Switch Preview
JDK 13：Text Blocks Preview
JDK 14：Records Preview
JDK 15：Sealed Classes Preview
JDK 16：Records 正式
JDK 17：Sealed Classes 正式 + LTS
JDK 18：UTF-8 默认
JDK 19：Virtual Threads Preview
JDK 20：Loom 继续推进
JDK 21：Virtual Threads 正式 + LTS
JDK 22：Unnamed Variables
JDK 23：Gatherers Preview
JDK 24：Generational ZGC + Class-File API
JDK 25：LTS
JDK 26：HTTP/3 + AOT + Applet 移除
```

---

# 四十五、学习 JDK 发展史最好的方法

不要只背：

```text
JDK 8 = Lambda
JDK 17 = Sealed
JDK 21 = Virtual Thread
```

而要形成：

```text
版本
 ↓
当时的问题是什么？
 ↓
为什么需要新特性？
 ↓
新特性如何解决？
 ↓
对 JVM / 类库 / 企业开发产生什么影响？
```

例如：

## 为什么有泛型？

以前：

```java
List list = new ArrayList();
```

需要大量类型转换。

于是 JDK 5：

```java
List<String>
```

---

## 为什么有 Lambda？

以前匿名内部类非常冗长：

```java
new Runnable() {
    @Override
    public void run() {
        doSomething();
    }
}
```

JDK 8：

```java
() -> doSomething()
```

---

## 为什么有 Record？

大量 DTO 都需要：

```text
字段
+
构造器
+
getter
+
equals
+
hashCode
+
toString
```

于是：

```java
record User(Long id, String name) {}
```

---

## 为什么有 Virtual Thread？

传统：

```text
一个任务
 ↓
一个 OS Thread
```

高并发 I/O 场景线程成本较高。

于是：

```text
大量 Virtual Threads
        ↓
少量 Platform Threads
        ↓
OS
```

---

# 四十六、最终总结

Java 30 多年的发展不是简单的：

```text
JDK 1 → JDK 2 → JDK 3 → ...
```

而是几个技术阶段：

```text
阶段一：Java 诞生
Java / JVM / 跨平台
        ↓
阶段二：企业基础设施
JDBC / RMI / Collections / NIO
        ↓
阶段三：语言现代化
Generics / Annotation / Enum
        ↓
阶段四：函数式革命
Lambda / Stream / Optional
        ↓
阶段五：模块化
JPMS
        ↓
阶段六：现代类型系统
Record / Sealed Class / Pattern Matching
        ↓
阶段七：现代并发
Virtual Thread / Structured Concurrency
        ↓
阶段八：现代 JVM
G1 / ZGC / Generational ZGC / CDS / AOT
        ↓
阶段九：快速持续演进
JDK 22 / 23 / 24 / 25 / 26
```

真正理解 JDK 发展史，最终应该形成：

> **Java 的核心竞争力不是某一个语法特性，而是 Java Language + JVM + Class Library + Tooling + 巨大企业生态共同形成的平台能力。**

---

# 四十七、Java 工程师最值得掌握的版本

如果目标是企业 Java 开发，不需要平均学习所有版本。

建议重点：

```text
JDK 5
 ↓
理解 Java 现代语法基础

JDK 7
 ↓
理解资源管理、NIO.2

JDK 8
 ↓
必须熟练
Lambda / Stream / Optional / CompletableFuture

JDK 9
 ↓
理解模块化与 Java 发布机制

JDK 11
 ↓
理解现代企业 LTS

JDK 17
 ↓
重点掌握
Record / Sealed / Pattern Matching

JDK 21
 ↓
重点掌握
Virtual Thread / Record Pattern / Pattern switch

JDK 25
 ↓
了解新一代 LTS

JDK 26
 ↓
了解最新 Java 演进方向
```

企业 Java 的主线可以记成：

> **JDK 8 → JDK 17 → JDK 21 → JDK 25**

---

# 参考资料

1. Oracle Java SE Documentation  
   https://docs.oracle.com/en/java/javase/

2. Oracle JDK Release Notes  
   https://www.oracle.com/java/technologies/javase/jdk-relnotes-index.html

3. Java SE Specifications  
   https://docs.oracle.com/javase/specs/

4. OpenJDK  
   https://openjdk.org/

5. Java Language Changes  
   https://docs.oracle.com/en/java/javase/26/language/java-language-changes-summary.html

6. Java Virtual Machine Specification  
   https://docs.oracle.com/en/java/javase/26/docs/specs/jvms/

> 本文对原文进行了结构重构，并补充 JDK 12～26、LTS、6 个月发布周期、Preview/Incubator、JVM、GC、并发模型、class 文件版本等原文缺少的内容。
