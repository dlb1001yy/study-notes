# Windows7安装NetFramework4.8操作指南

# 概述

Windows7不支持NetFramework4.8，需要先安装SP1补丁、再安装便利性更新汇总（也有其他零散补丁方案）后再安装。

# 安装步骤

> 可参考[NetFramework 4.8 指南](https://vip.kingdee.com/article/579340268483195904)检测操作系统版本、NetFramework版本。

以下安装步骤是基于Windows7原版操作系统必要的安装步骤，如果现场操作系统已经更新过一些补丁，则部分步骤不是必须的。
 例如：已经是Windows7 SP1操作系统是无需再打SP1补丁。

## 一、安装Windows7 SP1补丁包

1、从微软补丁下载页获取SP1补丁文件，下载地址：[Windows7 SP1补丁 KB976932](https://www.catalog.update.microsoft.com/Search.aspx?q=KB976932)。
 ![Windows7 SP1补丁下载页图片](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/01002471a6c9483942a49fd837a4e316cabc.png)
 注意事项：SP1补丁下载时提供了EXE、MSU两种格式文件，任选一个既可。如果安装失败可换个格式的重试看看。
 ![下载格式选择](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/01002e196369226342138d69afba83017465.png)
 2、建议重启电脑、退出杀毒软件后，再双击打开安装包`windows6.1-kb976932-***.exe`打开补丁安装界面。
 3、安装前，可查阅下安装界面的“Service Pack 1 安装须知”了解注意事项。然后点击【下一步】耐心等待安装完成。
 ![SP1安装界面1](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/0100cf1dc04012294390a4ef4578518de96a.png)
 参考资料：[微软文档：安装 Windows 7 Service Pack 1 (SP1)](https://support.microsoft.com/zh-cn/windows/安装-windows-7-service-pack-1-sp1-b3da2c0f-cdb6-0572-8596-bab972897f61)

## 二、安装Windows7 SP1便利性更新汇总

1、下载安装[服务堆栈更新 kb3020369](https://catalog.update.microsoft.com/search.aspx?q=kb3020369)。
 注意此更新可被后续以下更新替代，如果安装了以下的更新，则无需再安装 kb3020369。

> Windows 7 更新程序 (KB3177467)
>  2020-适用于 Windows 7 的 10 服务堆栈更新，适合基于 x86 的系统 (KB4580970)
>  2020-适用于 Windows 7 的 12 服务堆栈更新，适合基于 x86 的系统 (KB4592510)
>  2021-适用于 Windows 7 的 07 服务堆栈更新，适合基于 x86 的系统 (KB5004378)
>  2021-适用于 Windows 7 的 10 服务堆栈更新，适合基于 x86 的系统 (KB5006749)
>  2022-适用于 Windows 7 的 02 服务堆栈更新，适合基于 x86 的系统 (KB5010451)
>  2022-适用于 Windows 7 的 03 服务堆栈更新，适合基于 x86 的系统 (KB5011649)
>  2022-适用于 Windows 7 的 07 服务堆栈更新，适合基于 x86 的系统 (KB5016057)
>  2022-适用于 Windows 7 的 09 服务堆栈更新，适合基于 x86 的系统 (KB5017397)

![image.png](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/0100b8afc64d1127408984282e82fcd8d1fe.png)
 2、下载安装[便利性更新汇总 kb3125574](https://catalog.update.microsoft.com/search.aspx?q=kb3125574)
 ![image.png](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/01009080c74d5a90404cbf11a693b0750706.png)

## 三、安装NetFramework 4.8

1、下载NetFramework 4.8安装包，地址如下：[NetFramework 4.8 脱机安装包](https://go.microsoft.com/fwlink/?linkid=2088631)、[NetFramework 4.8 中文语言包](https://go.microsoft.com/fwlink/?LinkId=2053984&clcid=0x804)
 2、按顺序分别执行脱机安装包、中文语言包既可。

# 常见问题

## 问题一：此操作系统不支持 .NET Framework 4.8。

![image.png](https://vip.kingdee.com/download/0100e2fa3ca0ce8c4d41bf4d8c57d292ddb2.png)
 解决方案：操作系统的版本不受支持，对于Windows7而言，主要是未安装SP1补丁，需要确保至少已将SP1补丁安装成功。

## 问题二：已处理证书链，但是在不受信任提供程序信任的根证书中终止。

![image.png](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/01003fd6cfbeccfb4ed58fdd9dfdf6fbb650.png)
 解决方案：NetFramework安装包签名的微软根证书未受当前操作系统识别，可更新`kb3125574`处理，参考**安装步骤二**。

## 问题三：V9版本的客户端、客户端门户会卡在进程里无法启动，事件查看器里也没有报错

解决方案：可尝试参考下图设置下2个相关程序的兼容性。
 ![image.png](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/010013588057713b493ab241b379744c8997.png)

![image.png](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/0100f5e699fdb4184a92b0bed6582cdfd3f2.png)