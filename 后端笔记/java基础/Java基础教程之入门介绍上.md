# Java基础教程之入门介绍·上（校订版）

> **校订说明**：本文在原稿基础上进行了事实核查、概念纠错、内容补充和结构调整。重点修正了 Java 版本历史、Java SE/EE/ME 的定位、Java 的“编译/解释”机制、JVM 工作原理、Java 面向对象与动态性等容易产生误解的表述。
>
> **版本说明**：本文按 **2026 年 8 月**的技术现状编写。目前 Java SE 的最新功能版本为 **Java SE 26 / JDK 26**；Java 采用六个月一次的功能版本发布节奏。Java 25 是 LTS（长期支持）版本，JDK 26 为非 LTS 功能版本。  
> 官方资料：Oracle Java SE Specifications、JDK 26 Release Notes。

---

## 1️⃣ Java发展简史

### 1.1 Java 的诞生

Java 的历史可以追溯到 **1991 年 Sun Microsystems（太阳微系统）启动的 Green Project**。项目最初面向消费电子设备等场景，目标之一是探索一种适合资源受限设备、具有可移植性的程序设计语言。

项目团队最初考虑使用 C++，后来开发了新的语言 **Oak**。Oak 后来因商标等原因更名为 **Java**。

Java 的核心设计理念之一，是让程序尽可能摆脱具体硬件和操作系统的限制：源代码经过编译后生成与平台无关的**字节码（bytecode）**，再由不同平台上的 Java 虚拟机（JVM）执行。

1995 年，Sun 正式发布 Java。Java 随着互联网和 Web 技术的发展迅速获得关注，HotJava 浏览器等早期项目也帮助 Java 展示了其跨平台执行的特点。

> **需要纠正原稿的一点：**
>
> 原稿把“用 Java 调用 Linux 内核”作为 Android 的典型例子，这种说法过于简化。Android 不是传统意义上的“Java 应用调用 Linux 内核”，而是一个以 Linux 内核为基础、拥有自身应用运行时和框架体系的移动操作系统。Android 应用历史上大量使用 Java/Kotlin，但 Android 的运行环境与标准 Java SE/JVM 并不等同。

---

### 1.2 Java 版本发展

Java 的版本历史不宜简单划分成“完善期、平稳期”等六个阶段，因为这种划分属于人为概括，而且容易遗漏大量重要版本。

更适合初学者掌握的是以下关键节点：

| 版本 | 时间 | 主要意义 |
|---|---:|---|
| Java 1.0 | 1996 | Java 首个正式稳定版本 |
| Java 1.1 | 1997 | 引入大量基础 API 改进 |
| Java 1.2 | 1998 | 进入 Java 2 时代，通常称 J2SE 1.2 |
| Java 1.3 | 2000 | JVM、性能等方面继续改进 |
| Java 1.4 | 2002 | NIO、正则表达式、XML 等重要能力加入 |
| Java 5（J2SE 5.0） | 2004 | 泛型、注解、枚举、自动装箱、增强 for 等 |
| Java 6 | 2006 | 工具、性能、Web 服务等继续完善 |
| Java 7 | 2011 | try-with-resources、钻石操作符等 |
| **Java 8** | **2014** | Lambda、Stream、默认方法、新日期时间 API |
| Java 9 | 2017 | JPMS 模块系统 |
| Java 10 | 2018 | `var` 局部变量类型推断 |
| Java 11 | 2018 | LTS；HTTP Client 正式化等 |
| Java 14 | 2020 | Switch Expressions 正式化 |
| Java 15 | 2020 | Text Blocks 正式化 |
| Java 16 | 2021 | Records、`instanceof` 模式匹配正式化 |
| **Java 17** | **2021** | **LTS**；Sealed Classes 等 |
| Java 21 | 2023 | **LTS**；虚拟线程、Record Patterns、Pattern Matching for switch 等 |
| Java 25 | 2025 | **LTS** |
| **Java 26** | **2026** | 当前最新功能版本；加入多项语言、HTTP/3、运行时等改进 |

从 JDK 10 开始，Java 进入**六个月一次的功能版本发布节奏**：通常每年 3 月和 9 月发布新的功能版本。

因此，学习 Java 时不应该只关注“最新版本”，还应该理解 **LTS（Long-Term Support，长期支持）版本**。实际企业项目常见的基础选择包括 Java 8、11、17、21、25 等，具体取决于项目生命周期和框架兼容性。

> **原稿错误修正：**
>
> 1. “JDK1.5 于 2005 年发布”错误。Java 5.0 实际发布于 **2004 年 9 月**。
> 2. “JDK1.8 于 2014 年发布”正确，但 Java 8 是 **2014 年 3 月**发布。
> 3. “JDK1.2 于 1998 年发布，Java 更名为 Java2”需要更严谨。Java 2 是当时的产品命名方式，版本仍常写作 J2SE 1.2。
> 4. 原稿把 JDK 12 以后笼统称为“代码分段（Switch Expressions）”等，明显不准确。Switch Expressions 首先在 Java 12 作为预览特性出现，并在 **Java 14 正式化**。
> 5. 原稿遗漏了 Java 14、15、16、17、21、25 等重要版本，也没有说明现代 Java 的六个月发布周期。

---

### 1.3 Java SE、Jakarta EE 与 Java ME

传统教材经常把 Java 平台分为：

- Java SE
- Java EE
- Java ME

这个分类作为历史知识仍然有意义，但现代名称和定位必须更新。

#### 1.3.1 Java SE

**Java SE（Java Platform, Standard Edition）** 是 Java 平台的标准版，是学习 Java 语言和标准库的核心基础。

它包含：

- Java 语言规范；
- JVM 规范及实现；
- 基础类库；
- 集合框架；
- IO/NIO；
- 网络编程；
- 并发工具；
- 日期时间 API；
- 反射；
- 泛型；
- Stream API；
- 模块系统等。

Java 初学者学习的 `String`、`Object`、集合、异常、线程、IO、网络、JVM 等，大多属于 Java SE 的范围。

#### 1.3.2 Java EE → Jakarta EE

原来的 **Java EE（Java Platform, Enterprise Edition）** 是面向企业级应用的 Java 平台规范。

后来 Java EE 相关规范转移到 Eclipse Foundation，并形成了 **Jakarta EE**。因此，现代教材不应继续把“Java EE”当作唯一的当前名称。

更准确地说：

> **Java SE 是 Java 的标准基础平台；Jakarta EE 是建立在 Java 技术生态之上的企业级规范体系。**

Jakarta EE 涵盖 Web、依赖注入、事务、持久化、消息、安全等企业应用相关规范。

> **原稿需要重点修改：**
>
> 原稿将 JDBC、Servlet 等直接作为“JavaEE 提供的技术”列举，这种表述容易混淆规范归属和 Java SE/Jakarta EE 生态。尤其是 **JDBC 属于 Java SE 标准 API**，不能简单归为 Java EE 专属技术。

#### 1.3.3 Java ME

**Java ME（Java Platform, Micro Edition）** 面向特定的资源受限设备和嵌入式场景。

历史上 Java ME 曾广泛用于功能手机、智能卡等设备。

但今天的移动应用开发环境已经发生巨大变化，Android 和 iOS 等现代移动平台并不能简单等同于 Java ME。因此：

> 不应把“Java ME = 现在的手机 App 开发”作为教学结论。

---

## 2️⃣ Java 的主要特征

Java 的很多特点与其平台设计有关。下面采用更加严谨的说法。

### 2.1 简洁、易学习

与 C/C++ 相比，Java 去掉或弱化了许多容易造成复杂性的语言机制，例如：

- 不提供 C/C++ 风格的显式指针运算；
- 不要求开发者手动 `free` 普通对象内存；
- 提供自动垃圾回收；
- 提供统一的异常处理机制；
- 提供丰富的标准类库。

但“Java 很简单”并不意味着 Java 本身简单。现代 Java 包含泛型、Lambda、并发、模块、反射、JVM 等大量复杂机制。

---

### 2.2 跨平台与可移植性

Java 最经典的理念是：

> **Write Once, Run Anywhere（一次编写，尽可能在多个平台运行）。**

典型过程是：

```text
Java 源代码
    ↓ javac
Java 字节码（.class）
    ↓
不同平台上的 JVM
    ↓
操作系统 / CPU
```

`.class` 字节码不是某一种具体 CPU 的机器指令，而是 JVM 所定义的中间表示。

因此，同一个 `.class` 文件可以在 Windows、Linux、macOS 等不同平台的兼容 JVM 上运行。

但是：

> **“跨平台”并不等于“任何 Java 程序都无需修改就能在任何系统运行”。**

如果程序依赖特定操作系统的文件路径、系统命令、本地库、字体、硬件设备等，仍可能需要进行适配。

---

### 2.3 面向对象，但不是“纯粹的面向对象语言”

原稿写成：

> “Java 是一种纯粹的面向对象编程语言，所有代码必须位于类中。”

这个说法需要修改。

Java **以面向对象编程为核心**，但它并不是严格意义上的“纯面向对象语言”，因为 Java 同时存在 `int`、`double`、`boolean` 等基本数据类型。

例如：

```java
int age = 18;
double price = 99.9;
```

这些变量的类型不是类，而是基本类型。

Java 提供了对应的包装类型，例如：

```java
Integer
Double
Boolean
```

因此，更准确的描述是：

> **Java 是一种以面向对象编程为核心、同时包含基本数据类型等机制的通用编程语言。**

---

### 2.4 自动内存管理

Java 使用垃圾回收器（GC）自动管理 Java 堆中的对象内存。

开发者通常不需要像 C/C++ 那样手动释放普通对象：

```java
Object obj = new Object();
```

当对象不再被程序有效引用时，它可能成为垃圾回收候选对象。

需要特别注意：

> **垃圾回收并不意味着 Java 没有内存问题。**

Java 程序仍可能出现：

- 内存泄漏；
- 堆内存不足；
- GC 频繁；
- 对象创建过多；
- 缓存无限增长；
- 线程数量过多等问题。

---

### 2.5 健壮性

Java 通过多种机制提高程序可靠性，包括：

- 强类型系统；
- 编译期类型检查；
- 数组边界检查；
- 异常处理；
- 自动内存管理；
- 类加载和字节码验证机制；
- 并发 API；
- 丰富的标准库。

但“健壮”不代表程序不会出错。Java 程序仍然可能存在逻辑错误、并发错误、资源泄漏和安全漏洞。

---

### 2.6 多线程与并发能力

Java 从早期版本开始就支持多线程，并逐渐形成了较完整的并发编程体系。

现代 Java 的并发能力包括：

- `Thread`
- `Runnable`
- `ExecutorService`
- `Future`
- `CompletableFuture`
- `java.util.concurrent`
- 锁与同步工具
- 原子类
- Fork/Join
- **Virtual Threads（虚拟线程，Java 21 正式化）**

因此，现代 Java 的并发模型已经远不止传统的“Thread + synchronized”。

---

### 2.7 性能

Java 并不是简单的“运行在解释器上，所以性能较低”。

现代 JVM 通常同时采用：

- 字节码解释执行；
- JIT（Just-In-Time）即时编译；
- 分层编译；
- 运行时优化；
- 垃圾回收器；
- 内联等优化技术。

对于运行时间较长、代码热点明显的应用，JIT 可以将热点代码编译为适合当前机器的本地机器码，从而获得很高的执行性能。

---

### 2.8 安全性

Java 平台设计中包含类加载、字节码验证、类型安全、访问控制等安全机制。

但是原稿中的“沙箱安全模型、Security Manager”需要更新：

> **Security Manager 已在现代 Java 中被废弃，并在 JDK 24 中移除。**

因此，不应再把 Security Manager 当作现代 Java 安全体系的核心机制。

现代 Java 应用的安全更多依赖：

- JVM 和语言自身的安全边界；
- 模块和访问控制；
- TLS/加密 API；
- 身份认证与授权框架；
- 应用框架安全机制；
- 操作系统和容器隔离；
- 依赖项安全管理等。

---

### 2.9 动态性：不要把 Java 直接称为“动态语言”

原稿把 Java 的一个特征写成：

> “动态语言”

这个结论不准确。

Java 通常被归类为**静态类型语言**。变量类型主要在编译期确定。

Java 确实拥有很多动态能力，例如：

- 反射；
- 动态类加载；
- 动态代理；
- `invokedynamic`；
- 方法句柄；
- JVM 上运行其他语言的能力。

但：

> **“Java 具有动态特性” ≠ “Java 是动态类型语言”。**

这是初学者非常容易混淆的两个概念。

---

### 2.10 丰富的生态

Java 的生态系统非常庞大，包含：

- Java SE 标准库；
- JVM；
- Spring 等应用开发框架；
- Jakarta EE；
- Maven、Gradle 等构建工具；
- JUnit 等测试工具；
- 各种数据库驱动；
- 云原生、微服务、大数据等相关技术生态。

需要注意：

> Spring、Hibernate 等属于 Java 生态中的第三方框架或项目，并不是 Java 语言本身的一部分。

---

## 3️⃣ Java 的代码执行过程

### 3.1 编译型语言与解释型语言

传统教材经常把语言分成：

- 编译型语言；
- 解释型语言。

这种二分法对于入门理解有帮助，但如果用它严格描述现代语言运行机制，就过于简单。

例如：

- C/C++ 通常先编译成目标代码/机器码，再运行；
- Java 源代码通常先编译成 JVM 字节码；
- JVM 可以解释字节码，也可以通过 JIT 将热点代码编译成本地机器码。

因此，**Java 不能简单地说成“解释型语言”或“纯编译型语言”。**

更准确的描述是：

> **Java 源代码通常先由 `javac` 编译成 JVM 字节码；运行时由 JVM 负责加载、验证、解释执行，并可通过 JIT 等机制将热点代码编译成本地机器码。**

---

### 3.2 从 `.java` 到运行

假设存在：

```java
public class HelloWorld {
    public static void main(String[] args) {
        System.out.println("Hello Java");
    }
}
```

文件名为：

```text
HelloWorld.java
```

执行：

```bash
javac HelloWorld.java
```

编译器会生成：

```text
HelloWorld.class
```

然后：

```bash
java HelloWorld
```

JVM 启动并执行这个类。

整体过程可以理解为：

```text
HelloWorld.java
       │
       │ javac 编译
       ▼
HelloWorld.class
       │
       │ JVM 类加载
       ▼
类加载器（Class Loader）
       │
       ▼
字节码验证 / 链接 / 初始化
       │
       ▼
JVM 执行引擎
   ┌───┴────────┐
   │            │
解释器       JIT 编译器
   │            │
   └──────┬─────┘
          ▼
    本地机器指令
          ▼
       CPU 执行
```

---

### 3.3 JVM 到底是什么？

**JVM（Java Virtual Machine，Java 虚拟机）** 是执行 Java 字节码的抽象机器规范及其具体实现。

JVM 并不是一台真实的硬件计算机，也不是简单的“解释器”。

它包括许多重要组成部分，例如：

- 类加载器；
- 运行时数据区；
- 执行引擎；
- 垃圾回收相关机制；
- 本地方法接口等。

JVM 运行时数据区域通常包括：

- 程序计数器；
- Java 虚拟机栈；
- 本地方法栈；
- 堆；
- 方法区相关运行时数据。

不同 JVM 实现的内部细节可以不同。

---

### 3.4 JIT 为什么能提高性能？

如果每条字节码都永久通过解释器逐条执行，某些长期运行的程序可能无法充分利用现代 CPU 的性能。

因此，现代 JVM 会监控程序运行情况，识别经常执行的代码，也就是所谓的“热点代码”。

JIT 可以把这些热点代码编译为本地机器代码，并进行运行时优化。

因此可以粗略理解为：

```text
字节码
  ↓
先执行 / 解释
  ↓
发现热点代码
  ↓
JIT 编译
  ↓
本地机器代码
  ↓
重复执行时更高效
```

这里要避免一个常见误解：

> **JIT 并不是“把整个 Java 程序一次性编译成一个 exe 文件”。**

它是在 JVM 运行过程中进行动态编译和优化。

---

## 4️⃣ Java 为什么能够跨平台？

Java 跨平台的关键不是“解释器很神奇”，而是**字节码 + JVM 抽象层**。

假设我们有同一个：

```text
HelloWorld.class
```

它可以在不同平台上运行：

```text
                  HelloWorld.class
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
     Windows JVM      Linux JVM      macOS JVM
          │              │              │
          ▼              ▼              ▼
     Windows OS       Linux OS       macOS
          │              │              │
          ▼              ▼              ▼
        CPU              CPU            CPU
```

不同操作系统需要有相应的 JVM 实现。

因此：

> **Java 字节码提供相对统一的程序表示，JVM 则负责把这种表示映射到具体平台。**

这就是 Java 跨平台能力的核心基础之一。

---

## 5️⃣ JDK、JRE、JVM 的关系

这是 Java 入门阶段必须补充的知识。

### 5.1 JVM

JVM 是执行 Java 字节码的虚拟机。

```text
JVM
└── 负责运行字节码
```

### 5.2 JRE

历史教材通常把 JRE（Java Runtime Environment）描述成：

```text
JRE = JVM + Java 运行时类库
```

这个概念对于理解旧版本 Java 很有帮助。

但是从现代 JDK 的发行方式来看，**不要再简单理解为“安装 JDK 就一定同时安装一个独立 JRE”**。现代 Java 发行版已经不再把 JRE 作为传统的独立下载产品来强调。

### 5.3 JDK

JDK（Java Development Kit）是 Java 开发工具包。

开发 Java 程序通常需要：

```text
JDK
├── java
├── javac
├── javadoc
├── jar
├── jdb
└── 其他开发与诊断工具
```

因此学习 Java 时，一般直接安装 JDK 即可。

---

## 6️⃣ Java 与 JVM、操作系统、CPU 的关系

可以把 Java 程序理解成处在一个分层结构中：

```text
Java 源代码
     │
     ▼
Java 编译器（javac）
     │
     ▼
JVM 字节码
     │
     ▼
JVM
     │
     ├── 类加载
     ├── 字节码验证
     ├── 解释执行
     ├── JIT 编译
     ├── 垃圾回收
     └── 运行时管理
     │
     ▼
操作系统
     │
     ▼
CPU / 硬件
```

这也解释了一个重要事实：

> **Java 的跨平台能力并不意味着 Java 完全脱离操作系统。**
>
> JVM 本身必须针对不同操作系统和 CPU 平台实现。

---

## 7️⃣ 现代 Java 还应该学习什么？

原稿到“代码执行过程”就结束了，但对于入门教程而言，还缺少一些非常重要的现代 Java 内容。

建议后续学习路线至少包括：

### 第一阶段：Java 语言基础

1. Java 开发环境与 JDK
2. 第一个 Java 程序
3. 标识符与关键字
4. 基本数据类型
5. 变量与常量
6. 运算符
7. 流程控制
8. 数组
9. 方法
10. 字符串

### 第二阶段：面向对象

1. 类与对象
2. 构造方法
3. `this`
4. `static`
5. 封装
6. 继承
7. 多态
8. 抽象类
9. 接口
10. 内部类

### 第三阶段：Java 核心 API

1. 异常
2. Object
3. String
4. 包装类型
5. 日期时间
6. 集合
7. 泛型
8. 枚举
9. IO / NIO
10. 反射

### 第四阶段：现代 Java

1. Lambda
2. 方法引用
3. Stream
4. Optional
5. 接口默认方法
6. `var`
7. Records
8. Sealed Classes
9. Pattern Matching
10. Switch Expressions
11. 虚拟线程
12. 模块系统

### 第五阶段：工程化

1. Maven / Gradle
2. Git
3. 单元测试
4. 日志
5. 数据库
6. JDBC
7. HTTP
8. REST API
9. Spring / Spring Boot
10. 容器化与部署

---

# 总结

Java 是一种**静态类型、面向对象为核心、具有自动内存管理和丰富并发能力的通用编程语言**。

它最经典的跨平台机制可以概括为：

```text
Java 源代码
    ↓
编译器 javac
    ↓
JVM 字节码
    ↓
不同平台的 JVM
    ↓
解释执行 / JIT 编译
    ↓
操作系统与 CPU
```

需要牢牢记住以下几个概念：

1. **Java 源文件通常是 `.java`。**
2. **Java 编译后得到 JVM 字节码 `.class`。**
3. **JVM 负责执行 Java 字节码。**
4. **现代 JVM 不只是解释器，还会使用 JIT 等技术进行运行时编译和优化。**
5. **Java 是静态类型语言，不应简单称为“动态语言”。**
6. **Java 以面向对象为核心，但不是严格意义上的纯面向对象语言，因为存在基本数据类型。**
7. **Java 的跨平台能力依赖字节码和不同平台上的 JVM。**
8. **Java SE 是学习 Java 的核心基础平台。**
9. **Java EE 是历史名称，现代企业级规范体系主要使用 Jakarta EE 这一名称。**
10. **Java 采用六个月一次的功能版本发布节奏；截至 2026 年 8 月，Java 26 是最新功能版本，Java 25 是最新 LTS 版本。**

---

## 原稿主要问题清单

| 原稿内容 | 问题 | 修改结果 |
|---|---|---|
| “Java 调用 Linux 内核”解释 Android | 过度简化 | 增加 Android 与标准 Java 的区别 |
| JDK 1.5 于 2005 发布 | 错误 | 改为 Java 5 于 2004 年发布 |
| JDK 1.2 后简单划分六阶段 | 过度概括 | 改为关键版本时间线 |
| JDK 12 后把 Switch Expressions 当作代表性特征 | 版本归属不准确 | 说明 Java 12 预览、Java 14 正式化 |
| JavaEE 仍作为唯一当前名称 | 过时 | 增加 Jakarta EE |
| JDBC 被列为 Java EE 技术 | 容易误导 | 说明 JDBC 属于 Java SE 标准 API |
| Java 是“纯粹的面向对象语言” | 不严谨 | 改为面向对象为核心，并说明基本类型 |
| Java 是“解释型语言” | 错误/过度简化 | 改为字节码 + JVM + 解释器 + JIT |
| “Java 解释器负责将 JVM 代码运行在平台上” | 过时且不完整 | 改为 JVM 执行引擎负责运行 |
| “动态语言” | 概念错误 | 改为静态类型语言，同时说明动态能力 |
| Security Manager 作为现代安全机制 | 已过时 | 说明现代 Java 中已移除 |
| “性能问题几乎可以忽略” | 绝对化 | 改为 JVM 通过 JIT 等技术提升性能 |
| Java 最新版本没有明确更新 | 信息过时 | 增加 Java 25 LTS、Java 26 |
| 缺少 JDK/JRE/JVM 关系 | 教学缺口 | 新增专节 |
| 缺少现代 Java 特性 | 内容缺口 | 增加 Records、Sealed Classes、Pattern Matching、虚拟线程等 |
| 缺少学习路线 | 内容缺口 | 新增后续学习路线 |

---

## 参考资料

- Oracle Java SE Specifications：Java SE 26
- Oracle JDK 26 Release Notes
- Oracle Java SE Core Libraries Documentation
- Oracle Java Language Changes Summary
- OpenJDK JDK 26 Project
