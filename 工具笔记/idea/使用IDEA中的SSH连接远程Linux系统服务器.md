# 使用IDEA中的SSH连接远程Linux系统服务器

有时候，我们并不想打开或者不断切换第三方的SSH连接工具，在IDEA中写代码，并且在IDEA中执行Linux命令操作远程服务器挺好的。IDEA为我们提供了SSH连接的相关功能：

第一步，打开File——>Settings

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/64a8067c564c988b1917cd6ac90ff809.png)


第二步，在Tools面板下的SSH Configurations中创建Linux服务器连接，输入用户名和登录密码。

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/9976d5067445003f046c5c7d3019608a.png)

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/cee38668aa391f2abfa204795054a108.png)

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20458fc08c78dd9fd74c56e741299cb5.png)

第三步，在SSH Terminal面板中配置默认打开连接

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b4dd1c4927a79c47d5f0c3d4a0bcb185.png)

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/4f1b0b80cfbb7da9d498165f66e97b89.png)

第四步，在菜单条中选择Tools，然后选择Start SSH Session...开启连接会话。就可以在IDEA窗口的最下方的Terminal面板中看到打开的连接了，就可以执行Linux命令了。

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/aff73a0c7d45dcddf316b48507e64d85.png)

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/c6497a89922f0f6edd0e71d1aee6291c.png)