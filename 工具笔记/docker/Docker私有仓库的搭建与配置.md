# Docker私有仓库的搭建与配置

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154453784796594207)中已经介绍了 IDEA 集成 [Docker](https://link.juejin.cn?target=https%3A%2F%2Fwww.docker.com%2F) 构建容器镜像、部署项目， 下面正式进入到 docker 私有仓库的搭建与配置的讲解。

## 二、Docker 私有仓库的搭建与配置

### 1、拉取私有仓库镜像

```
docker pull registry
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/65156540353849408d30919f26292ac9~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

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

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/26dbf62d90264b6a93b078ae5bdc6887~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 3、查看私有仓库是否搭建成功

**打开浏览器，在地址栏中输入 `http://Linux的ip地址:5000/v2/_catalog`，当看到页面显示`{"repositories": []}`，则表示私有仓库搭建成功**
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/f5419a18545e4ea2b081c9fc777bef3f~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 4、修改 daemon.json 配置文件

```json
//1、进入到docker目录下
cd /etc/docker

//2、编辑daemon.json配置文件
vim daemon.json

//3、添加私有仓库地址，该步骤用于让docker信任私有仓库地址
{"insecure-registries": ["Linux的ip地址:5000"]} 
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/965fe86545d54538bc0ae0fe8daeb420~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/59663b78b33f4ac9b89845fe02d746dc~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 5、重启 docker 服务

```
systemctl restart docker
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/9b5672fa0b6d48c7b26c8104709d5f68~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

## 三、私有仓库镜像的上传与拉取

### 1、本地镜像上传到私有仓库

```less
//1、标记此镜像为私有仓库的镜像
docker tag 镜像ID/镜像名称[:版本号] Linux的ip地址:5000/镜像名称[:版本号]

//2、上传标记的镜像
docker push Linux的ip地址:5000/镜像名称[:版本号]
```

**1.1、以 tomcat:9 为例，测试镜像上传到私有仓库**
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/85520638ab2f4525ad6cf30cab38d1c0~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**1.2、打开浏览器，在地址栏中输入 `http://Linux的ip地址:5000/v2/_catalog`，查看镜像是否上传成功，当看到 {“repositories”: [“tomcat”]} 时，则表明镜像上传成功**
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/f33364933ba346e9aeea8ecc877fc9f5~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**1.3、打开浏览器，在地址栏中输入 `http://Linux的ip地址:5000/v2/镜像名称/tags/list`，查看镜像的所有版本**
 ![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/f0ff65a108d44cd7b7e212cfe5cf0866~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 2、拉取私有仓库的镜像到本地

```ini
docker pull Linux的ip地址:5000/镜像名称[:版本号]
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/3a48bfdd09124cb8893fd277a91a02d3~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

> 本文由 [简悦 SimpRead](https://link.juejin.cn?target=http%3A%2F%2Fksria.com%2Fsimpread%2F) 转码， 原文地址 [blog.csdn.net](https://link.juejin.cn?target=https%3A%2F%2Fblog.csdn.net%2Fqq_39135287%2Farticle%2Fdetails%2F103307664)