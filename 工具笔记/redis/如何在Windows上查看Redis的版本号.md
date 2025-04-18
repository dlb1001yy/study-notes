# 如何在Windows上查看Redis的版本号

- Redis是一个高效的开源内存数据存储系统，常用于缓存、消息传递和会话管理等领域。在使用Redis时，了解其版本号是非常重要的。本文将介绍如何在Windows操作系统上简单快速地查看Redis的版本号。

  **方法一：通过Redis命令行查看版本号**

  Redis提供了一个命令行工具redis-cli，可以直接在Windows系统上执行该工具来查看Redis的版本号。以下是具体操作步骤：

  打开Windows命令提示符（CMD）。

  切换到Redis安装目录，例如：`cd C:\Redis`

  执行命令`redis-cli.exe -v`

  执行完以上命令后，命令行工具将输出Redis的版本号，例如：

  ```
  Redis server v=6.0.10 sha=00000000:0 malloc=jemalloc-5.1.0 bits=64
  ```

  **方法二：通过配置文件查看版本号**

  Redis的配置文件redis.conf中存储了Redis的各种配置信息，包括版本号。以下是具体操作步骤：

  定位到Redis的安装目录。

  在安装目录中找到redis.conf文件，用文本编辑器打开。

  在打开的配置文件中查找版本号信息。

  在redis.conf文件中，可以找到包含"version"关键字的行，该行即为Redis的版本号信息。例如：`Redis version`

  Redis 4.0以前的版本使用的是xxx，从Redis 4.0开始使用的是yyy version xxx

  **方法三：通过Redis Desktop Manager查看版本号**

  Redis Desktop Manager是一个图形界面的Redis管理工具，它可以在Windows上运行。通过Redis Desktop Manager，可以轻松查看Redis的版本号。以下是具体操作步骤：

  打开Redis Desktop Manager应用程序。

  连接到Redis服务器。

  在Redis Desktop Manager的界面中，可以直接看到Redis的版本号信息。

  **方法四：通过Redis命令查看版本号**

  Redis提供了INFO命令，可以通过该命令查看Redis的各种信息，包括版本号。以下是具体操作步骤：

  打开Windows命令提示符（CMD）。

  切换到Redis安装目录，例如：`cd C:\Redis`

  执行命令`redis-cli.exe`进入Redis命令行界面。

  在命令行界面中执行命令`INFO`

  命令执行完后，会输出Redis的各种信息，其中包括版本号。

  **方法五：通过Registry Editor查看版本号**

  在Windows系统中，Redis的版本号也可以通过Registry Editor（注册表编辑器）来查看。以下是具体操作步骤：

  按下Win+R组合键打开运行窗口。

  输入`regedit`打开Registry Editor。

  在Registry Editor中，依次展开以下路径：

  ```
  HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Redis
  ```

  在Redis键下，可以找到名为"Version"的键，该键的值即为Redis的版本号。

  **总结**

  在Windows上查看Redis的版本号有多种简单方法可供选择。通过Redis命令行、配置文件、Redis Desktop Manager、Redis命令或Registry Editor都可以轻松获取Redis的版本号。根据实际情况选择合适的方法来查看Redis的版本号，有助于确保系统正常运行并及时了解Redis的新功能和改进。