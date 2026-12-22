# Docker compose简介与安装

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154453122687959076)中已经介绍了 [docker](https://link.juejin.cn?target=https%3A%2F%2Fwww.docker.com%2F) 私有仓库的搭建与配置, 下面正式进入到 docker compose 简介与安装的讲解。

## 二、docker compose 简介

  前面我们使用 Docker 的时候，定义 Dockerfile 文件，然后使用 docker build 打包成镜像、使用 docker run 运行 容器等命令。然而微服务架构的应用系统一般包含若干个微服务，每个微服务一般都会部署多个实例，如果每个微服务都要手动启动和停止，那么效率之低，维护量之大可想而知。

  Docker Compose 是一个用来定义和运行复杂应用的 Docker 开源项目，负责实现对 Docker 容器集群的快速编排，它允许用户通过一个单独的`docker-compose.yml`模板文件 (YAML 格式) 来定义一组相关联的应用容器为一个项目，在配置文件中，所有的容器通过 services 来定义，然后使用 docker-compose 脚本来启动、停止和重启应用，非常适合组合使用多个容器进行开发的场景。

## 三、docker compose 与 Docker 兼容性

| docker compose 文件格式版本 | docker 版本 |
| --------------------------- | ----------- |
| 3.8                         | 19.03.0+    |
| 3.7                         | 18.06.0+    |
| 3.6                         | 18.02.0+    |
| 3.5                         | 17.12.0+    |
| 3.4                         | 17.09.0+    |
| 3.3                         | 17.06.0+    |

想了解更多版本兼容详情，请点击查看[官方文档](https://link.juejin.cn?target=https%3A%2F%2Fdocs.docker.com%2Fcompose%2Fcompose-file%2F%23reference-and-guidelines)

## 四、docker compose 安装

### 方式一：python-pip 方式安装

#### 1、安装 python 所需依赖

```shell
yum install -y gcc libffi-devel python-devel openssl-devel
```

![img](../../../Typora-Images/external/e0199adea210fde4.webp)
 ![img](../../../Typora-Images/external/91a7b3adb789b5f4.webp)

#### 2、安装 epel-release

```shell
yum install -y epel-release
```

![img](../../../Typora-Images/external/7fdbcbfccbe0c04a.webp)

#### 3、安装 python-pip

```shell
yum install -y python-pip
```

![img](../../../Typora-Images/external/049a4d787f5bbdb8.webp)
 ![img](../../../Typora-Images/external/70fab50ffe8589a0.webp)

#### 3、对安装好的 python-pip 进行升级

**由于 yum 安装的 python-pip 版本比较老，所以我们需要对其进行升级**

```scss
//1、查看python-pip的版本
pip --version

//2、升级python-pip
pip install --upgrade pip
```

![img](../../../Typora-Images/external/2b09912834c87c9a.webp)

#### 4、安装 docker-compose

```shell
pip install docker-compose
```

![img](../../../Typora-Images/external/39726019751867cc.webp)
 ![img](../../../Typora-Images/external/847c922c6188b7f5.webp)

#### 5、查看 docker-compose 版本，检验是否安装成功

```shell
docker-compose -version
```

![img](../../../Typora-Images/external/f1bba9c611bfea5e.webp)

### 方式二：[二进制](https://link.juejin.cn?target=https%3A%2F%2Fso.csdn.net%2Fso%2Fsearch%3Fq%3D%E4%BA%8C%E8%BF%9B%E5%88%B6%26spm%3D1001.2101.3001.7020)文件安装

**二进制文件安装又可分为：在线安装和离线安装**

#### 1、在线安装 docker-compose

##### 1.1、在线下载 docker-compose 二进制文件

```bash
curl -L https://github.com/docker/compose/releases/download/1.29.2/docker-compose-`uname -s`-`uname -m` -o /usr/local/bin/docker-compose
```

**如果 github 下载很慢的话，可以尝试如下源进行在线下载**

```bash
curl -L https://get.daocloud.io/docker/compose/releases/download/1.29.2/docker-compose-`uname -s`-`uname -m` -o /usr/local/bin/docker-compose
```

##### 1.2、设置 docker-compose 的可执行权限

```bash
sudo chmod +x /usr/local/bin/docker-compose
```

##### 1.3、查看 docker-compose 版本，检验是否安装成功

```bash
docker-compose -version
```

#### 2、离线安装 docker-compose

##### 2.1、离线下载 docker-compose 二进制文件

**如果觉得下载比较慢，我已经提供了 docker-compose 二进制文件：**

**链接：[pan.baidu.com/s/1ToniLlNm…](https://link.juejin.cn?target=https%3A%2F%2Fpan.baidu.com%2Fs%2F1ToniLlNmJqduy6gS6fXHVQ)**
 **提取码：kyf1**

**进入到 github 下载网址：[github.com/docker/comp…](https://link.juejin.cn?target=https%3A%2F%2Fgithub.com%2Fdocker%2Fcompose%2Freleases%2Ftag%2F1.29.2)，移动到页面最下方，并下载（提示：如果想要下载其它版本，请将链接最后的 1.29.2 改为其它版本号即可）**

![img](../../../Typora-Images/external/63048ea4ffb9ef61.webp)

##### 2.2、将下载好的 docker-compose 二进制文件，上传到 Linux 服务器

![img](../../../Typora-Images/external/920aa6ffdfdb63e4.webp)

##### 2.3、修改名称，并设置可执行权限

```shell
//1、修改为docker-compose
mv docker-compose-Linux-x86_64 docker-compose

//2、设置可执行权限
chmod +x docker-compose
```

![img](../../../Typora-Images/external/9ac0b4c7da1667bf.webp)

##### 2.4、将 docker-compose 移动至 /usr/local/bin/ 目录下

```bash
mv docker-compose /usr/local/bin/
```

![img](../../../Typora-Images/external/a1587c80057e8457.webp)
 **提示：将 docker-compose 移动至 /usr/local/bin/ 目录下，是因为 /usr/local/bin/ 目录已经配置了环境变量，可以直接使用 docker-compose 命令，不然我们需要带上 docker-compose 所在目录位置的前缀**

##### 2.5、查看 docker-compose 版本，检验是否安装成功

```shell
docker-compose -version
```

![img](../../../Typora-Images/external/22e05a638829ad7d.webp)

