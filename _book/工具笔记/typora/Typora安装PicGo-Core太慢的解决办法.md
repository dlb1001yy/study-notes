# Typora 安装 PicGo-Core 太慢的解决办法

因为用Typora自带的安装太慢了，所以就用这种方式安装

```bash
#  配置源 
npm config set registry https://registry.npm.taobao.org
# 安装picgo
npm install picgo -g
```

我配的gitee，你也可以配别的

```bash
# 安装插件 
picgo install gitee-uploader
# 选择插件
picgo use 
? Use an uploader gitee # 选择 gitee 
? Use a transformer path # path 默认
? Use plugins (Press <space> to select, <a> to toggle all, <i> to invert selection)picgo-plugin-gitee-uploader
# 配置
picgo set uploader
? Choose a(n) uploader gitee # 选 gitee
? repo:  # 填你的 gitee 仓库名 e.g. user/repository
? branch: master # 默认 master
? token: # 填 gitee 的私人令牌
? path: # 仓库下的文件夹，没有可以不填
? customPath: (Use arrow keys) # 后面一路回车
> default
```

Typora 这样配置就ok了
![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20201110004801216.png)