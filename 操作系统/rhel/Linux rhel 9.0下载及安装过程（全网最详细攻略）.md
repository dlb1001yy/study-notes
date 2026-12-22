 

### 1.建议从百度链接或迅雷链接下载rhel 9.3的镜像文件

#### 后期有连载文章：链接

### 2.rhel 9.0 虚拟机安装过程

![](../../Typora-Images/external/5006e9198bfbb6cb.png)

#####        点击创建新的虚拟机

![](../../Typora-Images/external/3911cadaa6fb46d8.png)

##### 选择典型

##### ![](../../Typora-Images/external/0f10d0f3651ebc3f.png)点击安装程序映像文件（iso）

![](../../Typora-Images/external/bdeb9a24aad72f0f.png)

##### 选择Linux系统，选择安装版本Red Hat Enterpries Linux 9 x64位

![](../../Typora-Images/external/716459c520998f5c.png)

##### 修改主机名和安装位置(选择自己能找到的位置)

##### ![](../../Typora-Images/external/6daacb8727751a50.png)修改磁盘大小（推荐20-100GB）选择将磁盘划分多个文件

![](../../Typora-Images/external/f53c5b2d84a56c98.png)

##### 按照图片更改设置（推荐，可更改CPU数量等按照自己需求设置）

![](../../Typora-Images/external/d2ef365394058b94.png)

##### 虚拟机就安装好了

### 3.正式安装rhel9

##### ![](../../Typora-Images/external/36cedfdf59e7f5b7.png)点击编辑虚拟机设置

##### ![](../../Typora-Images/external/1a94670fe44b6ac2.png)点击硬件，再点击CD/DVD(SATA)保证是Linux系统的镜像文件（一般分为rhel和CentOS）

![](../../Typora-Images/external/a8a7b721b6f9dad5.png)

##### 点击常规，查看客户机操作系统是否为Linux系统，再查看版本号是否为Red Hat Enterpries Linux 9 x64位（否则本地网络无法连接）

![](../../Typora-Images/external/390b7ba18d667c5e.png)

##### 点击网络适配器，选择主机模式

![](../../Typora-Images/external/e894a1a43c9b9b13.png)

##### 点击高级，在固件类型栏选择UEFI（不同固件类型有不同的镜像文件分为后缀为Boot.iso,DVD.iso）

![](../../Typora-Images/external/5f1f638d0062fc9e.png)

![](../../Typora-Images/external/e4920ecf681c3eb9.png)

##### 点击开启此虚拟机

![](../../Typora-Images/external/729be3842ca2e061.png)

##### 点击屏幕，选择install Red Hat Enterpries Linux 9.3

![](../../Typora-Images/external/d7546c3bdc3387cc.png)

##### 持续等待此页面，选择所需要的的语言，点击继续

![](../../Typora-Images/external/de181079b146baaf.png)

##### 来到此界面

##### ![](../../Typora-Images/external/12ebc1c54935e2c8.png)

##### 点击安装源，查看是否是此界面，是，则点击完成

##### ![](../../Typora-Images/external/87e0d3e6068ef697.png)

##### 如果是此界面，自动选择红帽，则表示安装了红帽（red hat官网的要钱版本的镜像，需要激活码，并注测【解决方法：在下面的3.1若需要安装red hat官网的要钱版本的镜像】），点击完成

![](../../Typora-Images/external/de181079b146baaf.png)

#####  点击软件选择（S）

![](../../Typora-Images/external/94c965da2c198236.png)

##### 选择带GUI的服务器，点击完成

![](../../Typora-Images/external/e7a6711ad5b5ea9e.png)

##### 点击网络和主机名（N）

![](../../Typora-Images/external/56b07a7a65b3c2b5.png)

##### 查看是否是此界面（若没有任何网络,解决方案：在下面3.2没有任何网络的解决方案）

![](../../Typora-Images/external/e7a6711ad5b5ea9e.png)

##### 点击创建root密码

![](../../Typora-Images/external/bcb2ac1f3e0dadb7.png)

根据页面提示完成密码，确认密码，点击允许root用户进行SSH登录，点击两次确定

![](../../Typora-Images/external/e7a6711ad5b5ea9e.png)

##### 点击创建用户（u）

![](../../Typora-Images/external/db338d62ef527abc.png)

##### 根据系统提示完成新用户的创建（可自行设置，可不搞），点击两次确定

![](../../Typora-Images/external/e7a6711ad5b5ea9e.png)

##### 点击安装目的地

![](../../Typora-Images/external/54420dd96fa3ab34.png)

##### 点击虚拟磁盘，再点击添加磁盘（A），最后点击自定义,立马快速点击两次完成

![](../../Typora-Images/external/59e7d66ada6244d0.png)

![](../../Typora-Images/external/2b319335f9973eb7.png)

##### 可按照图片设置（先点击“点击这里自动创建他们”，点击左下角的+号进行挂载点添加，-号则是删除挂载点，点击挂载点可进行期望容量改变）【大佬可自行更改挂载内容】，点击两次完成

![](../../Typora-Images/external/b0391a18b0dfd4fc.png)

##### 弹出此界面，点击接受更改

### 4.最后界面图：

![](../../Typora-Images/external/33e1f0a99eeac57a.png)

##### 点击开始安装

##### 注：没有任何红色标识，则完成

![](../../Typora-Images/external/e5b6be1c03b62559.png)

##### 等待完成（时间会长一点：一般5~20分钟）

![](../../Typora-Images/external/318abca55dde3536.png)

##### 重新启动系统，再重新打开虚拟机

![](../../Typora-Images/external/e7d1ebaa017331fe.png)

##### 点击开始配置

##### ![](../../Typora-Images/external/914a353c3d6f25d5.png)

##### 前进

![](../../Typora-Images/external/f2c6034073139b2d.png)

##### 可输入可不输入，点击前进

![](../../Typora-Images/external/4037fa44756f0893.png)

##### 点击设置密码，确认密码，点击前进

![](../../Typora-Images/external/c57da99a67897248.png)

##### 点击活动，就可开始正式使用nstall Red Hat Enterpries Linux 9.3

### 3.1若需要安装red hat官网的要钱版本的镜像

![](../../Typora-Images/external/e7a6711ad5b5ea9e.png)

##### 点击连接到红帽

![](../../Typora-Images/external/495e11d7be851ffe.png)​

##### 点击激活码（K），按照提示输入

##### 注：接下来操作与上面别无二致

### 3.2没有任何网络的解决方案

![](../../Typora-Images/external/bce5932c981ff7e9.png)​

##### 点击VMware Worksation栏编辑下的虚拟网络编辑器（N）

![](../../Typora-Images/external/0cb487c3c0b2391f.png)​

##### 出现此见界面，点击更改设置后弹出虚拟网络编辑器（N）需要更改主机设置，点击是

![](../../Typora-Images/external/2468fd4efb22e402.png)​

##### 按照图片上进行设置（子网IP地址）
