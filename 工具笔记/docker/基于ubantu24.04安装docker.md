1.更新包索引
sudo apt update

2.安装依赖包
sudo apt install apt-transport-https ca-certificates curl software-properties-common

3.添加docker官方密钥

curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
4.添加docker官方APT仓库

sudo add-apt-repository "deb [arch=amd64] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable"
5.更新包索引

sudo apt update
6.安装docker引擎

sudo apt install docker-ce
7.启动docker

sudo systemctl start docker
8.设置开机启动

sudo systemctl enable docker
9.查看docker版本

sudo docker --version
10.更改镜像源，处理daemon异常无法拉取镜像

sudo nano /etc/docker/daemon.json

{
     "registry-mirrors": [
         "https://do.nark.eu.org",
         "521: Web server is down",
         "https://docker.m.daocloud.io",
         "https://dockerproxy.com",
         "https://docker.mirrors.ustc.edu.cn",
         "403 Forbidden"
     ]
}

sudo systemctl daemon-reload
sudo systemctl restart docker