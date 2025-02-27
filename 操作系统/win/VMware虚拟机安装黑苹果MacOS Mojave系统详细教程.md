最近遇到一个H5页面的 iPhone X 刘海兼容问题。查到一个 XCode 编辑器，可以模拟 iPhone X 环境运行。

然后发现，XCode 是专门为苹果的 MacOS 系统设计的一款开发工具。没办法，只能安装一个黑苹果 MacOS 系统，先试试效果了。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第1张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554286068121005.png "000.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第1张")

顺便写一个 VMware Workstation 15 安装 MacOS Mojave 10.14 的教程，虽然不难，但也挺复杂的。

### 准备工作：

因为 VMware 默认不支持 MacOS，所以在安装前需要用工具解锁一下。

安装环境：

实体机 Windows 10 (1809) 专业版 + VMware workstation 15虚拟机

所需工具：

VMware + Unlocker v3.0（解锁工具） + MacOS Mojave 10.14 懒人包。

VMware Workstation 我在网盘提供了一个15.5.1版本，大家也可以按自己的需求自行下载最新版：[https://www.vmware.com/go/getworkstation-win](https://www.vmware.com/go/getworkstation-win)

注：不少朋友反映 Unlocker\_v3.0 无法解锁 Vmware15.5  ，我找了一个新的解锁工具 MK-Unlocker ，Unlocker\_v3.0.3 也支持 Vmware 15.5.5 ，网盘已更新，可以正常下载使用。

#### 资源下载：

注：2019.4.3 小编找到了 macOS Mojave 10.14.cdr ，放在网盘里了，需要的下载即可。

2020.4.28 安装包我会不定时更新，更新版本 macOS.Mojave.10.14.6.06.v2t.iso ，如果需要CDR格式，下载后把后缀名改为cdr就好了，无需再转换。

2020.7.6 目前最新版本 macOS.Catalina.10.15.5.01.LY.iso。

Unlocker下载：

城通网盘（无需登录，快速下载）：[点击下载](http://ctfile.w3h5.com/dir/28288154-39822326-8c569c) 如需密码：w3h5.com

MacOS下载：

城通网盘（无需登录，满速下载2020.7.6更新）：[点击下载](http://pan.w3h5.com/dir/2881521-39821759-4bfc7c)

百毒云（需要登录，完美限速2020.7.6更新）：[点击下载](https://pan.baidu.com/s/1q7Kp7XDJ1kU03FO3Yglf8Q) 提取码：urbe 。

实测最高下载速度5.3M/s，视网络环境而定。

天翼云（需要登录，满速下载2020.7.6更新）：[点击下载](https://cloud.189.cn/t/yMNBRzQBZFFv) （访问码：sc9y）。

实测用 Internet Download Manager 下载可达 8M/s，视网络环境而定。

如链接失效，请及时与我联系更新。

### 开始安装：

下面开始今天的 VMware Workstation15 虚拟机上安装黑苹果 MacOS Mojave 10.14 系统的详细教程。

1、关于VMware 15虚拟机的安装，这里就不赘述了，大家自行下载安装即可。

2、默认的 VMware 是不支持识别苹果系统镜像的，需要先关闭虚拟机，解压缩 Unlocker\_v3.0.zip ，找到里面 win-install.cmd ，然后右键点击，选择以“管理员身份运行”进行解锁，如下图所示：

注意：Unlocker 不能放在含有中文的目录路径里，不然会出现“Can\`t load frozen modules”的错误。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第2张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554283177911540.png "001.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第2张")

然后会弹出如下窗口，然后等待该窗口自动运行完毕即可。

注意：为了防止安装失败，解锁前请先关闭杀毒软件。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第3张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554283297109484.png "002.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第3张")

3、解锁完打开 VMware15 虚拟机，新建一个虚拟机，建立过程也很简单，一般都默认就可以。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第4张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554283717399769.png "0002.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第4张")

选择镜像的时候需要注意，默认只会显示 .iso 格式的文件，点击右下角选择“所有文件”，就可以显示我们刚刚下载的镜像了。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第5张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554283688120959.png "0001.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第5张")

现在 VMware 虚拟机就可以识别并安装苹果系统镜像了，在建立虚拟机的时候就会显示 Apple Mac OS X 的选项了。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第6张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554283810129918.png "0003.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第6张")

这里说明下，系统镜像不管是 iso 还是 cdr 格式，都是一样的。（我给大家提供的镜像为crd的）

4、新建虚拟机完毕后不要立即启动，先找到保存虚拟机文件的目录，找到后缀为 .vmx 的文件，比如小编的是 macOS 10.vmx 。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第7张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554283965812646.png "008.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第7张")

然后用记事本打开，然后在最后添加一行 smc.version = 0 ，保存退出。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第8张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284027197787.png "005.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第8张")

5、接下来我们就可以启动虚拟机开始苹果MacOS系统了。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第9张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554285704399704.png "009.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第9张")

稍微等待一会就进入语言选择界面了，如下图所示：

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第10张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284211639500.png "0006.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第10张")

选择简体中文（如果你是学霸，可以用其他语言），接着点击"箭头"进入下一步：

到这一步后不要着急，一开始无法点“继续”，是因为还没有分区，点击上方“实用工具”——“磁盘工具”，把硬盘进行分区。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第11张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284307125711.png "0008.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第11张")

一开始也无法分区，先选中硬盘，先点“抹掉”然后再点“分区”。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第12张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284409954859.png "0009.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第12张")

弹出分区窗口，可以设置名称和大小，点击左下角的“+”号可以添加分区。小编分了2个区，一个 MacOS 一个 Software 。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第13张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284705170459.png "00011.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第13张")

设置完分区后点击“应用”，开始“分区”。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第14张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284792152148.png "00012.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第14张")

分区完会自动跳回安装界面，选择磁盘，点击“继续”开始安装：

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第15张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284941214525.png "00013.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第15张")

安装过程有点慢，大约12分钟，视电脑配置而定，大家耐心等待就是了，安装完成会有语音提示。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第16张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554284102207008.png "00014.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第16张")

安装完成后，弹出欢迎使用和设置界面，接下来就是一些简单的设置了，一看就会，设置完即可进入苹果系统啦！

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第17张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554285747936771.png "00016.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第17张")

对了，一开始不能联网，在 VMware 的 MacOS 10 上面右击，选择“设置”，进行虚拟机设置。

网络连接选择 桥接模式 就能联网了，如果还是不行，可以这几个切换多试一下。

![VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第18张](https://www.w3h5.com/zb_users/upload/2019/04/201904031554287353831193.png "020.png VMware虚拟机安装黑苹果MacOS Mojave系统详细教程 经验总结 第18张")

本文转自 <https://www.cnblogs.com/xiaogou/p/13852295.html>，如有侵权，请联系删除。