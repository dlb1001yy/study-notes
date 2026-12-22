Ubuntu 22.04 LTS 安装 Docker 及国内镜像源踩坑与排错全纪录

摘要

本篇文章完整记录了在 Ubuntu 22.04.5 LTS 环境下安装 Docker 过程中遇到的各种经典网络、语法、权限“大坑”，并给出了最实用的“真机探测”国内镜像源有效性的高级技巧。希望通过这篇避坑指南，能帮助大家少走弯路。

------

一、 经典踩坑：GPG 密钥下载与 APT 源 404 报错

1. 错误现象：`gpg: no valid OpenPGP data found`

在添加 Docker 官方或阿里云密钥时，如果图省事将长网址缩写成了官方主页：

```
curl -fsSL https://docker.com | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
# 或者
curl -fsSL https://aliyun.com | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
```

系统会直接抛出：

> **curl: (22) The requested URL returned error: 403**
> **gpg: no valid OpenPGP data found.**

**【原因分析】**：`https://docker.com` 或 `https://aliyun.com` 是普通的网页 HTML 源码，并非 GPG 密钥文件。此外，阿里云主页有防爬虫策略，直接 `curl` 会引发 `403 Forbidden`。

2. 错误现象：`E: The repository ... jammy Release does not have a Release file.`

由于配置了错误的 APT 源网址（如写成了 `https://docker.com` 或 `https://aliyun.com`），导致在运行 `sudo apt update` 时引发死锁和 404 报错：

text

```
Err:5 https://docker.com jammy Release
  404  Not Found [IP: 198.18.0.123 443]
E: Package 'docker-ce' has no installation candidate
```

------

二、 终极避坑：Ubuntu 自带源快捷安装

如果第三方源因网址拼写或网络原因频繁报错，在 **Ubuntu 22.04** 中最稳妥的办法是直接使用 Ubuntu 官方自带的软件包进行安装，完全跳过繁琐的第三方密钥配置：

bash

```
# 1. 彻底清除之前错误的配置文件
sudo rm -f /etc/apt/sources.list.d/docker.list
sudo rm -f /etc/apt/keyrings/docker.gpg

# 2. 直接使用 Ubuntu 系统自带官方源一键安装
sudo apt update
sudo apt install -y docker.io docker-compose
```

------

三、 权限解耦：免 sudo 运行 Docker

安装完成后，直接运行 `docker ps` 会遭遇权限拒绝：

> **permission denied while trying to connect to the docker API at unix:///var/run/docker Sock**

【解决方案】

无需重启电脑，通过将当前用户划分至 `docker` 用户组，并使用 `newgrp` 临时刷新组权限：

```
# 将当前用户加入 docker 组
sudo usermod -aG docker $USER

# 使权限修改在当前终端立即生效
newgrp docker

# 测试是否成功
docker ps
```

请谨慎使用此类代码。

*提示：`newgrp docker` 仅在当前终端窗口有效，建议后续注销并重新登录系统以使权限全局永久生效。*

------

四、 严谨实战：无需配置，直接“真机测试”国内加速源有效性

由于国内网络环境和政策调整，许多曾经流行的高校镜像源（如南京大学、上海交通大学等）已对外部网络关闭或返回 `403 Forbidden`。在盲目修改 `/etc/docker/daemon.json` 之前，可以用以下方法验证源的真实下载能力。

1. 利用 Docker 域名拼接特性进行强行拉取测试：

```
# 测试 DaoCloud 镜像源（实测：飞速，推荐 👍）
time docker pull docker.m.daocloud.io/library/alpine:latest

# 测试 南京大学 镜像源（实测：返回 403 错误 ❌）
time docker pull docker.nju.edu.cn/library/alpine:latest
```

2. 将 100% 验证有效的国内源写入配置：

确定可用的加速源后，再行编辑 `/etc/docker/daemon.json`：

bash

```
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json <<-'EOF'
{
  "registry-mirrors": [
    "https://daocloud.io",
    "https://iscas.ac.cn"
  ]
}
EOF

# 重启 Docker 引擎
sudo systemctl daemon-reload
sudo systemctl restart docker
```

------

五、 语法陷阱：Docker Compose 的版本命令差异

在项目目录下执行容器编排构建时，如果遇到以下错误：

> **unknown shorthand flag: 'd' in -d**
> **Usage: docker [OPTIONS] COMMAND [ARG...]**

【原因及解法】

这是因为通过不同渠道安装的 `Compose` 版本工具，其语法格式存在差异。请自查并对应调整：

1. **如果你使用的是旧版独立的 `docker-compose` 工具**：
   子命令之间**带有连字符**。正确语法为：

   bash

   ```
   docker-compose up -d --build
   ```

2. **如果你使用的是新版 Docker 官方的 `compose` 插件**：
   `compose` 作为 `docker` 的**空格子命令**。正确语法为：

   bash

   ```
   docker compose up -d --build
   ```


------

总结

部署 Docker 时，务必注意**不要自行缩写官方长网址**。善用 `time docker pull <源域名>/<镜像名>` 可以在不破坏系统配置的前提下，快速筛选出当前网络下最快的加速源。

*分类：Linux 运维 / Docker / 踩坑日记*
*标签：Ubuntu 22.04, Docker, 镜像加速, 权限拒绝, Docker Compose*