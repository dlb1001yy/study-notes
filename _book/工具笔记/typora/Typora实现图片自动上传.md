# Typora实现图片自动上传(Windows为例)

## 1 Typora+PicGo+Gitee

### 1.1 仓库准备

1. 登录个人gitee仓库
2. 创建用于上传图片的git仓库
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/569e1d36dfba44c4956b819af59c749a.png)
   建议勾选上初始化仓库或者设置模板, 会自动生成分支, 方便后续设置
   否则需要自行通过git同步来初始上传, 创建分支
3. 点击右上方个人头像, 点击`设置`按钮
4. 在左侧功能栏中点击`私人令牌`, 并在右上方点击`生成新令牌`
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2febe2d2c582406d8d186516180434c6.png)
5. 填写令牌名称, 以及该令牌相关权限(后期可以修改)
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/4a121a5f8770445cb83d5e4d624f92ab.png)
6. 保留个人令牌
   **后续无法再查看令牌内容**
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/edabf8a1936142c6842a2cc805bf730a.png)

### 1.2 PicGo-Core(Command line)形式

1. 按`CTRL`+`","`键或点击`"文件"->"偏好设置"`, 点击图像, 服务选择`PicGo-Core(Command line)`, 点击`下载或更新`

   > 一般下载在C:\Users\用户名\AppData\Roaming\Typora\picgo\win64 目录
   > 不清楚的可以点击`验证图片上传选项`,弹出框上方有标注下载目
   > ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/1d90d3232c6e0ec7bce31bedb3480d70.png)

**对于Gitee图床需要安装Gitee的uploader**

1. 切换至 `PicGO.exe`的下载目录, 打开命令行窗口cmd

   输入`.\picgo.exe install gitee-uploader`安装gitee的 uploader
   ![image-20220723032818748](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/867e5ec11ab6de0ce719fc1e9bafa437.png)

2. 在Typora偏好设置中点击`打开配置文件`

3. 在配置文件中对`gitee`上传进行设置

   - repo : 个人用户名/仓库名(无空格), 注意需要时浏览器连接中的仓库地址, 有时个人账户名和个人空间地址不一致
   - branch : 分支名(gitee仓库默认master, 未做修改填写master就行)
   - path : 仓库中子文件夹路径, 没有可以不写
   - token : 创建的token序列(上面生成的)
   - customUrl : 自定义个人域名, 没有可以不写

   ```json
   {
     "picBed": {
       "gitee": {
         "repo": "*****/images", 
         "branch": "master",
         "path": "images/",
         "token": "****************(自行填充)",
         "customUrl": ""
       },
       "current": "gitee",
       "uploader": "gitee"
     },
     "picgoPlugins": {
       "picgo-plugin-gitee-uploader": true
     },
     "picgo-plugin-gitee-uploader": {
       "lastSync": "2022-07-23 03:35:14"
     }
   }
   ```

4. 在偏好设置中点击`验证图片上传选项`, 如下图则代表配置成功
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/f4ef1244ca724f78b46567635ca4c597.png)

### 1.3 PicGo (app)形式

1. 按`CTRL`+`","`键或点击`"文件"->"偏好设置"`, 点击图像, 服务选择`PicGo(app)`, 点击`下载PicGo(app)`

2. 选择所需版本的安装包下载,并安装
   ![image-20220723034618635](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/d92dccd265083fb2813cd54863daa1dd.png)

3. 安装完成后, 点击"插件设置", 搜索`Gitee`

   > PicGO中自带配置有Github等图床, 但Gitee图床需要安装插件
   > 插件安装需要先安装nodejs, 安装过程不展示

   

4. 在`Gitee`图床中进行设置
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/572203c0c42b47ae939d8325e7f2fd21.png)

5. 在上传区上传图片进行测试, 成功后回到Typora中进行设置

6. 指定`PicGO`安装路径, 可以进行进一步图片上传验证
   ![在这里插入图片描述](https://img-blog.csdnimg.cn/direct/de12a6fbfb1b4e5d8794f236d98683e9.png =460x

## 2 Typora+PicGo+GitHub

### 1.1 仓库准备

1. 登录个人Github仓库
2. 创建用于上传图片的git仓库
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/e1afb59b7e6948d79928b6a2e1e8175c.png)
3. 点击右上方个人头像, 点击`setting`按钮, 在左侧功能栏中点击`Developer settings`

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/c5a4b5fd291c445d906fccad8a2d501a.png)
\4. 点击`Personal access tokens`, 并点击`Generate new token`
![image-20220723041227964](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/5bf264988beb5ffff0a8360d8f114453.png)

1. 填写令牌名称, 有效时间以及该令牌相关权限
   ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/d2b42c3a3fa747c89b41c9c14f02e43b.png)

2. 保留个人令牌

   **后续无法再查看令牌内容**

### 1.2 PicGo-Core(Command line)形式

和gitee类似, 不需要安装额外插

```json
{
  "picBed": {
    "github": {
      "repo": "*****/images",
      "token": "**********************(自己的token)",
      "path": "images/",
      "customUrl": "",
      "branch": "main"
    },
    "current": "github",
    "uploader": "github"
  }
123456789101112
```

### 1.2 PicGo(app)形式

和gitee类似
![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/5d36d0ac91f44dc699c3061827cf03ff.png)

## 3 图片上传重命名

### 3.1 Command line 服务下

1. 在PicGO下载目录下安装插件
   ![image-20220723042129081](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/21ee5ea8b16c09f552f21d88e178bddb.png)
2. 配置重命名格式, 可自行定义
   ![image-20220723042233788](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/a4732babc3b66236a8b3acb71a3cb6e6.png)

```json
"picgo-plugin-super-prefix": {
       "fileFormat": "YYYYMMDDHHmmss"       
},
123
```

### 3.2 PicGO app 服务下

在设置中进行设置
![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/edcc2236500049808102a633b58f12d7.png)

## 4 图片上传服务设置

按`CTRL`+`","`键或点击`"文件"->"偏好设置"`, 点击图像,自行选择所需服务
![image-20220723042723975](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/3b7c7d891553c8c99a949a8f2b68777b.png)