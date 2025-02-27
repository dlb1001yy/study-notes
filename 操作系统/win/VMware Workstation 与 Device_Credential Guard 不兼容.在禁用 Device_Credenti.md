出现问题的原因：
========

#### 原因一、出现此问题的原因是Device Guard或Credential Guard与Workstation不兼容。

#### 原因二、Windows系统的Hyper-V不兼容导致。

解决方案：
=====

#### 第一步：

**“win+ R“打开运行，输入gpedit.msc，确定打开本地组策略编辑器  
转到本地计算机策略 > 计算机配置 > 管理模板>系统 > Device Guard  
打开 基于虚拟化的安全设置为“已禁用”**  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020240534292.png)  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020240644637.png)  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020240755958.png)

#### 第二步：

**“win+ R“打开运行，输入services.msc，确定打开本地服务 > 找到HV主机服务 > 启动类型设置为“禁用”**  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020240945399.png)  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020241089921.png)  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020241198312.png)

#### 第三步：

**“ 控制面板” >“ 卸载程序” >“ 打开或关闭Windows功能”以关闭Hyper-V，选择不重启**  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020241291080.png)

#### 第四步：

**通过命令关闭Hyper-V（控制面板关闭Hyper-V起不到决定性作用）  
“win+ x”,然后运行以管理员身份运行Windows Powershell (管理员)  
也可以选择“cmd” 以管理员身份运行**

```vbnet
bcdedit /set hypervisorlaunchtype off
```

![技术分享图片](http://image.bubuko.com/info/201912/20191203020241424860.jpg)  
![技术分享图片](http://image.bubuko.com/info/201912/20191203020242013690.png)

#### 第五步：

**重启电脑**

本文转自 <https://www.cnblogs.com/navysummer/p/12792401.html>，如有侵权，请联系删除。