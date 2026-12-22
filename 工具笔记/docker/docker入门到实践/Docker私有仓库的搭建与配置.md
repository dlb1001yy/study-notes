# Docker私有仓库的搭建与配置

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154453784796594207)中已经介绍了 IDEA 集成 [Docker](https://link.juejin.cn?target=https%3A%2F%2Fwww.docker.com%2F) 构建容器镜像、部署项目， 下面正式进入到 docker 私有仓库的搭建与配置的讲解。

## 二、Docker 私有仓库的搭建与配置

### 1、拉取私有仓库镜像

```
docker pull registry
```

![img](../../../Typora-Images/external/41e2a53115acbb3e.webp)

### 2、启动 registry 镜像

```bash
docker run -d -p 5000:5000 --name=registry --restart=always -v /usr/local/image_registry:/var/lib/registry registry
```

`--restart`：设置容器的重启策略

- `no`：默认策略，在容器退出时不重启容器
- `on-failure`：在容器非正常退出时 (退出状态非 0)，才会重启容器
- `on-failure:3`：在容器非正常退出时重启容器，最多重启 3 次
- `always`：在容器退出时总是重启容器
- `unless-stopped`：在容器退出时总是重启容器，但是不考虑在 Docker 守护进程启动时就已经停止了的容器

![img](../../../Typora-Images/external/989e4472383e58af.webp)

### 3、查看私有仓库是否搭建成功

**打开浏览器，在地址栏中输入 `http://Linux的ip地址:5000/v2/_catalog`，当看到页面显示`{"repositories": []}`，则表示私有仓库搭建成功**
 ![img](../../../Typora-Images/external/a818707c40b0b282.webp)

### 4、修改 daemon.json 配置文件

```json
//1、进入到docker目录下
cd /etc/docker

//2、编辑daemon.json配置文件
vim daemon.json

//3、添加私有仓库地址，该步骤用于让docker信任私有仓库地址
{"insecure-registries": ["Linux的ip地址:5000"]} 
```

![img](../../../Typora-Images/external/4e556aed7b0a371f.webp)
 ![img](../../../Typora-Images/external/df41bbef57e54d1b.webp)

### 5、重启 docker 服务

```
systemctl restart docker
```

![img](../../../Typora-Images/external/a223be5503eed29a.webp)

## 三、私有仓库镜像的上传与拉取

### 1、本地镜像上传到私有仓库

```less
//1、标记此镜像为私有仓库的镜像
docker tag 镜像ID/镜像名称[:版本号] Linux的ip地址:5000/镜像名称[:版本号]

//2、上传标记的镜像
docker push Linux的ip地址:5000/镜像名称[:版本号]
```

**1.1、以 tomcat:9 为例，测试镜像上传到私有仓库**
 ![img](../../../Typora-Images/external/2cf5194d717da2a1.webp)

**1.2、打开浏览器，在地址栏中输入 `http://Linux的ip地址:5000/v2/_catalog`，查看镜像是否上传成功，当看到 {“repositories”: [“tomcat”]} 时，则表明镜像上传成功**
 ![img](../../../Typora-Images/external/fef0d2be679dbf02.webp)

**1.3、打开浏览器，在地址栏中输入 `http://Linux的ip地址:5000/v2/镜像名称/tags/list`，查看镜像的所有版本**
 ![img](../../../Typora-Images/external/1fffe2589b682d30.webp)

### 2、拉取私有仓库的镜像到本地

```ini
docker pull Linux的ip地址:5000/镜像名称[:版本号]
```

![img](../../../Typora-Images/external/9a953d7fb902cc80.webp)
