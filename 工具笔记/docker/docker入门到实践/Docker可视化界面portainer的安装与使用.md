# Docker可视化界面portainer的安装与使用

## 一、前言

   [docker](https://link.juejin.cn?target=https%3A%2F%2Fwww.docker.com%2F) 可视化界面 portainer 的安装与使用的讲解。

## 二、portainer 介绍

 Portainer 是一个开源、轻量级 Docker 管理用户界面，基于 Docker API，提供状态显示面板、应用模板快速部署、容器镜像网络数据卷的基本操作（包括上传下载镜像，创建容器等操作）、事件日志显示、容器控制台操作、Swarm 集群和服务等集中管理和操作、登录用户管理和控制等功能。功能十分全面，基本能满足中小型单位对容器管理的全部需求。

## 三、portainer 安装

**portainer 官方安装手册：[documentation.portainer.io/v2.0/deploy…](https://link.juejin.cn?target=https%3A%2F%2Fdocumentation.portainer.io%2Fv2.0%2Fdeploy%2Fceinstalldocker%2F)**

### 1、拉取 portainer 镜像

```shell
//查询前10个Portainer镜像
docker search portainer --limit 10

//拉取Portainer镜像
docker pull portainer/portainer
```

![img](../../../Typora-Images/external/57760d58dd5efb44.webp)

### 2、运行 portainer 容器

```shell
docker run -d -p 9000:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer
```

![img](../../../Typora-Images/external/bb4d35d067bce6f0.webp)

### 3、访问 portainer [可视化](https://link.juejin.cn?target=https%3A%2F%2Fso.csdn.net%2Fso%2Fsearch%3Fq%3D%E5%8F%AF%E8%A7%86%E5%8C%96%26spm%3D1001.2101.3001.7020)界面

**1、浏览器中输入：服务器的 ip 地址: 9000，访问 portainer 可视化界面**

![img](../../../Typora-Images/external/37b752b641423b84.webp)

**2、设置 admin 用户的密码 (注意：密码长度至少 8 个字符)，并创建该用户**

![img](../../../Typora-Images/external/a36a601d833cbf8d.webp)

**3、由于我们是单机部署，所以这里选择 Local，管理本地的 docker 相关信息**

![img](../../../Typora-Images/external/1deba32dfcef800d.webp)

**4、首页就能够看到我们本地的 docker 了**

![img](../../../Typora-Images/external/6071d81189a3c910.webp)

## 四、docker 的可视化页面操作

### 1、进入管理页面

![img](../../../Typora-Images/external/1db4f3840f433aa3.webp)
 ![img](../../../Typora-Images/external/82d5650803ab4ade.webp)

### 2、镜像操作

#### 2.1、下载镜像

**选择 “Images” 选择栏，填写需要下载的镜像: 版本号，点击 “Pull the image” 按钮即可下载镜像**

![img](../../../Typora-Images/external/c2e642204f61cee7.webp)
 ![img](../../../Typora-Images/external/4d46bd5337ef1c11.webp)
 ![img](../../../Typora-Images/external/b9c32ec7f8307d24.webp)

#### 2.2、镜像的其他操作

![img](../../../Typora-Images/external/f7e2a9353e725c25.webp)

### 3、容器操作

#### 3.1、运行容器

**选择 “Containers” 选择栏，点击 “Add container” 按钮，即可进入到创建容器界面，并设置容器启动参数，最后点击 “Deploy the container” 按钮，即可创建容器**

![img](../../../Typora-Images/external/2436542ba7052110.webp)
 ![img](../../../Typora-Images/external/f6a892dddeb4c0a1.webp)
 ![img](../../../Typora-Images/external/3dd02ba294e5de6c.webp)
 ![img](../../../Typora-Images/external/0b275d21a68bcd2c.webp)
 ![img](../../../Typora-Images/external/ea204d583c4fbe9d.webp)

**输入虚拟机的 ip 地址: 映射端口，即可访问 nginx**

![img](../../../Typora-Images/external/1a69966611ddda1e.webp)

#### 3.2、设置点击容器的端口号即可访问应用

**将鼠标放到运行容器的映射端口上，即可在左下角看到默认的服务器地址为 0.0.0.0，点击映射端口访问容器应用**

![img](../../../Typora-Images/external/4f802d7b33030c6a.webp)

**提示网址为 [http://0.0.0.0/](https://link.juejin.cn?target=http%3A%2F%2F0.0.0.0%2F) 的网页无法访问**

![img](../../../Typora-Images/external/0919ba056e10e948.webp)

**这时就需要我们去设置 local 的 ip 地址，选择 Endpints 选择栏，点击 local，设置 local 的 ip 地址**

![img](../../../Typora-Images/external/ef5acbcfa1278036.webp)
 ![img](../../../Typora-Images/external/fb3b1fd2a8edd4c7.webp)

**再次点击容器映射端口，即可访问容器应用**

![img](../../../Typora-Images/external/8c95deb4ad46aab0.webp)
 ![img](../../../Typora-Images/external/dc4f2722a3c30ff8.webp)

#### 3.3、容器的其他操作

![img](../../../Typora-Images/external/ef5fce21c2934298.webp)
 ![img](../../../Typora-Images/external/08416645b0ca21c3.webp)

### 4、添加 docker 镜像仓库

**不知有小伙伴注意到没，在拉取镜像的时候，默认的镜像仓库就是 DockerHub，那么如何添加其他的 docker 仓库呢，如图选择 Registries 选择栏，点击 Add registry 按钮，添加 docker 镜像仓库**

![img](../../../Typora-Images/external/609c9dd5b046dd25.webp)

**设置镜像仓库的配置信息点击 Add registry 按钮，即可添加 docker 镜像仓库**

![img](../../../Typora-Images/external/1cd1f109ed8271c3.webp)

