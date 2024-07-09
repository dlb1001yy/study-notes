# 深度解析CompletableFuture

## 目录

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/f7246b600c33874428b6dad5e3d9ccf4d62aa008.jpeg)

## 概述

### 介绍

上文我们可知：`CompletableFuture` 是 Java 8 引入用于支持异步编程和非阻塞操作的类。对于没有使用过`CompletableFuture`通过它这么长的名字就感觉到一头雾水，那么现在我们来一起解读一下它的名字。

- Completable：可完成
- Future：未来/将来

这两个单词体现了它设计的目的：提供一种可完成的异步计算。

### 身世

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/267f9e2f07082838944f2143094fbc0c4d08f10f.jpeg)

接下来我将详细介绍`CompletableFuture`的实现。

## `Future`接口

`CompletableFuture`实现自JDK 5出现的`Future`接口，该接口属于`java.util.concurrent`包，这个包提供了用于并发编程的一些基础设施，其中就包括 `Future` 接口。`Future`接口的目的是表示异步计算的结果，它允许你提交一个任务给一个 Executor（执行器），并在稍后获取任务的结果。尽管 Future 提供了一种机制来检查任务是否完成、等待任务完成，并获取其结果，但它的设计也有一些局限性，比如无法取消任务、无法组合多个任务的结果等。

`Future`接口为`CompletableFuture`提供了以下功能：

1. **异步任务的提交**：通过`Future`的接口，可以提交异步任务，并在稍后获取任务的结果，这是 Future 接口最基本的功能之一。

```java
CompletableFuture<String> future = CompletableFuture.supplyAsync(() -> "Hello");
```

1. **检查任务完成状态**： 使用 isDone 方法可以检查任务是否已经完成。

```java
boolean isDone = future.isDone();
```

1. **等待任** **务完成：** 通过get方法，阻塞当前线程，直到异步任务完成并获取其结果。

```java
System.out.println("main Thread"); 
//开启异步线程 
CompletableFuture<String> future = CompletableFuture.supplyAsync(() -> "Hello"); 
//阻塞异步线程执行完成 
String result = future.get();
```

1. **取消任务：** 通过 `cancel` 方法，你可以尝试取消异步任务的执行。这是 `Future` 接口的一项功能，但在实际使用中，由于限制和不确定性，这个方法并不总是能够成功取消任务。

```java
boolean canceled = future.cancel(true);
```

## CompletionStage接口

`CompletableFuture`同时也实现自`CompletionStage`接口，`CompletionStage` 接口是 Java 8 中引入的，在`CompletableFuture`中用于表示一个步骤，这个步骤可能是由另外一个CompletionStage触发的，随当前步骤的完成，可以触发其他CompletionStage的执行。`CompletableFuture` 类实现了 `CompletionStage` 接口，因此继承了这些功能。以下是 `CompletionStage` 为 `CompletableFuture` 提供的一些关键功能：

**1、链式操作**：CompletionStage 定义了一系列方法，如 thenApply, thenAccept, thenRun，允许你在一个异步操作完成后，基于其结果进行进一步的操作。

```java
CompletableFuture<String> future = CompletableFuture.supplyAsync(() -> "Hello");  
CompletableFuture<Integer> lengthFuture = future.thenApply(String::length);
```

**2、组合多个阶段**：`CompletionStage` 提供了 `thenCombine`, `thenCompose`, `thenAcceptBoth` 等方法，用于组合多个阶段的结果，形成新的 `CompletionStage`。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b17eca8065380cd78b751cc10e92b83958828192.jpeg)

**3、异常处理**：`CompletionStage` 提供了一系列处理异常的方法，如 `exceptionally`, `handle`，用于在异步计算过程中处理异常情况。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/faf2b2119313b07edaadf720a301842e96dd8ced.jpeg)

**4、顺序执行**：`thenApply`, `thenAccept`, `thenRun` 等方法可以用于在上一个阶段完成后执行下一个阶段，形成顺序执行的链式操作。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/c995d143ad4bd11376c6a68cf579b1024afb0563.jpeg)

## CompletableFuture-tryFire

`tryFire` 方法是 `CompletableFuture` 内部的一个关键方法，用于尝试触发异步操作链中的下一个阶段。这个方法的主要作用是在合适的时机执行异步操作链中的后续阶段，将计算结果传递给下一个阶段。

为什么先介绍这个方法呢？因为这个方法的大部分API都是基于该方法的基础上实现的。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/4610b912c8fcc3cebbcb72803d93c385d53f2059.jpeg)

**1、触发方式（** **mode** **）：**

- **tryFire** 方法接收一个 **mode** 参数，表示触发的方式。常见的触发方式包括同步触发（**SYNC**）、异步触发（**ASYNC**）以及嵌套触发（**NESTED**）。

**2、触发下一个阶段：**

- 在 **tryFire** 方法中，通过 **next** 字段获取下一个阶段的引用，然后调用下一个阶段的 **tryFire** 方法，将当前阶段的计算结果传递给下一个阶段。

**3、递归触发：**

- **tryFire** 方法可能会递归调用下一个阶段的 **tryFire** 方法，以确保整个异步操作链中的阶段能够依次触发。这个递归调用保证了异步操作链的串联执行。

**4、触发逻辑的条件判断：**

- **tryFire** 方法中通常还包含一些条件判断，用于确定是否应该触发后续的操作。例如，可能会检查当前阶段的状态，如果满足触发条件，则继续触发。

总体而言，tryFire 方法是 `CompletableFuture` 异步操作链中触发后续阶段的核心方法。通过递归调用，它实现了异步操作链的顺序执行，确保了各个阶段按照期望的顺序执行，并将计算结果传递给下一个阶段。

## CompletableFuture结构

### 字段和常量定义

#### 字段定义

- result：存储异步计算的结果
- stack：存储观察者链
- NEXT：异步调用链中观察者链的管理

#### 常量定义

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/a08b87d6277f9e2f38543c14b0e6fc29b999f3a8.jpeg@f_auto)

这三个变量用于`Completion`类中`tryFire`方法的标志，表示不同的触发模式。

- **SYNC**:表示同步触发（默认触发方式），即当前计算完成后直接执行后续的操作。适用于当前计算的结果已经准备好并且可以直接进行下一步操作的情况。
- **AYSNC**:表示异步触发，当前计算完成后将后续的操作提交到异步线程池中执行。即当前计算完成后将后续的操作提交到异步线程池中执行。适用于需要在不同线程上执行后续操作的情况。
- **NESTED**:嵌套触发，通常表示当前阶段的触发是由另一个阶段触发的，因此无需再次触发后续操作。在某些情况下，可能会避免重复触发。

### 内部类定义

`CompletableFuture` 类包含多个内部类，这些内部类用于为`CompletableFuture`提供不同的API而设计的，用于异步编程中的不同阶段和操作。

常用内部类列举：

**1、UniCompletion**、**BiCompletion**：

- `UniCompletion` 和 `BiCompletion` 是用于表示异步操作链中的单一阶段和二元阶段的基础抽象类。它们提供了一些通用的方法和字段，用于处理阶段之间的关系，尤其是观察者链的构建和触发。

**2、UniApply**、**UniAccept**、**UniRun**：

- `UniApply`、`UniAccept` 和 `UniRun` 是 `UniCompletion` 的具体子类，分别用于表示异步操作链中的 `thenApply`、`thenAccept` 和 `thenRun` 阶段。它们实现了具体的 tryFire 方法，用于触发阶段的执行。

**3、BiApply**、**BiAccept**、**BiRun**：

- `BiApply`、`BiAccept` 和 `BiRun` 是 `BiCompletion` 的具体子类，分别用于表示异步操作链中的 `thenCombine`、`thenAcceptBoth` 和 `runAfterBoth` 阶段。它们同样实现了具体的 tryFire 方法。

**4、OrApply**、**OrAccept**、**OrRun**：

- `OrApply`、`OrAccept` 和 `OrRun` 是 `BiCompletion` 的另一组具体子类，用于表示异步操作链中的 `applyToEither`、`acceptEither` 和 `runAfterEither` 阶段。同样，它们实现了具体的 tryFire 方法。

**5、Async**：

- `Async` 是 `CompletableFuture` 内部用于表示异步操作的标志类，用于表示某个阶段需要异步执行。例如，在调用 `supplyAsync`、`runAsync` 等方法时，会生成一个带有 Async 标志的阶段。

  

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/80cb39dbb6fd526630093ab61fce8226d5073651.jpeg)

## 异步编程模型

### 状态转换

```java
volatile Object result;       
// Either the result or boxed AltResult volatile Completion stack;    
// Top of Treiber stack of dependent actions
```

在`CompletableFuture`中定义了两个属性：result、stack，result用于表示执行的结果或异常，stack用于表示执行完当前任务后触发的其他步骤。

CompletableFuture中包含两个字段：**result**和**stack**。result用于存储当前CF的结果，stack（Completion）表示当前CF完成后需要触发的依赖动作（Dependency Actions），去触发依赖它的CF的计算，依赖动作可以有多个（表示有多个依赖它的CF），以栈（Treiber stack）的形式存储，stack表示栈顶元素。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/0b46f21fbe096b634915af8fa2e59249e9f8acc1.jpeg)

图10 CF基本结构

这种方式类似“观察者模式”，依赖动作（Dependency Action）都封装在一个单独Completion子类中。下面是Completion类关系结构图。CompletableFuture中的每个方法都对应了图中的一个Completion的子类，Completion本身是**观察者**的基类。

- UniCompletion继承了Completion，是一元依赖的基类，例如thenApply的实现类UniApply就继承自UniCompletion。
- BiCompletion继承了UniCompletion，是二元依赖的基类，同时也是多元依赖的基类。例如thenCombine的实现类BiRelay就继承自BiCompletion。

引用自美团技术。

在 `CompletableFuture` 中，`Completion` 对象表示当前的异步操作，它是被观察者。stack 中存储的是后续的步骤对象，这些对象充当观察者的角色。当当前的异步操作执行完成后，会通知 stack 中的观察者获取执行结果。

这种设计允许异步操作的串联，每个步骤都对应一个 `Completion` 对象，形成了观察者链。当一个异步操作完成时，它会逐一触发 stack 中的观察者对象执行相应的回调函数，实现了链式的异步操作。这个机制是 `CompletableFuture` 强大异步编程模型的核心之一。

为印证以上结论，我们来看个例子，追踪下源码：

例子：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/18d8bc3eb13533fa5229bd5e0705e81240345b02.jpeg)

以JDK 11为例

源码：

在`CompletableFuture`的`thenAccept`方法中直接调用了`uniAcceptStage`方法，该方法入参是线程池对象和JDK 8出现的函数式接口Consumer，即上文中的`result -> {System.out.println("Result: " + result);})`，这段代码的作用是获取到上一阶段的计算结果后，将计算结果传递给消费者操作f，在`thenAccept`方法中将f转换成一个新的`CompletableFuture`，将uniAccept推入观察者链中，来表示一个新的`thenAccept`阶段。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b7fd5266d01609240f52e1e47bd120f7e7cd3439.jpeg)

以下代码是将给定的`Completion`对象推入观察者链：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/0ff41bd5ad6eddc434382c75890da3f050663340.jpeg)

**前提：判断观察者链是否被其他线程修改是通过被保持线程可见性的类、关键字修饰的。JDK 8使用的是**`volatile`**关键字实现简单的变量的原子性和线程可见性。在JDK 11中的**`CompletableFuture`**使用的是**`VarHandle`**类型定义。**

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/9d82d158ccbf6c81b24dadad13e8a43832fa4064.jpeg)

## CompletableFuture线程池

`CompletableFuture` 类在执行异步操作时，默认使用 `ForkJoinPool.commonPool()` 作为线程池。这是一个共享的线程池，通常是一个守护线程池，适用于执行异步任务。该线程池的特性包括自动管理线程数量、支持工作窃取（work-stealing）等。

如果你想要使用自定义的线程池，可以通过传递 Executor 对象作为参数来创建 `CompletableFuture` 实例。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/3ac79f3df8dcd10003d58b72dd5d521db8122f7f.jpeg)

### 默认线程池

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/37d12f2eb9389b504d966b4b2ae3f0d0e6116ea5.jpeg)

以上是使用默认线程池的相关代码逻辑，我们来看一下源码：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/cb8065380cd7912330ff5f3d1de24c8fb3b78044.jpeg)

public Executor defaultExecutor() { return ASYNC_POOL;}

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/1b4c510fd9f9d72a9df9ab6b7bfc3d39359bbb0f.jpeg)

`ASYNC_POOL`中使用了默认的ForkJoinPool去开启一个线程池。

### 自定义线程池

在`CompletableFuture`中提供了使用自定义线程池的方法，方法中需要传入一个线程池的接口对象，那么我们就可以传入任何一个实现自`Executor`接口的线程池。

以下是基于Spring Framework中的线程池实现的异步操作：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/8326cffc1e178a822b06e09047d56680a977e828.jpeg)

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/d043ad4bd11373f0c86585f514d95ef6faed0461.jpeg)

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/0d338744ebf81a4c2d4cd25967fc7554242da603.jpeg)

### 并发控制

`CompletableFuture` 默认使用共享线程池： `ForkJoinPool.commonPool()` 作为线程池，通过工作窃取算法提高了任务的并行度，同时使用`VarHandle`、`volatile`来保证线程间的可见性和原子操作，以上保证了线程安全和高可用。