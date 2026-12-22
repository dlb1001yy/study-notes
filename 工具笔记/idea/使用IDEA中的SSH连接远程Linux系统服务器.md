# 使用IDEA中的SSH连接远程Linux系统服务器

有时候，我们并不想打开或者不断切换第三方的SSH连接工具，在IDEA中写代码，并且在IDEA中执行Linux命令操作远程服务器挺好的。IDEA为我们提供了SSH连接的相关功能：

第一步，打开File——>Settings

![在这里插入图片描述](../../Typora-Images/external/2687b8d14a460d84.png)


第二步，在Tools面板下的SSH Configurations中创建Linux服务器连接，输入用户名和登录密码。

![在这里插入图片描述](../../Typora-Images/external/84d02b0c7a93294a.png)

![在这里插入图片描述](../../Typora-Images/external/fa8c4ef8f06f5005.png)

![在这里插入图片描述](../../Typora-Images/external/8cfe0022e292dfb1.png)

第三步，在SSH Terminal面板中配置默认打开连接

![在这里插入图片描述](../../Typora-Images/external/02dae877eb37fd3e.png)

![在这里插入图片描述](../../Typora-Images/external/863e319010ded74a.png)

第四步，在菜单条中选择Tools，然后选择Start SSH Session...开启连接会话。就可以在IDEA窗口的最下方的Terminal面板中看到打开的连接了，就可以执行Linux命令了。

![在这里插入图片描述](../../Typora-Images/external/74bcc58cac4a34de.png)

![在这里插入图片描述](../../Typora-Images/external/e99a6399ca146160.png)