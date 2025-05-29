# docker搭建onlyoffice及使用

## centos8.5安装docker

### 安装

yum install -y docker

检测 Docker 是否安装成功
yum list installed | grep docker

### 设置开机自启

systemctl enable docker

### 启动

systemctl start docker

查看版本
docker -v

## docker安装onlyoffice

拉取镜像pull OnlyOffice，建议指定版本号，其他版本在项目中可能遇到问题。
sudo docker pull onlyoffice/documentserver:7.3

### 运行

将本机的9000端口映射到docker的80端口上，访问时通过服务器ip：9000访问，并且用 -v 将本机机==/home/onlyOffice==文件夹挂载到docker的 /var/www/onlyoffice/documentserver/web-apps/wsData文件下，后续直接通过http请求读取对应的文件夹。JWT_SECRET填写自己定义的密钥，JWT_ENABLED设置为true开启token验证。

### 方式一：指定密钥和开启token

docker run -i -t -d -p 9000:80 -v /home/myOnlyOffice:/var/www/onlyoffice/documentserver/web-apps/wsData --env JWT_SECRET=VI71S3cGtXg96HgFWzQhblz1KwMc1Jzk -e JWT_ENABLED=true onlyoffice/documentserver:7.3

### 方式二：

docker run -i -t -d -p 9000:80 -v /home/myOnlyOffice:/var/www/onlyoffice/documentserver/web-apps/wsData onlyoffice/documentserver:7.3

推荐方式一，方式二可能出现重启服务后配置文件重置导致无法设置secret密钥的情况。

测试OnlyOffice服务
访问网址：http://172.17.0.1:9000/example/，需要以IP加端口方式访问，不能用localhost访问。

执行以下命令
根据http://172.17.0.1:9000页面上的提示，执行以下命令

sudo docker exec 856d790c064b sudo supervisorctl start ds:example

sudo docker exec 856d790c064b sudo sed 's,autostart=false,autostart=true,' -i /etc/supervisor/conf.d/ds-example.conf

若提示文档不能被保存，则关闭防火墙后重启docker，然后启动onlyoffice即可。
若提示安全令牌不正确，则使用以下命令检查secret密钥是否配置：
sudo docker exec 856d790c064b /var/www/onlyoffice/documentserver/npm/json -f /etc/onlyoffice/documentserver/local.json 'services.CoAuthoring.secret.session.string'

如果配置了则会显示密钥。

查看OnlyOffice版本号

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b30928b65a388a0fbf0b06576d09e6e7.png)


参考文档：

Docker安装实践（超简单） + 安装OnlyOffice_onlyoffice docker-CSDN博客

## linux安装natapp映射工具

在本地电脑安装虚拟机，在虚拟机上安装centos后。由于本地电脑暂时不能连接网线只能连接wifi，尝试了各种网络适配器的连接方式，本地电脑均不能连接虚拟机上的linux（本地电脑和虚拟机上的linux不在同一个网段），但是虚拟机上的linux可以ping通本地电脑和外网IP，所以通过natapp外网映射工具作为中间桥梁让本地电脑连接到虚拟机上的IP和端口用来测试onlyOffice。natapp的部署流程如下：

### 注册natapp并配置ip和端口；

在官网NATAPP-内网穿透 基于ngrok的国内高速内网映射工具下载linux版的客户端，将客户端文件（natapp）放在/download目录下；
给该客户端文件授权可执行的权限：chmod u+x natapp ；
执行命令启动客户端：./natapp -authtoken=XXXX
启动后，控制台会显示生成的外网地址，通过外网访问该地址即可访问到该linux的IP和配置的端口。
启动：/download目录下执行：./natapp -authtoken=32f063241bc276d1

## 安装字体和修改字号

### 安装字体：

准备字体文件
复制c:\windows\fonts文件夹中想要安装的字体，如“仿宋 常规”

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/887f94f0fe608204845cd2135059dd01.png)

粘贴到新建的“仿宋 常规”文件夹中

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/8236cf8e3adb4506892453af8e25f7d7.png)


使用FontCreator软件制作字体
点击File->Open打开字体文件(ttf格式，如果是ttc格式，按照软件提示点击下一步将文件转成ttf格式后重新进行本步骤打开对应的ttf文件即可），点击Font->Properties,修改FontFamily为字体名称，点击ok；

点击File->Export Font as->Export Desktop Font(ttf/otf),保存字体文件为ttf格式，导出文件如下图所示：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/cf7acdd74b5a59a33bdba04417679108.png)

使用Xftp将存放导出字体的fonts文件夹上传到“/home/fonts”目录下
进入OnlyOffice容器
docker exec -it 856d790c064b /bin/bash
删除容器下的原有字体，注意：若不需要删除原有字体则不执行本步骤
cd /usr/share/fonts/
rm -rf *
cd /var/www/onlyoffice/documentserver/core-fonts/
rm -rf *
退出容器
exit
在容器外面将字体复制到容器中，注意：文件夹一定要是“fonts”，需要覆盖容器下的“fonts文件夹。

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/55a45c852519870b3b55bae885fb56b8.png)

sudo docker cp /home/fonts 856d790c064b:/usr/share
进入容器
docker exec -it 856d790c064b /bin/bash
执行以下命令更新AllFonts.js文件
cd /usr/bin
./documentserver-generate-allfonts.sh
清除浏览器缓存后即可看到安装的字体

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/82b080f1c495d98bbaec2338830c25ed.png)


修改字号：
将容器中的app.js复制到根目录
docker cp 856d790c064b:/var/www/onlyoffice/documentserver/web-apps/apps/documenteditor/main/app.js ./
使用Xftp传输到本地后打开，把以下内容复制到{value:8,displayValue:"8"}前面，共3处:
{value:42,displayValue:"初号"},{value:36,displayValue:"小初"},{value:26,displayValue:"一号"},{value:24,displayValue:"小一"},{value:22,displayValue:"二号"},{value:18,displayValue:"小二"},{value:16,displayValue:"三号"},{value:15,displayValue:"小三"},{value:14,displayValue:"四号"},{value:12,displayValue:"小四"},{value:10.5,displayValue:"五号"},{value:9,displayValue:"小五"},{value:7.5,displayValue:"六号"},{value:6.5,displayValue:"小六"},{value:5.5,displayValue:"七号"},{value:5,displayValue:"八号"},
将修改后的app.js文件覆盖到容器中：
docker cp /app.js 856d790c064b:/var/www/onlyoffice/documentserver/web-apps/apps/documenteditor/main/app.js
重启容器
docker restart 856d790c064b

清除浏览器缓存后即可看到安装的字号

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/05ecbfe4ca763a0e0e991197410a02a9.png)

## 常见问题：

### 问题：启动项目后打开文件的时候提示token is not correctly

处理：

onlyoffice服务搭建过程中未添加自定义密钥，则会自动生成随机密钥。要获取默认密钥，请运行以下命令：

sudo docker exec 856d790c064b /var/www/onlyoffice/documentserver/npm/json -f /etc/onlyoffice/documentserver/local.json 'services.CoAuthoring.secret.session.string'
将获取到的密钥设置到项目中的application.properties文件：files.docservice.secret=6JLcrUAHV8SSMsk6fTG5iH0HwfMx8iau1

启动项目后打开文件的时候提示文件无法保存，请检查连接或联系管理员
处理：启动项目后，访问项目时不要使用127.0.0.1或者localhost，应使用IP地址访问如：http://172.16.1.111:9001

## 其他问题

若需要重新设置密钥，则按如下教程进行：
将配置文件复制到设定目录

 sudo docker cp 856d790c064b:/etc/onlyoffice/documentserver/local.json /home/myOnlyOffice
修改配置文件后覆盖到文档目录

 sudo docker cp /home/myOnlyOffice/local.json  856d790c064b:/etc/onlyoffice/documentserver/
进入容器

docker exec -it 856d790c064b /bin/bash
查看配置文件

cat /etc/onlyoffice/documentserver/local.json
为 OnlyOffice 设置密钥（JWT令牌） - ROYWANG

windows杀掉端口
查看端口号对应的进程号：

netstat -ano | findstr 8080

杀掉进程：

taskkill /f /pid 28808

springboot整合OnlyOffice
项目地址：

https://gitee.com/yinqi2030/JavaSpringOnlyOffice.git

在JavaSpringOnlyOffice\src\main\resources\application.properties文件中需配置的参数如下：

files.storage=E:\\yqfiles

server.port=9001

files.docservice.url.site=http://xabs7i.natappfree.cc/ #onlyoffice服务地址

files.docservice.secret=6JLcrUAHV8SSMsk6fTG5iH0HwfMx8iau #secret密钥

启动项目访问：http://ip:9001/即可对在线文档进行操作了

VUE组件封装方式调用onlyoffice服务
vue3脚手架搭建及运行的流程
安装nodejs
安装淘宝镜像：npm config set registry https://registry.npm.taobao.org
如果之前安装了2.0的脚手架，需要把它卸载掉，在控制台执行npm uninstall vue-cli -g 进行全局卸载
执行命令 npm install @vue/cli -g 下载vue3的脚手架
执行vue create 你的项目名称（注意不要有大写字母）
在项目路径下执行命令安装依赖：npm install
启动项目：npm run serve
启动如果报错ERROR Error: @vitejs/plugin-vue requires vue (>=3.2.13) or @vue/compiler-sfc to be present in the dependency tree. 则将vue升级到最新可用版本，在项目路径下：npm i vue@3.2.26
重新启动项目：npm run serve
运行onlyoffice官方给的整合VUE的案例
从 GitHub 存储库克隆项目：git clone GitHub - ONLYOFFICE/document-editor-vue: Vue component for ONLYOFFICE Document Server
更改 config/default.json 文件中文档服务器的地址："documentServerUrl": "http://documentserver/";
安装react：npm i react react-dom -D
使用以下命令生成Storybook：npm run build-storybook
启动Storybook：npm run storybook
访问项目：http://localhost:6006/
常见问题
springboot整合onlyOffice后，无法打开在线文档，无法编辑保存在线文档：

因为linux系统关闭了防火墙导致的，开启防火墙后正常。

参考以下两个资料

https://www.cnblogs.com/WangJianqiu/p/17373887.html

启动vue报错 vue (＞=3.2.13) or @vue/compiler-sfc_lijun_xiao2009的博客-CSDN博客

### 常见错误一：打开文档时提示下载失败

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/caf5fbb85c814805a50f9df0bd55bf15.png)


onlyoffice在创建文档的时候，会复制一个空白文档到指定的文件存储目录下，提示下载失败，大概率是文件夹没有写入权限导致的。

具体可进入容器，然后cd /var/log/onlyoffice/documentserver，查看各文件夹下的out.log日志文件来定位错误。

### 错误二：The document security token is not correctly formed

新版Onlyoffice的（JWT_ENABLED） 现在设置默认为 true。因此，解决方案是以“JWT_ENABLED=false”启动onlyoffice。所以onlyoffice的docker-compose.yml中我加了environment:- JWT_ENABLED="false"

### 错误三：提示：这份文件无法保存。请检查连接设置或联系你的管理员。当你点击ok按钮，系统将提示你下载文档。

经过对onlyoffice的开发不断增加对onlyoffice的理解也更多了。这个问题的主要原因是onlyoffice服务端无法调用我们传给onlyoffice服务器的回调地址或是我们传的回调接口返回的值是onlyoffice服务端无法识别的。如文档中要求接口返回{\"error\":0}表示回调成功。结果我们的接口没有返回或返回的值不是{\"error\":0}，这时onlyoffice服务端就是认为接口无法保存文档，这时这个提示就出来了。

### 错误四：下载文档空白

不知道大家有没有发现，当编辑完文档，然后关闭页面时，如果点击下载文档按钮，那么文档的内容可能会显示空白，或者文档的内容没有更新，仍然保持上次编辑时的内容，但如果点击在线编辑，却发现文档内容实际上已经变了。最后发现，当文档关闭后，word文档并没有实时的更新内容，需等待3-5秒，再下载文档时，才会正常。

而且发现，文档在线编辑过程中，word文件不会保存数据，只有在线编辑网页关闭3-4秒后，内容才会被写入word文件。

错误五：OnlyOffice前端界面出现“下载失败”
如果发现日志文件中存在：Error: DNS lookup xxx.xxx.xxx.xx(family:undefined, host:undefined) is not allowed. Because, It is private IP address.那么需要编辑配置文件允许私有ip通过：

编辑docker中/etc/onlyoffice/documentserver/default.json下的内容

"request-filtering-agent" : {
        "allowPrivateIPAddress": true,
        "allowMetaIPAddress": true
},

