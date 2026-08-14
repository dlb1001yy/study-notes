这份 Java 基础入门文档整体结构清晰、内容翔实，非常适合初学者。我对文档进行了全面的优化与校对：



1. **修正错误与规范格式**：
   - 修正了快捷键错误（将启动运行界面的 `Alt+R` 纠正为 `Win+R`）。
   - 修正了命令缺少空格的拼接错误（如 `javacHelloWorld.java` 修正为 `javac HelloWorld.java`，`javaHelloWorld` 修正为 `java HelloWorld`）。
   - 优化了部分列表编号重复的问题（原文档中有多个 `1、`）。
   - 去除了代码块中的多余空行与杂质注释。
2. **补充缺失/关键内容**：
   - 在 JDK 安装与环境变量配置部分补充了 `JAVA_HOME` 的概念及其核心作用说明。
   - 补充了关于现代化 Java 版本的补充说明（如 JDK 11+ 已移除单独的 JRE 目录及 `CLASSPATH` 默认设置机制）。

以下是优化修改后的完整文档：



# Java基础教程之入门介绍·下

## 1️⃣ JDK安装与配置

要进行Java的程序开发，必须先有Java开发工具包（Java Development Kit，JDK）的支持。本节主要基于JDK 1.8版本来介绍安装等知识，读者朋友可以直接登录 [Oracle官网](https://www.oracle.com/) 去进行下载，也可以在下边链接（包含了JDK 8、11、12版本的安装包）进行资源的快速下载。



> [–来自百度网盘的分享](https://www.google.com/search?q=https://pan.baidu.com/s/1zmvhQDHP3DhFvxoBWzVhRg)
>
> 链接：https://pan.baidu.com/s/1zmvhQDHP3DhFvxoBWzVhRg
>
> 提取码：ubl9

若链接失效，也可以访问CSDN资源使用积分下载：

[JDK-12安装包](https://www.google.com/search?q=https://download.csdn.net/download/LVSONGTAO1225/87997471)

[JDK-11安装包](https://www.google.com/search?q=https://download.csdn.net/download/LVSONGTAO1225/87997476)

[JDK-8安装包](https://www.google.com/search?q=https://download.csdn.net/download/LVSONGTAO1225/87997488)

[JDK-7安装包](https://www.google.com/search?q=https://download.csdn.net/download/LVSONGTAO1225/87997506)



下载好后开始安装，在安装时会提示用户选择JDK的安装目录（如图1），本节将其安装在`D:\MyApp\Java\jdk11.0.4\`目录下，随后会使用此目录配置系统环境变量属性。



但安装JDK时，通常是建议将其安装在C盘或系统所在的磁盘上。这是因为JDK是一个核心开发工具，它包含许多重要的系统文件和配置信息，与操作系统和其他软件紧密关联。将JDK安装在C盘能够确保其与系统的正常运行相互配合。



而另一方面，选择其他盘安装JDK也是可行的。如果你的C盘空间有限或你更喜欢将系统文件和应用程序分散到不同的盘符中，你可以选择将JDK安装在其他盘上。在选择其他盘安装JDK时，需要确保该盘有足够的可用空间，并且注意设置正确的环境变量和路径，以确保系统能够正确地找到JDK并使用它。

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814155847.png)

图1 JDK安装过程



当JDK安装完成后，会出现图2所示页面。

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814155914.png)

图2 JDK安装完成



此时，我们需要对一些操作命令进行配置。对于Java程序开发而言，主要是会使用JDK的“`javac.exe`”（编译器）与“`java.exe`”（解释运行器）两个操作命令。这两个命令所在的路径为：“`D:\MyApp\Java\jdk11.0.4\bin`”。由于这两个命令不属于Windows系统自带命令，所以要想在任意路径下使用，就需要进行路径配置，主要是配置 `PATH` 环境属性。



### 补充概念：JAVA_HOME

在配置 `PATH` 之前，通常建议先新建一个名为 `JAVA_HOME` 的环境变量，指向JDK的安装根目录（例如 `D:\MyApp\Java\jdk11.0.4`）。这样做的优点是：



- 方便后期切换不同的 JDK 版本，只需修改 `JAVA_HOME` 的路径即可。
- 许多第三方 Java 开发工具或框架（如 Tomcat、Maven、Gradle 等）都会默认寻找 `JAVA_HOME` 变量。

具体配置步骤如下：



1. 选择“`此电脑`”（老版本也叫“`计算机`”），右击弹出子菜单后，单击“`属性`”选项，系统会出现设置界面，然后单击打开“`高级系统设置`”（如图3所示），会弹出“`系统属性`”面板；
2. 在“`系统属性`”面板中，选择“`高级`”选项卡，然后选择“`环境变量`”操作，进入“`环境变量`”对话框；
3. 在“`系统变量`”区域，点击“`新建`”，变量名为 `JAVA_HOME`，变量值为 JDK 的安装路径 `D:\MyApp\Java\jdk11.0.4`；
4. 找到“`系统变量`”中的“`Path`”配置，选择“`编辑`”进入编辑环境变量页面（如图4所示）；
5. 在“`编辑环境变量`”操作面板，新建引用项 `%JAVA_HOME%\bin`（若使用JDK 8等早期版本可同时配置 `%JAVA_HOME%\jre\bin`，如图5所示），配置完成后点击“`确定`”逐层返回保存；
6. 配置成功后，启动命令行方式（在“`运行`”界面输入 `cmd`，或者直接使用组合键 `Win+R` 打开运行窗口），输入：`java -version`，能够看到正确的JDK版本输出信息即表示安装配置成功（如图6所示）。

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160023.png)

图3 设置环境变量PATH：步骤1

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160043.png)

图4 设置环境变量PATH：步骤2

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160101.png)

图5 设置环境变量PATH：步骤3

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160123.png)

图6 查看JDK是否成功安装



## 2️⃣ 第一个Java程序：“Hello World!”

定义一个新的文件 `HelloWorld.java` ：



Java

```
public class HelloWorld {
    // 定义一个类
    public static void main(String[] args) {
        // 主方法，一切程序的起点
        System.out.println("Hello World!"); // 在屏幕上打印输出
    }
}
```

需要注意的是文件名称后缀必须是 `*.java`。若发现在编译时找不到文件，可能是因为计算机隐藏了已知的文件扩展名，此时可以在命令行界面先使用 `dir` 命令查看详细文件列表。



在 `*.java` 源程序编写完成后，就可以按照如下步骤进行程序执行：



1. **编译程序**：通过命令行进入程序所在的路径，执行命令 `javac HelloWorld.java`，编译成功后会生成 `HelloWorld.class` 字节码文件；
2. **解释执行程序**：将生成的 `HelloWorld.class` 在JVM上解释执行，执行命令：`java HelloWorld`（如图7，注意不要带 `.class` 后缀）；

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160156.png)

图7 编译和执行程序



下面对案例程序的组成部分分别进行说明：



### 1. 关于类的定义

类是Java中的基本组成元素，所有的Java程序都必须被类所管理，定义类的简单格式如下：



Java

```
[public] class 类名称 {
    // 类体
}
```

在类前面可以有选择性地决定是否需要 `public` 修饰，有 `public` 和没有 `public` 修饰的类分别有各自不同的特征：



- `public class` 定义的类：**类名称必须和文件名称保持严格一致**，否则程序将无法通过编译，并且在一个 `*.java` 源文件中只能有一个 `public class` 定义的类；
- `class` 定义的类：类名称可以和文件名称不一致，在一个 `*.java` 程序中可以同时存在多个 `class` 定义的类，编译之后会生成多个独立的 `*.class` 字节码文件。

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160219.png)

图8 public class 和 class 定义类的区别



**命名规范**：在Java规范中，所有类名称必须符合“大驼峰命名法”（UpperCamelCase），即每个单词的首字母都要大写，例如：`TestDemo`、`MyClass` 等。



> **最佳实践**：虽然在一个 `*.java` 程序中可以同时存在多个 `class` 定义的类，但在实际开发中，建议一个 `*.java` 文件中只包含一个 `public class` 类，这样代码组织更清晰且不易出错。

### 2. 主方法（main方法）

`main()` 方法表示程序的入口，所有的程序代码都由此开始顺序执行。在Java中主方法必须放在类中，其固定定义格式如下：



Java

```
public static void main(String[] args) {
    // 编写程序代码
}
```

在程序中可以看到许多固定单词，比如 `public`、`static`、`void` 等，这些在Java语言中有特殊含义和作用的单词称为“关键字”**或**“保留字”。



### 3. 系统打印输出

在案例中，主方法包含了一条 `System.out.println("Hello World!");` 语句，功能是直接在屏幕上显示输出信息。Java提供的打印输出主要有以下两种语法：



Java

```
// 输出内容后换行
System.out.println("输出内容");

// 输出内容后不换行
System.out.print("输出内容");
```

需要注意的是，Java中的每一条独立语句都**必须使用分号 `;` 结尾**。



## 3️⃣ 环境变量 CLASSPATH

在默认情况下，如果要执行某个 Java 字节码程序（`*.class` 文件），必须进入到该文件所在的目录。例如：程序保存在 `C:\Users\86182\Desktop` 目录中，如果切换到 D 盘目录下执行该程序，系统就会抛出异常，提示找不到或无法加载主类（如图9）。

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160244.png)

图9 在不同目录下执行会报错



若希望在任意目录下都能执行指定目录下的 `*.class` 程序，可以通过配置 `CLASSPATH` 环境变量来解决，其临时设置语法如下：



DOS

```
SET CLASSPATH=*.class文件所在的路径
```

例如，将 `CLASSPATH` 配置到桌面目录：先执行 `SET CLASSPATH=C:\Users\86182\Desktop`，随后在 D 盘路径下再次执行 `java HelloWorld`，程序就能正常运行（如图10）。

![*](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260814160304.png)

图10 设置CLASSPATH后再执行则成功



**`CLASSPATH` 的核心含义**：它指的是 Java 类的加载和运行路径。当用户执行 `java` 命令时，系统会启动一个 JVM 进程，JVM 在运行时会根据 `CLASSPATH` 指定的路径去寻找并加载所需的 `*.class` 类文件。



- **默认机制**：在没有手动设置 `CLASSPATH` 时，其默认值为 `.`（即当前命令行窗口所在的目录）。
- **常规建议**：通常建议将 `CLASSPATH` 设置为 `.`，即 `SET CLASSPATH=.`，保证 JVM 总是优先从当前工作目录下加载类。

如果需要针对系统全局设置 `CLASSPATH` 环境变量：



1. 选择“`此电脑`” -> “`属性`” -> “`高级系统设置`” -> “`环境变量`”；
2. 在“`用户变量`”或“`系统变量`”中点击“`新建`”；
3. 变量名输入 `CLASSPATH`，变量值输入 `.`。

> **提示**：自 JDK 9 开始（以及 JDK 5 后的大多数情况），Java 已经具备了非常完善的默认类加载机制，开发人员通常**无需再手动配置 CLASSPATH** 环境变量。

### PATH 与 CLASSPATH 的对比总结

| **环境变量**  | **作用与定位**                                               | **针对的对象**              | **常用配置值**    |
| ------------- | ------------------------------------------------------------ | --------------------------- | ----------------- |
| **PATH**      | **系统级**环境变量，指示操作系统查找可执行程序（如 `javac.exe`、`java.exe`）的路径 | `.exe` 等操作系统可执行文件 | `%JAVA_HOME%\bin` |
| **CLASSPATH** | **Java应用级**环境变量，指示 JVM 在何处寻找需要加载的字节码文件 | `*.class` 字节码文件与类库  | `.` （当前目录）  |

## 4️⃣ 总结

本文详细介绍了 JDK 的安装与环境变量配置、编写及运行第一个 Java 程序（`Hello World`）、以及环境变量 `PATH` 和 `CLASSPATH` 的区别与作用。



1. **环境搭建**：正确安装 JDK 并配置 `PATH`（及 `JAVA_HOME`），是保证操作系统能够识别 Java 开发命令的前提。
2. **程序编写与运行**：理解 Java 程序的编译（`javac`）与解释执行（`java`）两步流程，掌握 `public class` 的命名规则与主方法 `main` 的格式。
3. **类加载机制**：理解 `CLASSPATH` 如何影响 JVM 寻址 `*.class` 文件，明确 `PATH`（找命令）与 `CLASSPATH`（找类）的本质区别。

掌握了这些核心基础后，即可顺利开启后续 Java 面向对象及高级特性的深入学习。



*本文部分案例及图片来源：《第一行代码JAVA》*