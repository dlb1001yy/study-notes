# nohup启动jar包：完整代码示例

更新：2023-05-19 08:31

### 一、nohup启动jar包命令

nohup是一个命令，用于在服务器后台运行进程。下面是nohup启动jar包的命令:

```
nohup java -jar /path/to/your/jar/file.jar &
```

其中，/path/to/your/jar/file.jar表示你的jar包路径，&表示让进程在后台运行。

这个命令的好处在于，当你退出终端或关闭SSH连接时，进程仍然在后台运行，不受终端的影响。

### 二、nohup命令启动jar

下面是nohup命令启动jar的完整示例代码：

```
nohup java -jar /path/to/your/jar/file.jar &
```

这个命令可以在后台运行你的jar包。

### 三、nohup启动jar包乱码

如果你在使用nohup启动jar包时遇到了乱码的问题，可以修改locale设置。下面是修改locale设置的命令：

```
export LC_CTYPE=en_US.UTF-8
```

将en_US.UTF-8替换成你的本地语言环境，这样就可以解决乱码问题。

### 四、nohup启动jar包与tomcat

如果你的jar包需要与tomcat一起运行，可以通过以下命令启动：

```
nohup java -jar /path/to/your/jar/file.jar --server.port=8080 &
```

--server.port=8080可以替换成你需要的端口号。

### 五、nohup启动jar

下面是nohup启动jar的代码示例：

```
nohup java -jar /path/to/your/jar/file.jar &
```

这样，你的jar包就会在后台运行。

### 六、nohup启动jar包设置不打印日志

如果你不想让nohup启动的jar包打印日志，可以通过以下命令启动：

```
nohup java -jar /path/to/your/jar/file.jar >/dev/null 2>&1 &
```

这个命令将标准输出和标准错误输出都定向到了/dev/null，这样就不会打印日志了。

### 七、nohup启动jar包不输出日志

如果你的jar包在启动时输出了太多的日志，可以通过以下命令不输出日志：

```
nohup java -jar /path/to/your/jar/file.jar >/dev/null 2>&1 &
```

这个命令将标准输出和标准错误输出都定向到了/dev/null，这样就不会输出日志了。

### 八、linux启动jar包

在Linux系统中，启动jar包也很简单。下面是启动jar包的命令：

```
java -jar /path/to/your/jar/file.jar &
```

将上面的命令添加nohup即可在后台运行：

```
nohup java -jar /path/to/your/jar/file.jar &
```

### 九、nohup命令启动jar包

nohup命令在启动jar包时也非常有用。下面是nohup命令启动jar包的代码：

```
nohup java -jar /path/to/your/jar/file.jar &
```

这个命令可以将你的jar包在后台运行，不受终端的影响。