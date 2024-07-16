# Docker容器数据卷与数据卷容器

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154441046083141645)中已经介绍了 Dockerfile 解析与镜像制作, 下面正式进入到 [docker](https://link.juejin.cn/?target=https%3A%2F%2Fwww.docker.com%2F) 容器数据卷与数据卷容器。

## 二、容器数据卷

### 1、什么是容器数据卷

  docker 的理念将运行的环境打包形成容器运行，运行可以伴随容器，但是我们对数据的要求是希望持久化，容器之间可以共享数据，Docker 容器产生的数据，如果不通过 docker commit 生成新的镜像，使得数据作为容器的一部分保存下来，那么当容器被删除之后，数据也就没了，为了能够保存数据，在 docker 容器中使用卷。卷就是文件或者目录，存在于一个或者多个容器中，但是不属于联合文件系统，因此能够绕过 Union File System 提供一些用于持久化数据或共享数据的特点。

### 2、容器数据卷的作用与特性

  容器数据卷是一个特殊的文件或者目录，它将主机文件或者目录直接映射进容器中，可供一个或多个容器使用。容器数据卷设计的目的就是为了 数据的持久化，它完全独立与容器的生命周期。因此，容器删除时，不会删除其挂载的数据卷，也不会存在类似的垃圾机制对容器存在的数据卷进行处理。

**容器数据卷的特性：**

- 数据卷可以在容器之间进行数据共享和重用
- 对数据卷里的内容做更改不会影响镜像的更新
- 对数据卷里的内容做修改，能直接生效，无论是在容器内操作还是本地操作
- 数据卷的生命周期一直持续到没有容器使用它为止，即使挂载数据卷的容器已经被删除。
- 数据卷在容器启动时初始化，如果容器使用的镜像在挂载点包含了数据，这些数据会拷贝到新初始化的数据卷中

### 3、容器数据卷的添加

#### 方式一：通过命令添加数据卷

##### 匿名目录挂载

匿名目录挂载只需要写容器内目录或者文件即可，而宿主机对应的目录会在`/var/lib/docker/volumes`路径下生成

```ini
ini复制代码//以交互模式运行容器，并使用-v 匿名挂载容器数据卷
docker run -it -v 容器内目录/文件的绝对路径[:rw/ro] -p 主机端口:容器端口 --name=容器名称 镜像ID/镜像名称[:版本号]

//以后台方式运行容器，并使用-v 匿名挂载容器数据卷 (推荐)
docker run -d -v 容器内目录/文件的绝对路径[:rw/ro] -p 主机端口:容器端口 --name=容器名称 镜像ID/镜像名称[:版本号]

//注意：如果出现Docker挂载宿主机目录显示cannot open directory .:Permission denied
解决办法：在挂载目录后面 多加一个--privileged=true参数即可
```

案例：使用 centos 容器内的 根目录 (/) 下的 centosVolume 目录 匿名挂载到宿主机中

1、创建并运行 centos 容器，同时匿名挂载数据卷

```arduino
arduino复制代码//这里没有使用--name=容器名称 去指定容器名称，则docker随机一个容器名称
docker run -it -v /centosVolume centos
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/ea0c0e41319a499db2e9f5fe6b7201e2~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

2、查看数据卷是否挂载成功

```scss
scss
复制代码docker inspect 81b687fb8e88 (容器ID)
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/08a7b4ef8a1d4fb8b980fb4bfabad053~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
可以看到，centos 容器内的`/centosVolume`数据卷挂载到宿主机`/var/lib/docker/volumes`路径下的`/0a4ea838c43ccc9af377af6d2e641b2c9fd4977c4a56408d76d31c8719b9dd8f/_data`目录了

##### 具名目录挂载

具名目录挂载相对于匿名目录挂载，就是在宿主机生成对应的目录时可以指定该目录的名称，同样目录也会在`/var/lib/docker/volumes`路径下生成。例如：匿名目录挂载生成的对应宿主机目录为`0a4ea838c43ccc9af377af6d2e641b2c9fd4977c4a56408d76d31c8719b9dd8f`一串随机的数字，而具名目录挂载就是可以将这一串随机的数字改成指定的目录名称

```ini
ini复制代码//以交互模式运行容器，并使用-v 具名挂载容器数据卷
docker run -it -v 目录名称:容器内目录/文件的绝对路径[:rw/ro] -p 主机端口:容器端口 --name=容器名称 镜像ID/镜像名称[:版本号]

//以后台方式运行容器，并使用-v 具名挂载容器数据卷 (推荐)
docker run -d -v 目录名称:容器内目录/文件的绝对路径[:rw/ro] -p 主机端口:容器端口 --name=容器名称 镜像ID/镜像名称[:版本号]

//注意：如果出现Docker挂载宿主机目录显示cannot open directory .:Permission denied
解决办法：在挂载目录后面 多加一个--privileged=true参数即可
```

案例：使用 centos 容器内的 根目录 (/) 下的 centosVolume 目录 匿名挂载到宿主机中

1、创建并运行 centos 容器，同时匿名挂载数据卷

```arduino
arduino复制代码//这里没有使用--name=容器名称 去指定容器名称，则docker随机一个容器名称
docker run -it -v hostVolume:/myVolume centos
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/5dea1511ce9f4015a3c8d8d844e91c47~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

2、查看数据卷是否挂载成功

```scss
scss
复制代码docker inspect 8961c0a39ce8 (容器ID)
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/f397a7d45d1a4915825317c14932241d~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
可以看到，centos 容器内的`/myVolume`数据卷挂载到 宿主机的`/var/lib/docker/volumes/hostVolume/_data`目录了，这时的宿主机目录名称不在是一串随机的数字了，而是我们指定的目录名称`hostVolume`。

##### 指定目录挂载

指定目录挂载就是我们可以将容器内部的数据卷指定挂载到宿主机的某一文件或者目录下

```ini
ini复制代码//以交互模式运行容器，并使用-v 挂载容器数据卷
docker run -it -v 宿主机目录/文件的绝对路径:容器内目录/文件的绝对路径[:rw/ro] -p 主机端口:容器端口 --name=容器名称 镜像ID/镜像名称[:版本号]

//以后台方式运行容器，并使用-v 挂载容器数据卷 (推荐)
docker run -d -v 宿主机目录/文件的绝对路径:容器内目录/文件的绝对路径[:rw/ro] -p 主机端口:容器端口 --name=容器名称 镜像ID/镜像名称[:版本号]

//注意：如果出现Docker挂载宿主机目录显示cannot open directory .:Permission denied
解决办法：在挂载目录后面 多加一个--privileged=true参数即可
```

案例：在 Host 宿主机的 /root 目录下使用 hostVolume 目录 挂载数据卷到 centos 容器内的 根目录 (/) 下的 containerVolume 目录

1、创建并运行 centos 容器，同时挂载数据卷

```arduino
arduino复制代码//这里没有使用--name=容器名称 去指定容器名称，则docker随机一个容器名称
docker run -it -v /root/hostVolume:/containerVolume centos
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/1ec0a7047788406cb012b38db71c2d53~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
可以看到，此时由 root@localhost 转变成为 root@13243e227243 (容器 ID)，表示我们已经由宿主机进入到 centos 容器中。

2、查看数据卷是否挂载成功
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/b9fb070749e54bada0c0296a98df945d~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
可以看到`centos容器`的`根目录`下多了一个 containerVolume 目录，`宿主机`的 `/root目录`下多了一个 hostVolume 目录

同时还可以在`宿主机`中使用指令`docker inspect 容器ID/容器名称`来查看是否挂载成功
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/bcca3bcde26a41aa9b1e84e26e75b0d2~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

3、容器与宿主机之间进行通信
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/4627692484cc428d9b042e95829b44e0~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

4、关闭容器后，更改宿主机 hostVolume 目录中的 host.txt 文件，容器再次启动后数据仍然同步
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/dbb5f635517d4f91ae1a63ba9e4115a7~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

#### 方式二：通过 DockerFile 添加数据卷

案例：在 Host 宿主机的 /root 目录下创建一个 DockerFile 文件 (`名称随意`)，并通过 docker build 指令生成镜像来添加数据卷

1、在 Host 宿主机的 /root 目录下创建一个 DockerFile 文件，并添加如下内容到文件中

```bash
bash复制代码#基于centos镜像进行构建
FROM centos

#数据卷只能指定容器数据卷，不能指定宿主机数据卷，因为并不能够保证在所有的宿主机上都存在这样的特定目录。
VOLUME ["/dataVolumeContainer1","/dataVolumeContainer2"]

#以 /bin/bash方式启动
CMD /bin/bash
```

2、使用如下指令，把编写的 DockerFile 文件执行生成镜像，`注意：命令最后面是空格 + .`

```css
css
复制代码docker build -f 宿主机中DockerFile文件的绝对路径 -t 新镜像名称[:版本号] .
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/5a5ffeda124e4d1c8cbf527c9db77355~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

3、运行我们生成的 new-centos 镜像，就能够查看到在容器内中生成的数据卷
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/e8d9468ac6c64101a42611242a11ec87~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

4、那么容器内的数据卷文件 / 目录地址已经知道，对应的宿主机文件 / 目录的地址怎么查看？通过如下指令

```
复制代码docker inspect 容器ID/容器名称
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/b7b14640335d470d9fa59d767f5ae309~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

## 三、数据卷容器

### 1、什么是数据卷容器

  命名的容器`已挂载数据卷`，其他的容器通过挂载这个容器 (父容器) 实现数据共享，挂载数据卷的容器，称为数据卷容器。通过数据卷容器可以实现容器间的数据共享。

### 2、添加数据卷容器

```ini
ini
复制代码docker run -it/-d  -p 主机端口:容器端口 --name=容器名称 --volumes-from 数据卷容器ID/数据卷容器名称 生成数据卷容器的镜像ID/镜像名称[:版本号]
```

案例：创建父容器，并在父容器的数据卷中添加数据，以挂载父容器生成子容器，实现数据共享

1、启动父容器，并在父容器的 dataVolumeContainer1 目录下新增内容
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/cbdf1360fe8c47e19ca8be84644d7906~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

2、基于父容器生成子容器 son-centos，注意是在`宿主机中`使用如下指令

```arduino
arduino
复制代码docker run -it --name=son-centos --volumes-from father-centos new-centos
```

![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/16992757da1344fb97666d7cbd4fa788~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

3、子容器添加数据，父容器查看数据
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/0233de71bb0e40be961cefb11a726e5d~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

4、删除父容器，子容器数据依然保留
![img](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/c0c881aa106f442a8727832d25e71fad~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

> 本文由 [简悦 SimpRead](https://link.juejin.cn/?target=http%3A%2F%2Fksria.com%2Fsimpread%2F) 转码， 原文地址 [blog.csdn.net](https://link.juejin.cn/?target=https%3A%2F%2Fblog.csdn.net%2Fqq_39135287%2Farticle%2Fdetails%2F102987288)