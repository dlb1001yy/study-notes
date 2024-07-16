# Docker可视化界面portainer的安装与使用

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154451571705643045/)中已经介绍了本地镜像推送到阿里云 和 下载镜像到本地, 下面正式进入到 [docker](https://link.juejin.cn?target=https%3A%2F%2Fwww.docker.com%2F) 可视化界面 portainer 的安装与使用的讲解。

## 二、portainer 介绍

 Portainer 是一个开源、轻量级 Docker 管理用户界面，基于 Docker API，提供状态显示面板、应用模板快速部署、容器镜像网络数据卷的基本操作（包括上传下载镜像，创建容器等操作）、事件日志显示、容器控制台操作、Swarm 集群和服务等集中管理和操作、登录用户管理和控制等功能。功能十分全面，基本能满足中小型单位对容器管理的全部需求。

## 三、portainer 安装

**portainer 官方安装手册：[documentation.portainer.io/v2.0/deploy…](https://link.juejin.cn?target=https%3A%2F%2Fdocumentation.portainer.io%2Fv2.0%2Fdeploy%2Fceinstalldocker%2F)**

### 1、拉取 portainer 镜像

```scss
scss复制代码//查询前10个Portainer镜像
docker search portainer --limit 10

//拉取Portainer镜像
docker pull portainer/portainer
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/c2f7f9867eec4657b4a51b81fac93697~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 2、运行 portainer 容器

```javascript
javascript
复制代码docker run -d -p 9000:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/3a81e49e201446a7b6b323388b0d8a0c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 3、访问 portainer [可视化](https://link.juejin.cn?target=https%3A%2F%2Fso.csdn.net%2Fso%2Fsearch%3Fq%3D%E5%8F%AF%E8%A7%86%E5%8C%96%26spm%3D1001.2101.3001.7020)界面

**1、浏览器中输入：服务器的 ip 地址: 9000，访问 portainer 可视化界面**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/78818c1e7d29409cbe870d015253d3ab~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2、设置 admin 用户的密码 (注意：密码长度至少 8 个字符)，并创建该用户**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/fd7c0f30e07148ddb1207716f7dcf80d~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**3、由于我们是单机部署，所以这里选择 Local，管理本地的 docker 相关信息**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/119e31129883454a85f1e6a04cf67066~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**4、首页就能够看到我们本地的 docker 了**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/3e4d7650784c4260a097c94462166557~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

## 四、docker 的可视化页面操作

### 1、进入管理页面

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/750f09c5a49f4b0ba30b9da5807d47b2~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/9c5fa4a5d4254d7291f1f78ae40cf69f~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 2、镜像操作

#### 2.1、下载镜像

**选择 “Images” 选择栏，填写需要下载的镜像: 版本号，点击 “Pull the image” 按钮即可下载镜像**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/1b060d3236fe4aad8e8c54957fe1cc4c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/1de859df8f604c15a08c3cf0eb1f502b~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/277b0f8c0f99427aa9e387642db3a2c3~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 2.2、镜像的其他操作

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/391b377cc33f416bacf93a7dfaf2f3f8~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 3、容器操作

#### 3.1、运行容器

**选择 “Containers” 选择栏，点击 “Add container” 按钮，即可进入到创建容器界面，并设置容器启动参数，最后点击 “Deploy the container” 按钮，即可创建容器**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/10aa26d7991c4407b7958f61511f5e07~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/8080d78a87a74aa8af8dea28870f55cc~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/65c45508f5e04f5ea7a036e3489d7ee6~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/7cb205836fc14ab6854ec0d3f80fe20e~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/ec96b66ef70f41309d604c8b46384191~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**输入虚拟机的 ip 地址: 映射端口，即可访问 nginx**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/99f2f0487277473cabf625c86e6d5dbd~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 3.2、设置点击容器的端口号即可访问应用

**将鼠标放到运行容器的映射端口上，即可在左下角看到默认的服务器地址为 0.0.0.0，点击映射端口访问容器应用**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/c6d9245d9b5a4207a8e7c976ad821ca4~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**提示网址为 [http://0.0.0.0/](https://link.juejin.cn?target=http%3A%2F%2F0.0.0.0%2F) 的网页无法访问**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/6ee7dee90f534255bc0702e7f9137658~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**这时就需要我们去设置 local 的 ip 地址，选择 Endpints 选择栏，点击 local，设置 local 的 ip 地址**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/cf8c27f46fd44d75a3b2f4ca73418b0c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/9f25fe4865c94d47817b870da586e7c7~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**再次点击容器映射端口，即可访问容器应用**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/4957831ad50f4cb9b3387de2f4557726~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/e6647e2ee32c459b86091040f1e41cff~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 3.3、容器的其他操作

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/2a2168b5e0484a1e85ce4115a831218b~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/7cfe3705cc1c462c84c9c59681aea1b8~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 4、添加 docker 镜像仓库

**不知有小伙伴注意到没，在拉取镜像的时候，默认的镜像仓库就是 DockerHub，那么如何添加其他的 docker 仓库呢，如图选择 Registries 选择栏，点击 Add registry 按钮，添加 docker 镜像仓库**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/7cc35a4859e54d10adaf81e38372354c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**设置镜像仓库的配置信息点击 Add registry 按钮，即可添加 docker 镜像仓库**

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/294f084cf5f94f82aea210c24511b1ef~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

> 本文由 [简悦 SimpRead](https://link.juejin.cn?target=http%3A%2F%2Fksria.com%2Fsimpread%2F) 转码， 原文地址 [blog.csdn.net](https://link.juejin.cn?target=https%3A%2F%2Fblog.csdn.net%2Fqq_39135287%2Farticle%2Fdetails%2F119717657)



作者：李菠菜
链接：https://juejin.cn/post/7154453417392340999
来源：稀土掘金
著作权归作者所有。商业转载请联系作者获得授权，非商业转载请注明出处。