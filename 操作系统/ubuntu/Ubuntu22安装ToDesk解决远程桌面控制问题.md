​

目录

收起

一、安装

1.1 弯路1（该节可直接跳过）

1.2 弯路2

二、 无法显示远程桌面，修改窗口系统

三、查看配置文件，查看密码

四、其他

**一、安装**
--------

> 当前，ToDesk官方网站适用于Ubuntu的Linux客户端最新版本为`V4.7.2.0`  

[ToDesk远程桌面软件-免费安全流畅的远程连接电脑手机​www.todesk.com/linux.html?from=d.liyunzhao.com![](https://pic3.zhimg.com/v2-c7967aeaf10ba38352e0f0a501ed1804_ipico.jpg)](https://link.zhihu.com/?target=https%3A//www.todesk.com/linux.html%3Ffrom%3Dd.liyunzhao.com)

![](https://picx.zhimg.com/v2-05acbfb5e8403eccf1b20c71308d31ed_1440w.jpg)

官网Linux客户端

### **1.1 弯路1（该节可直接跳过）**

> 按照官方的方法下载并安装：  

```text
sudo apt-get install ./todesk-v4.7.2.0-amd64.deb
```

> 提示安装错误：  
> N:由于文件‘/home/loach/todesk-v4.7.2.0-amd64.deb'无法被用户’\_apt‘访问，已脱离沙盒并提权为根用户来进行下载。-pkgAcquire::Run（13：权限不够）  

**解决方式：**

```text
sudo dpkg -i todesk-v4.7.2.0-amd64.deb
```

### **1.2 弯路2**

> 弯路2：成功安装V4.7.2.0版本后，双击打开无显示界面，命令行运行`todesk`也无任何输出。  

**解决方式：** 卸载高版本，安装低版本，打开终端，依次下载、安装、运行。

```text
#卸载：
sudo apt-get remove --purge todesk
# 下载
wget https://dl.todesk.com/linux/todesk_4.1.0_amd64.deb
# 安装
sudo apt-get install ./todesk_4.1.0_amd64.deb
# 运行
todesk
```

友情提示：V4.3.1.0版本与V4.7.2.0版本是同样的问题

![](https://pic4.zhimg.com/v2-80919fccab946c2e6f4aa3a65c5932c1_1440w.jpg)

安装低版本，桌面正常显示软件界面

**二、** 无法显示远程桌面，**修改窗口系统**
--------------------------

> 问题：当前系统并无并无桌面环境，或无显示器，无法显示远程桌面，您需要自行安装X11[桌面环境](https://zhida.zhihu.com/search?content_id=240353055&content_type=Article&match_order=2&q=%E6%A1%8C%E9%9D%A2%E7%8E%AF%E5%A2%83&zhida_source=entity)，或者您仍然可以使用终端、文件传输功能。  

![](https://picx.zhimg.com/v2-712dba6be34708a23f8dea3baf9ac3c1_1440w.jpg)

无法显示远程桌面

> 原因：当前，Todesk只支持X11协议，没有适配最新的Wayland协议，因此需要把窗口系统调整为X11。  

![](https://pic2.zhimg.com/v2-1f529cc129b9d205ec8662d26a9a96c3_1440w.jpg)

窗口系统默认为Wayland

> 解决方法：修改GNOME显示管理器（GDM，GNOME Display Manager）的配置文件`/etc/gdm3/custom.conf`，关闭Wayland，启用X11。  

```text
sudo nano /etc/gdm3/custom.conf
```

![](https://pic2.zhimg.com/v2-412dbc67965ffd92e1b79e1508d12241_1440w.jpg)

修改GNOME显示管理器配置文件

> 将`#WaylandEnable=false`删除前面的注释符#  

![](https://pic4.zhimg.com/v2-4a39dd6cb31c891938364e24d0db0373_1440w.jpg)

关闭Wayland，开启X11

> 依次键入：Ctrl + O，Y，保存，Ctrl + X，退出  
> `reboot`重启系统，并打开设置进行验证修改结果。  

![](https://pic2.zhimg.com/v2-a6759dd95b02643e1b45f160dc9747d9_1440w.jpg)

窗口系统已修改为X11

> 成功远程Ubuntu Desktop  

![](https://picx.zhimg.com/v2-f4f16fbf3d4e62bcbce074609e40eb13_1440w.jpg)

成功远程Ubuntu Desktop

**三、查看配置文件，查看密码**
-----------------

```text
cat /opt/todesk/config/todeskd.conf
```

**几个重要字段**：

*   verion：客户端版本  
    
*   id：设备代码  
    
*   temppassword：临时密码（base64）  
    
*   security：安全密码（base64）  
    

**查看密码：**

```bash
echo -n temppassword/security | base64 -d
```

**四、其他**
--------

> 由于Ubuntu中安装的ToDesk版本太低，只能满足基本的远程控制，许多功能受限，如画面刷新率只有30Hz，好在文件传输等功能是正常的，不影响使用。期待官方或大神们的解决方案。

本文转自 <https://zhuanlan.zhihu.com/p/685002933>，如有侵权，请联系删除。