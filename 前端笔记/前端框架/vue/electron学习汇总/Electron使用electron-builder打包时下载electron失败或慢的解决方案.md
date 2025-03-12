 

### 问题

在初次运行打包命令electron\-builder的时候，会下载一些依赖，依赖不大，但问题是会一直卡着  

![Electron使用electron-builder打包时下载electron失败或慢的解决方案_下载地址](https://i-blog.csdnimg.cn/blog_migrate/6417fad6029ddfb67183b13f24b47ef8.png)

### 解决办法

#### 1.下载`electron-v31.1.0-win32-x64`文件失败

解决办法：直接在淘宝的文件库下载对应版本和打包平台的文件

下载完成后放在`C:\Users\Administrator\AppData\Local\electron\Cache`目录下

![Electron使用electron-builder打包时下载electron失败或慢的解决方案_7z_02](https://i-blog.csdnimg.cn/blog_migrate/597859430d013a888fb801cf239babf1.png)

`注意：这个不需要解压`

#### 2.下载`winCodeSign-2.6.0`文件失败

![Electron使用electron-builder打包时下载electron失败或慢的解决方案_下载地址_03](https://i-blog.csdnimg.cn/blog_migrate/c6cb246772d866b003b0d6c4970e4b53.png)

下载地址： [https://github.com/electron-userland/electron-builder-binaries/releases/download/winCodeSign-2.6.0/winCodeSign-2.6.0.7z](https://github.com/electron-userland/electron-builder-binaries/releases/download/winCodeSign-2.6.0/winCodeSign-2.6.0.7z)

下载完解压到`C:\Users\Administrator\AppData\Local\electron-builder\Cache\winCodeSign`目录下

![Electron使用electron-builder打包时下载electron失败或慢的解决方案_下载地址_04](https://i-blog.csdnimg.cn/blog_migrate/d745106f7c0e8d2c4745b79a2f1c9fc5.png)

#### 3.下载`nsis-3.0.4.1.7z`文件失败

下载地址： [https://github.com/electron-userland/electron-builder-binaries/releases/download/nsis-3.0.4.1/nsis-3.0.4.1.7z](https://github.com/electron-userland/electron-builder-binaries/releases/download/nsis-3.0.4.1/nsis-3.0.4.1.7z)

下载完解压到`C:\Users\Administrator\AppData\Local\electron-builder\Cache\nsis`目录下

#### 4.下载`nsis-resources-3.4.1.7z`文件失败

下载地址： [https://github.com/electron-userland/electron-builder-binaries/releases/download/nsis-resources-3.4.1/nsis-resources-3.4.1.7z](https://github.com/electron-userland/electron-builder-binaries/releases/download/nsis-resources-3.4.1/nsis-resources-3.4.1.7z)

下载完解压到`C:\Users\Administrator\AppData\Local\electron-builder\Cache\nsis\nsis-resources-3.4.1`目录下

![Electron使用electron-builder打包时下载electron失败或慢的解决方案_下载地址_05](https://i-blog.csdnimg.cn/blog_migrate/6a2ff8201d2a227bad37c5d8f8c30d5f.png)

如果需要其他版本，[直接修改](https://so.csdn.net/so/search?q=%E7%9B%B4%E6%8E%A5%E4%BF%AE%E6%94%B9&spm=1001.2101.3001.7020)链接中的版本号即可

然后就可以正常打包了  

![Electron使用electron-builder打包时下载electron失败或慢的解决方案_下载地址_06](https://i-blog.csdnimg.cn/blog_migrate/13e3cd455e104e6dcb08123d5fea13e0.png)

  

  

原创作者: echohye 转载于: https://blog.51cto.com/echohye/11311883

本文转自 <https://blog.csdn.net/weixin_40954498/article/details/140114624>，如有侵权，请联系删除。