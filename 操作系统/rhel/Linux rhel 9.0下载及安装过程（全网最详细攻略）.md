 

### 1.建议从百度链接或迅雷链接下载rhel 9.3的镜像文件

#### 后期有连载文章：链接

### 2.rhel 9.0 虚拟机安装过程

![](https://i-blog.csdnimg.cn/direct/3fd31dd319ba4b5386595bed3feb17d2.png)

#####        点击创建新的虚拟机

![](https://i-blog.csdnimg.cn/direct/f23b4670278246eeb40d8404d905e164.png)

##### 选择典型

##### ![](https://i-blog.csdnimg.cn/direct/40fda12063e045bcbfe9274701ad95fa.png)点击安装程序映像文件（iso）

![](https://i-blog.csdnimg.cn/direct/dc3caf5d52b54d039f03e538c579a77b.png)

##### 选择Linux系统，选择安装版本Red Hat Enterpries Linux 9 x64位

![](https://i-blog.csdnimg.cn/direct/967cf9d6c1074df8bbbfad6b80611fb2.png)

##### 修改主机名和安装位置(选择自己能找到的位置)

##### ![](https://i-blog.csdnimg.cn/direct/32805c85b1624af285f9ef389ddafe29.png)修改磁盘大小（推荐20-100GB）选择将磁盘划分多个文件

![](https://i-blog.csdnimg.cn/direct/70f18c8570f54fc394413d4d1e519891.png)

##### 按照图片更改设置（推荐，可更改CPU数量等按照自己需求设置）

![](https://i-blog.csdnimg.cn/direct/cb4f66b5e11c497a8290fe3e1655da12.png)

##### 虚拟机就安装好了

### 3.正式安装rhel9

##### ![](https://i-blog.csdnimg.cn/direct/212f22f72f434bff864ac28f021401fc.png)点击编辑虚拟机设置

##### ![](https://i-blog.csdnimg.cn/direct/fa677d78e81a4d91baada49d8f9c7786.png)点击硬件，再点击CD/DVD(SATA)保证是Linux系统的镜像文件（一般分为rhel和CentOS）

![](https://i-blog.csdnimg.cn/direct/328067ff01cf47b191852c7214f6ff69.png)

##### 点击常规，查看客户机操作系统是否为Linux系统，再查看版本号是否为Red Hat Enterpries Linux 9 x64位（否则本地网络无法连接）

![](https://i-blog.csdnimg.cn/direct/73400e49d933494db6f6a0164c7ce016.png)

##### 点击网络适配器，选择主机模式

![](https://i-blog.csdnimg.cn/direct/7540341a138c4526801d9d8c22d3e878.png)

##### 点击高级，在固件类型栏选择UEFI（不同固件类型有不同的镜像文件分为后缀为Boot.iso,DVD.iso）

![](https://i-blog.csdnimg.cn/direct/067f0b757c9942bd8eae8eb8455b420f.png)

![](https://i-blog.csdnimg.cn/direct/9e5866547c424bde992872291b22e0b0.png)

##### 点击开启此虚拟机

![](https://i-blog.csdnimg.cn/direct/6b0676d683f945e386ab706f625ab5f8.png)

##### 点击屏幕，选择install Red Hat Enterpries Linux 9.3

![](https://i-blog.csdnimg.cn/direct/f1b0d8494e164d4688560e509d514891.png)

##### 持续等待此页面，选择所需要的的语言，点击继续

![](https://i-blog.csdnimg.cn/direct/bc28acd914314b48acd6df3b2ce58450.png)

##### 来到此界面

##### ![](https://i-blog.csdnimg.cn/direct/b3af12bdf99f483f91ce864f6a845432.png)

##### 点击安装源，查看是否是此界面，是，则点击完成

##### ![](https://i-blog.csdnimg.cn/direct/2bd6593834b043e69e4b0cb26dffff84.png)

##### 如果是此界面，自动选择红帽，则表示安装了红帽（red hat官网的要钱版本的镜像，需要激活码，并注测【解决方法：在下面的3.1若需要安装red hat官网的要钱版本的镜像】），点击完成

![](https://i-blog.csdnimg.cn/direct/bc28acd914314b48acd6df3b2ce58450.png)

#####  点击软件选择（S）

![](https://i-blog.csdnimg.cn/direct/7cffc1f9552b41e499cb674a1be9eb91.png)

##### 选择带GUI的服务器，点击完成

![](https://i-blog.csdnimg.cn/direct/cb61ee0b6d7149838235996b41225434.png)

##### 点击网络和主机名（N）

![](https://i-blog.csdnimg.cn/direct/2deb04437d7846858176a1f11021566e.png)

##### 查看是否是此界面（若没有任何网络,解决方案：在下面3.2没有任何网络的解决方案）

![](https://i-blog.csdnimg.cn/direct/cb61ee0b6d7149838235996b41225434.png)

##### 点击创建root密码

![](https://i-blog.csdnimg.cn/direct/c43b0176cf8642f388ca72e071293870.png)

根据页面提示完成密码，确认密码，点击允许root用户进行SSH登录，点击两次确定

![](https://i-blog.csdnimg.cn/direct/cb61ee0b6d7149838235996b41225434.png)

##### 点击创建用户（u）

![](https://i-blog.csdnimg.cn/direct/950eae831ebb4056978240b4abafb284.png)

##### 根据系统提示完成新用户的创建（可自行设置，可不搞），点击两次确定

![](https://i-blog.csdnimg.cn/direct/cb61ee0b6d7149838235996b41225434.png)

##### 点击安装目的地

![](https://i-blog.csdnimg.cn/direct/5c27d51f20ab427f9c1d1f8947ba04ea.png)

##### 点击虚拟磁盘，再点击添加磁盘（A），最后点击自定义,立马快速点击两次完成

![](https://i-blog.csdnimg.cn/direct/27901fbc387544f3906b088a968600db.png)

![](https://i-blog.csdnimg.cn/direct/8352572b3fd54f4da90b6ab6d420420f.png)

##### 可按照图片设置（先点击“点击这里自动创建他们”，点击左下角的+号进行挂载点添加，-号则是删除挂载点，点击挂载点可进行期望容量改变）【大佬可自行更改挂载内容】，点击两次完成

![](https://i-blog.csdnimg.cn/direct/cb5247d899904dcaae6dfdb93758222d.png)

##### 弹出此界面，点击接受更改

### 4.最后界面图：

![](https://i-blog.csdnimg.cn/direct/342f8125c38a4311b171925186a6d8d4.png)

##### 点击开始安装

##### 注：没有任何红色标识，则完成

![](https://i-blog.csdnimg.cn/direct/350c38de018a4a22a45a2461847ef67a.png)

##### 等待完成（时间会长一点：一般5~20分钟）

![](https://i-blog.csdnimg.cn/direct/7c30d72c7fb144f2b3c24eb2d40d4612.png)

##### 重新启动系统，再重新打开虚拟机

![](https://i-blog.csdnimg.cn/direct/e175b32cc9084cd299524067cc481b45.png)

##### 点击开始配置

##### ![](https://i-blog.csdnimg.cn/direct/b8871e340257463eba4f086c7a40d4f8.png)

##### 前进

![](https://i-blog.csdnimg.cn/direct/edee974a3e424aa281c01d948c06c747.png)

##### 可输入可不输入，点击前进

![](https://i-blog.csdnimg.cn/direct/42bde0a15f0f402187fefa34185c6283.png)

##### 点击设置密码，确认密码，点击前进

![](https://i-blog.csdnimg.cn/direct/1aee708fa68347c39435de97a91d43d2.png)

##### 点击活动，就可开始正式使用nstall Red Hat Enterpries Linux 9.3

### 3.1若需要安装red hat官网的要钱版本的镜像

![](https://i-blog.csdnimg.cn/direct/cb61ee0b6d7149838235996b41225434.png)

##### 点击连接到红帽

![](https://i-blog.csdnimg.cn/direct/0e67f528f58b4f4d9fcf14677281556d.png)​

##### 点击激活码（K），按照提示输入

##### 注：接下来操作与上面别无二致

### 3.2没有任何网络的解决方案

![](https://i-blog.csdnimg.cn/direct/801ba2af68db4f6fa0b3f96e9c651c8a.png)​

##### 点击VMware Worksation栏编辑下的虚拟网络编辑器（N）

![](https://i-blog.csdnimg.cn/direct/6127cffe40c245e589d5af4fb89f4de3.png)​

##### 出现此见界面，点击更改设置后弹出虚拟网络编辑器（N）需要更改主机设置，点击是

![](https://i-blog.csdnimg.cn/direct/ed4fbb316eb5414ba160bb317e3a98a3.png)​

##### 按照图片上进行设置（子网IP地址）

本文转自 <https://blog.csdn.net/2301_80336341/article/details/145773048#comments_36325920>，如有侵权，请联系删除。