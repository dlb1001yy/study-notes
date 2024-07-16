

我们本地使用 IDEA 运行 maven 项目的时候，有时候运气不好，就会遇到某些 maven 依赖无法正常找到、导入。这就会导致 IDEA  构建项目的时候爆出一堆醒目的红色 Error。

![图片来自网络](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ad6d58523bca4399b94a0f6c8c7ce479~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

那最近小黑哥新拉取一个项目源码，本地运行项目，又碰到这种情况。按照以前的解决经验，捣鼓了一下，发现没办法解决。于是研究了一下午，终于解决这个问题🤔。

吐槽一下，刚开始一度以为是这个项目有问题，找了一个同事，发现他的电脑是却可以正常运行这个项目。

那今天这篇的文章，总结一下 IDEA 运行 maven 项目找不到相关依赖报错的问题原因以及解决办法。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/45b9394003fe4dc8b73d38e878e87b25~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

## 网络问题，无法下载 maven 依赖

Maven 默认的中央仓库地址为 [search.maven.org/#browse，那这是…](https://link.juejin.cn?target=http%3A%2F%2Fsearch.maven.org%2F%23browse%EF%BC%8C%E9%82%A3%E8%BF%99%E6%98%AF%E4%B8%80%E4%B8%AA%E5%A4%96%E7%BD%91%E7%9A%84%E5%9C%B0%E5%9D%80%E3%80%82)

而我们国内访问外网地址，网络速度不仅慢，网络质量还差。这就导致了maven 依赖下载速度过慢，有时候下载还可能会失败。

maven 依赖下载失败，这就会导致 IDEA 找不到相关依赖。

那这个问题解决办法也比较简单，我们可以通过设置镜像(mirrors)地址解决。

打开我们本地 maven 配置文件，默认地址如下:`${user.home}/.m2/settings.xml`，然后找到 `mirrors`节点，在这下面添加以下配置：

```xml
xml复制代码<mirrors>
    <mirror>
      <id>alimaven</id>
      <name>aliyun maven</name>
      <url>http://maven.aliyun.com/nexus/content/groups/public/</url>
      <mirrorOf>central</mirrorOf>        
    </mirror>
</mirrors>
```

## lastUpdated 文件导致依赖无法正常导入

当你更新镜像地址之后，有可能还会碰到 maven 依赖无法导入，那恭喜你碰到第二个问题了。

maven 依赖下载的时候，如果碰到网络较差，依赖下载失败，maven 本地将会生成 lastUpdated 为后缀的文件。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/c0ab2de85526400b99b4912e93d0fb4c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

那正常的 maven 依赖如下![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/276178e515174c87895ee7dccd0459aa~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

lastUpdated 为后缀的文件作用如下：![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/e2547744cd304d638b0862935b4fbf9c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

只要 lastUpdated 文件存在，maven 依赖将不会重新下载，所以做简单的方法就是，删除 lastUpdated 文件，重新刷新下载即可。

这里提供一键删除 lastUpdated 文件脚本(macos)

```shell
shell复制代码# 这里写你的仓库路径
REPOSITORY_PATH=~/.m2/repository
echo 正在搜索...
find $REPOSITORY_PATH -name "*lastUpdated*" | xargs rm -fr
echo 搜索完
```

windows 脚本如下：

```cmd
cmd复制代码# windows脚本
@echo off
rem create by NettQun
  
rem 这里写你的仓库路径
set REPOSITORY_PATH=D:\Java\maven-repository\maven-aliyun\repository
rem 正在搜索...
for /f "delims=" %%i in ('dir /b /s "%REPOSITORY_PATH%\*lastUpdated*"') do (
    echo %%i
    del /s /q "%%i"
)
rem 搜索完毕
pause
```

## maven 依赖冲突，引用错误

前两个问题主要跟本地网络有比较大的关系，那这个问题，主要是因为 maven 特性导致。

那 maven 有一个依赖传递的特性，如果 A 依赖 B，而 B 依赖 C，那么 C 这个依赖就会通过 B 间接传递给 A。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/3a033bd22bce473a80e2214f636729c3~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

那如果有多个间接依赖存在，但是彼此版本却不一样，这就会导致**依赖冲突**。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/1970a152363e4a2e8cac6f9c091058d1~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

如上所示，如果 A 应用 使用了 E2.0 新增某些类或者方法，那这个时候由于依赖冲突，A 实际上间接依赖的是 E1.0，这就导致 IDEA 编译的时候找不到 E 新增这些类或方法。

那这个问题解决办法，也比较简单，有冲突，我们就直接解决冲突就可以了。

我们可以在 IDEA 中安装一个 **Maven Helper** 插件，然后打开 pom 文件，点击 **Dependency Analyzer** 选项，在这里面选中 **Conflicts** 按钮，就可以看到当前所有冲突的依赖包。

选中其中一个依赖包，就可以在右侧看到所有冲突依赖包的版本。选中其中一个版本，右键选中 Exclude 即可。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/7a11d7346800437cabd47f3a0b09699e~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

上面的办法我们通过排除其他间接依赖从而解决问题。那下面还有一种解决办法，将间接依赖转化为直接依赖。

我们可以把间接依赖直接写在项目 pom 文件里，这样 maven 将会直接使用这个依赖，其他间接依赖将会失效。

## maven 间接依赖异常

这个问题，就比较诡异，这也是文章刚开头提到那个问题。

项目中依赖关系如下所示。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/46baf1c6546144f19a9c9dabca2b7dd6~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

A 应用依赖 B ，那 B 是一个开源项目，但是公司内部对 B 进行一些修改。修改之后， B 依赖 C ，所以 A 中使用 C 依赖某些类。

那由于我本地仓库已经下载了 B 开源版本，那当我本地拉取 A 应用源码，那依赖关系就变成了 图中虚线关系。

IDEA 缺失了 C 依赖，这就导致项目编译错误，无法找到 C 中一些类。

那这个问题解决办法，就是在本地仓库找到 B 依赖，然后删除拉取即可。

解决办法比较简单，关键我们需要找到中间这个依赖。

## IDEA 本地缓存异常

最后一种情况，跟 IDEA 有比较大关系。

IDEA 之所以快，那是因为 IDEA 打开新的工程的时候，它会构建项目索引以及生成相关缓存。

那有时候，如果 IDEA 缓存被破坏，那就有可能导致 IDEA 无法识别 maven 依赖， 从而导致 IDEA 无法找到某些类。

这种情况我们需要删除原先的缓存以及索引，等待 IDEA 重新构建缓存以及索引即可。

在 IDEA 中点击 **File/Invalidate Cached** 即可。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/8b40752fe8d84ae4a7b5c051fd85827e~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
