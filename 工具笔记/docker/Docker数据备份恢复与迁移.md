# Docker数据备份、恢复与迁移

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154444403888062472)中已经介绍了 [docker](https://link.juejin.cn/?target=https%3A%2F%2Fwww.docker.com%2F) 容器数据卷与数据卷容器, 下面正式进入到 docker 数据的备份、恢复与迁移的讲解。

## 二、docker 数据的备份、恢复与迁移

    有时在 docker 中产生的数据，我们需要进行相应的备份和迁移到另外一台服务器上，并在另一台服务器上进行数据的恢复，那么改如何操作呢？如下将介绍三种方式进行数据的备份、恢复与迁移：

### 方式一：docker 容器的备份、恢复与迁移

#### 1、docker 容器的备份 (导出)

```bash
bash复制代码docker export -o 容器导出文件(格式为tar压缩文件) 容器ID或容器名称
或
docker export 容器ID或容器名称 > 容器导出文件(格式为tar压缩文件) 

示例：
docker export -o $(pwd)/newtomcat.tar mytomcat
或
docker export mytomcat > $(pwd)/newtomcat.tar 

注释：
$(pwd)是docker支持的获取当前目录路径的方法，与linux的pwd类似
$(pwd)/newtomcat.tar 表示在当前目录下生成一个newtomcat.tar压缩文件

备注：
容器可以不启动进行备份操作
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/9244d79a9ba444e789bb8c747e2cdd21~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 2、docker 容器的迁移与恢复 (导入)

```javascript
javascript复制代码docker import 容器导出文件(格式为tar压缩文件) 新镜像名称[:版本号]
或
docker import /URL 新镜像名称[:版本号]

示例：
docker import $(pwd)/newtomcat.tar newtomcat:v1.0
或
docker import http://example.com/exampleimage.tgz example/imagerepo
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/01db7c766d874bf7a9d16cb9ac4f3f31~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 方式二：docker 镜像的备份、恢复与迁移

#### 1、docker 镜像的备份 (导出)

```scss
scss复制代码docker save -o 镜像导出文件(格式为tar压缩文件) 镜像ID或镜像名称[:版本号]
或
docker save 镜像ID或镜像名称[:版本号] > 镜像导出文件(格式为tar压缩文件)

示例：
docker save -o $(pwd)/mytomcat.tar newtomcat:v1.0
或
docker save newtomcat:v1.0 > $(pwd)/mytomcat.tar 
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/2f11d87db54746be8f421a064176414f~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 2、docker 镜像的迁移与恢复 (导入)

```bash
bash复制代码docker load -i 镜像导出文件(格式为tar压缩文件)
或
docker load < 镜像导出文件(格式为tar压缩文件)

示例：
docker load -i $(pwd)/mytomcat.tar
或
docker load < $(pwd)/mytomcat.tar
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/b3402b9628ba41378ad5ce02fea3a2e5~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
注意：用户既可以使用 `docker load` 来导入`镜像存储文件`到本地镜像库，也可以使用 `docker import` 来导入一个`容器快照`到本地镜像库。这两者的区别在于`容器快照文件`将丢弃所有的`历史记录和元数据信息`（即仅保存容器当时的快照状态），而镜像存储文件将`保存完整记录，体积也要大`。此外，`容器快照文件`方式导入可以`重新指定镜像标签等元数据信息`。

### 方式三：docker 数据卷的备份、恢复与迁移

#### 1、docker 数据卷的备份 (导出)

```javascript
javascript复制代码//单个数据卷的备份
docker run --volumes-from 数据卷容器ID/数据卷容器名称 -v 宿主机备份目录:容器备份目录 镜像ID/镜像名称[:版本号] tar cvf 容器目录/数据卷压缩文件(格式为tar压缩文件) 容器数据卷文件/目录

//多个数据卷的备份
docker run --volumes-from 数据卷容器ID/数据卷容器名称 -v 宿主机备份目录:容器备份目录 镜像ID/镜像名称[:版本号] tar cvf 容器目录/数据卷压缩文件(格式为tar压缩文件) 容器数据卷文件1/目录1 容器数据卷文件2/目录2

示例：
//单个数据卷的备份
docker run --volumes-from mycentos -v $(pwd):/backup centos tar cvf /backup/newcentos.tar /containerVolume

//多个数据卷的备份
docker run --volumes-from mycentos -v $(pwd):/backup centos tar cvf /backup/newcentos.tar /containerVolume1 /containerVolume2

//如果想要在执行完备份指令后，删除临时容器，请在run 后面加上--rm属性，表示在执行完后立即删除该容器
docker run --rm --volumes-from mycentos -v $(pwd):/backup centos tar cvf /backup/newcentos.tar /containerVolume
```

注意：

1. 数据卷容器可以`不启动(即容器退出停止)`进行备份操作
2. 这里的`数据卷压缩文件的路径`要选择导出到`容器备份目录下`，即 如果`容器备份目录`为 / backup，则`数据卷压缩文件的路径`为`/backup/newcentos.tar`，因为`宿主机备份目录`与`容器备份目录`做了`数据卷挂载`，只有将`数据卷压缩文件的导出路径`选择在`容器备份目录`下，才能同步到`宿主机备份目录`下。

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/227f0e2ebcc14152a10b70377843b463~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 2、docker 数据卷的迁移与恢复 (导入)

```javascript
javascript复制代码//单个数据卷 与 多个数据卷的 数据卷恢复指令相同
docker run --volumes-from 需要恢复数据的数据卷容器ID/名称 -v 宿主机备份目录:容器备份目录 镜像ID/镜像名称[:版本号] tar xvf 容器备份目录/数据卷压缩文件(格式为tar压缩文件)

示例：
docker run --volumes-from mycentos -v $(pwd):/backup centos tar xvf /backup/newcentos.tar

//如果想要在执行完数据恢复指令后，删除临时容器，请在run 后面加上--rm属性，表示在执行完后立即删除该容器
docker run --rm --volumes-from mycentos -v $(pwd):/backup centos tar xvf /backup/newcentos.tar
```

注意：

1. 需要恢复数据的数据卷容器可以`不启动(即容器退出停止)`进行数据恢复操作
2. 如果要把数据卷恢复到`新的容器`中，那么`新的容器`中的`数据卷`要与之前`备份的容器数据卷的路径和名称要一致`，(即：之前要`备份的容器数据卷`为`/data` 或者 `/var/containerVolume`，那么`新容器`的`数据卷`的路径和名称也要为`/data` 或者 `/var/containerVolume`)，例子：之前需要备份的容器与宿主机的挂载情况为`-v ~/hostVolume:/containerVolume`，那么需要备份的新容器与宿主机的挂载情况为：`-v ~/host:/containerVolume`，`即新容器数据卷的路径和名称 要与 备份的容器数据卷路径和名称必须一致，为/containerVolume`，宿主机的数据卷路径和名称可以不一致
3. 这里的`数据卷压缩文件`要选择`容器备份目录下`的，(即 如果`容器备份目录`为`/backup`，则`数据卷导出文件的路径`为`/backup/newcentos.tar`)

1、删除数据卷容器 mycentos 中的数据卷里的 data.txt 文件，模拟数据的丢失
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/3245cfa6f76f4243a0b01ce7a887bc1a~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

2、对丢失数据的数据卷容器 mycentos 进行数据的恢复
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/b358638585f04dd49247121dc02aadd6~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

> 本文由 [简悦 SimpRead](https://link.juejin.cn/?target=http%3A%2F%2Fksria.com%2Fsimpread%2F) 转码， 原文地址 [blog.csdn.net](https://link.juejin.cn/?target=https%3A%2F%2Fblog.csdn.net%2Fqq_39135287%2Farticle%2Fdetails%2F103011859)