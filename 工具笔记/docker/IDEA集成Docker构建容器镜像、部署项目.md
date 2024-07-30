# IDEA集成Docker构建容器镜像、部署项目

## 一、前言

  在[上一篇文章](https://juejin.cn/post/7154453417392340999)中已经介绍了 [docker](https://link.juejin.cn?target=https%3A%2F%2Fwww.docker.com%2F) 可视化界面 portainer 的安装与使用, 下面正式进入到 IDEA 集成 Docker 构建容器镜像，部署项目的讲解。

## 二、开启 docker 的 tcp 远程访问

**由于使用 IDEA 来构建容器镜像，部署项目对于 Linux 服务器上的 docker 宿主机来说是一种远程操作，而远程操作 docker 默认是关闭的，就需要我们开启远程访问**

```ruby
//1、编辑docker.service
vim /usr/lib/systemd/system/docker.service

//2、修改ExecStart属性，在后面添加-H tcp://0.0.0.0:2375 -H unix:///var/run/docker.sock
ExecStart=/usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock -H tcp://0.0.0.0:2375 -H unix:///var/run/docker.sock

//3、刷新配置，重启服务
systemctl daemon-reload
systemctl restart docker
```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/9171434cba3f489ebfa46ab780b1eadb~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/9b06bb80b1e24a308e2d33d631a41b35~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**打开浏览器，在地址栏中输入`http://Linux的ip地址:2375/version`，出现如下图片中的相关信息，则表示成功开启 docker 的 tcp 远程访问**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/78728975584449969df25aca20ee07d5~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

## 三、通过 docker 的 maven 插件构建镜像

### 方式一：不使用 Dockerfile 来构建镜像

**1、在 pom.xml 中添加如下配置，更多相关配置信息请查看：[配置详解](https://link.juejin.cn?target=https%3A%2F%2Fmy.oschina.net%2Feacdy%2Fblog%2F1648300)**

```xml
<build>
    <!-- 打包后的文件名称 -->
    <finalName>app</finalName>

    <plugins>
        <!-- Maven 插件 -->
        <plugin>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-maven-plugin</artifactId>
            <!-- 项目基于maven pom多模块的开发的，需要设置goal-repackage属性为true，否则打包后依赖文件没有一起打包，导致镜像内没有可以运行的程序文件 -->
            <executions>
               <execution>
                   <goals>
                       <goal>repackage</goal>
                   </goals>
               </execution>
            </executions>
            <configuration>
              <includeSystemScope>true</includeSystemScope>
            </configuration>
        </plugin>

        <!--使用docker-maven-plugin插件，官网：https://github.com/spotify/docker‐maven‐plugin-->
        <plugin>
            <groupId>com.spotify</groupId>
            <artifactId>docker-maven-plugin</artifactId>
            <version>1.0.0</version>

            <!--将插件绑定在某个phase执行-->
            <executions>
                <execution>
                    <id>build-image</id>
                    <!--将插件绑定在package这个phase上。也就是说，用户只需执行mvn package，就会自动执行mvn docker:build-->
                    <phase>package</phase>
                    <goals>
                        <goal>build</goal>
                    </goals>
                </execution>
            </executions>

            <configuration>
                <!--指定生成的镜像名-->
                <imageName>${project.artifactId}</imageName>
                <!--指定标签，可添加多个imageTag，为同一个镜像指定多个标签-->
                <imageTags>
                    <imageTag>latest</imageTag>
                </imageTags>

                <!-- 用于指定基础镜像，类似于Dockerfile中的FROM指令 -->
                <baseImage>java:8u111</baseImage>

                <!--
                   类似于Dockerfile的ENTRYPOINT指令,
                   由于tomcat的session id的生成主要通过java.security.SecureRandom生成随机数来实现，导致启动过程很慢
                   通过-Djava.security.egd=file:/dev/./urandom参数可以加快随机数产生过程
                -->
                <entryPoint>["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/${project.build.finalName}.jar"]</entryPoint>

                <!-- 这里是复制 jar 包到 docker 容器指定目录配置 -->
                <resources>
                    <resource>
                        <targetPath>/</targetPath>
                        <!--指定需要复制项目jar包的所在路径，${project.build.directory}表示target目录 -->
                        <directory>${project.build.directory}</directory>
                        <!-- 用于指定需要复制的文件。${project.build.finalName}.jar指的是打包后的jar包文件　-->
                        <include>${project.build.finalName}.jar</include>
                    </resource>
                </resources>

                <!--指定远程 docker api地址-->
                <dockerHost>http://192.168.198.124:2375</dockerHost>
                <!-- 如需重复构建相同标签名称的镜像，可将forceTags设为true，这样就会覆盖构建相同标签的镜像。 -->
                <forceTags>true</forceTags>
            </configuration>
        </plugin>
    </plugins>
</build>
```

**以上配置会自动生成如下的 Dockerfile 文件**

```bash
# Base images 基础镜像
FROM java:8u111

#ADD  app.jar文件将拷贝到容器根目录下，拷贝过去会自动解压
ADD app.jar /

#ENTRYPOINT 应用启动命令 参数设定
#由于tomcat的session id的生成主要通过java.security.SecureRandom生成随机数来实现，导致启动过程很慢
#通过-Djava.security.egd=file:/dev/./urandom参数可以加快随机数产生过程
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app.jar"]
```

**2、在 windows 的命令提示符下 或者 IDEA 集成的 Terminal 窗口，进入到工程所在的目录，输入以下命令，进行打包、构建和上传镜像**

```xml
/**
 * mvn clean package：表示打包项目
 * docker:build：表示构建docker镜像
 **/
mvn clean package docker:build


/**
 * 如果在pom.xml中添加了如下配置，则在执行mvn package，就会自动执行mvn docker:build
 * 即可以省略docker:build，命令为 mvn clean package
 **/
<executions>
    <execution>
	<id>build-image</id>
	<phase>package</phase>
	<goals>
	    <goal>build</goal>
	</goals>
    </execution>
</executions>


/**
 * 如果需要把镜像上传到私有仓库或者阿里云仓库中，则需要进行以下两步操作
 **/

//1、修改<imageName>标签，上传到私有仓库，则配置如下
<imageName>Linux的ip地址:5000/${project.artifactId}</imageName>

//上传到阿里云仓库，则配置如下
<imageName>registry.cn-地域名称.aliyuncs.com/你的命名空间名称/${project.artifactId}</imageName>

//2、在命令行后面添加 -DpushImage：表示推送镜像到仓库中
mvn clean package docker:build -DpushImage
或者
mvn clean package -DpushImage (需要在pom.xml中配置<executions>的相关信息)
```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/21cf813a36b744c49cb367737c7aaf4a~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/e1ecf74bad384cf7ad6afee4fa4d515f~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**3、运行镜像，产生容器实例。注意： 第二个 7001 端口 (即：容器端口)，是你项目的 application.yml / application.properties 配置文件中 server.port 指定的端口**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ffb2569aaa914e9cb4c2752d886ed12e~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**4、访问项目**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/29774c67b9fc41f4b9c8a7c5df184035~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 方式二：通过 Dockerfile 实现细腻化的镜像构建

**由于在很多场景下，我们希望使用 Dockerfile 进行更精确、有可读性地构建容器镜像，接下来就让我们来了解一下，如何通过 Dockerfile 进行镜像的构建**

**1、首先，在项目的 src/main 路径下，创建一个 docker 目录，并在 docker 目录下新建一个 Dockerfile 文件，其内容如下所示：**

```bash
# Base images 基础镜像
FROM java:8u111

#MAINTAINER 维护者信息
MAINTAINER wubin<1035644768@qq.com>

#VOLUME：挂载目录
VOLUME /temp

#ADD  将app.jar文件将拷贝到容器中，默认拷贝到根路径下
#也可以直接写成ADD app.jar /app.jar 或者 ADD app.jar /
ADD app.jar app.jar

#修改app.jar这个文件的访问时间和修改时间为当前时间，而不会修改文件的内容。
RUN bash -c "touch /app.jar"

#EXPOSE 容器暴露端口
EXPOSE 7001

#ENTRYPOINT 应用启动命令 参数设定
#由于tomcat的session id的生成主要通过java.security.SecureRandom生成随机数来实现，导致启动过程很慢
#通过-Djava.security.egd=file:/dev/./urandom参数可以加快随机数产生过程
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app.jar"]
```

**2、修改 pom.xml，不再指定`<baseImage>`和`<entrypoint>`标签，而是使用`<dockerDirectory>`指定 Dockerfile 所在的路径**

```xml
<build>
  <!-- 打包后的文件名称 -->
  <finalName>app</finalName>

  <plugins>
      <!-- Maven 插件 -->
      <plugin>
          <groupId>org.springframework.boot</groupId>
          <artifactId>spring-boot-maven-plugin</artifactId>
          <!-- 项目基于maven pom多模块的开发的，需要设置goal-repackage属性为true，否则打包后文件依赖文件没有一起打包，然后镜像内没有可以运行的程序文件,显示错误no main manifest attribute, in /app.jar -->
          <executions>
              <execution>
                  <goals>
                      <goal>repackage</goal>
                  </goals>
              </execution>
          </executions>
          <configuration>
              <includeSystemScope>true</includeSystemScope>
          </configuration>
      </plugin>

      <!--使用docker-maven-plugin插件，官网：https://github.com/spotify/docker‐maven‐plugin-->
      <plugin>
          <groupId>com.spotify</groupId>
          <artifactId>docker-maven-plugin</artifactId>
          <version>1.0.0</version>

          <!--将插件绑定在某个phase执行-->
          <executions>
              <execution>
                  <id>build-image</id>
                  <!--将插件绑定在package这个phase上。也就是说，用户只需执行mvn package，就会自动执行mvn docker:build-->
                  <phase>package</phase>
                  <goals>
                      <goal>build</goal>
                  </goals>
              </execution>
          </executions>

          <configuration>
              <!--指定生成的镜像名-->
              <imageName>${project.artifactId}</imageName>
              <!--指定标签，可添加多个imageTag，为同一个镜像指定多个标签-->
              <imageTags>
                  <imageTag>latest</imageTag>
              </imageTags>

              <!-- 指定 Dockerfile 路径-->
              <dockerDirectory>${project.basedir}/src/main/docker</dockerDirectory>

              <!-- 这里是复制 jar 包到 docker 容器指定目录配置 -->
              <resources>
                  <resource>
                      <targetPath>/</targetPath>
                      <!--指定需要复制项目jar包的所在路径，${project.build.directory}表示target目录 -->
                      <directory>${project.build.directory}</directory>
                      <!-- 用于指定需要复制的文件。${project.build.finalName}.jar指的是打包后的jar包文件　-->
                      <include>${project.build.finalName}.jar</include>
                  </resource>
              </resources>

              <!--指定远程 docker api地址-->
              <dockerHost>http://192.168.198.124:2375</dockerHost>
              <!-- 如需重复构建相同标签名称的镜像，可将forceTags设为true，这样就会覆盖构建相同标签的镜像。 -->
              <forceTags>true</forceTags>
          </configuration>
      </plugin>
  </plugins>
</build>
```

**3、执行相关命令，与方式一：不使用 Dockerfile 来构建镜像的步骤 2 一样，这里不再重复**

## 四、通过 IDEA 的 Docker 插件构建镜像

### 1、安装 Docker 插件

**1.1、在顶部工具栏中找到 File → Settings**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/6a1391c51e704b5b8773d266e426fdc8~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**1.2、找到 Plugins，点击 “Browse repositories” 按钮**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/27fc711449794b5baa8951f1a80d175b~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**1.3、在搜索框输入 Docker，选择 Docker 插件，点击 “Install” 按钮进行安装，然后点击 “Close” 按钮**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/a03d5a6bc6ee405f82aea0d2a770766b~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**3.2、可以看到 Docker 插件已经被我们安装上了，然后点击 "Apply" 按钮，再点击 "OK" 按钮，最后重启 IDEA 即可生效**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20779d1cdd744c75ae525d20dbf53cd8~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 2、配置 Docker 服务

**2.1、在顶部工具栏中找到 File → Settings，进入到 Settings 设置页面中，找到 Build，Execution，Deployment → Docker，点击 "+"，添加一个 docker 连接**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/5ae69ebb9c9648748872d8be4890da97~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2.2、在 Engine API URL 中输入你的 docker 服务地址，格式为：tcp://Linux(即: docker 宿主机) 的 ip 地址: 2375，配置好后，idea 会自动检测，然后在左下方输出 "connection successful"，然后点击 "Apply" 按钮，再点击 "OK" 按钮**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/e432051b4f154dcebdd71a921a2e988d~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2.3、选择 IDEA 的 Docker 窗口，点击 "绿色运行按钮"，连接 Linux 服务器上的 docker，连接成功之后，会显示 Containers 和 Images，即：docker 中已有的容器和镜像**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/dfecedbbc8b942bd84186c3b53f52941~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/61264ffca4504f11969179496c263342~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

### 3、通过 Docker 插件构建镜像

**1、首先，在项目的 src/main 路径下，创建一个 docker 目录，并在 docker 目录下新建一个 Dockerfile 文件，其内容如下所示：**

```bash
bash复制代码# Base images 基础镜像
FROM java:8u111

#MAINTAINER 维护者信息
MAINTAINER wubin<1035644768@qq.com>

#VOLUME：挂载目录
VOLUME /temp

#ADD  将microservicecloud-eureka-7001-1.0-SNAPSHOT.jar文件将拷贝到容器中，默认拷贝到根路径下
#注意：microservicecloud-eureka-7001-1.0-SNAPSHOT.jar的名称前的microservicecloud-eureka-7001对应<artifactId>标签中的内容，1.0-SNAPSHOT对应<version>标签中的内容
ADD microservicecloud-eureka-7001-1.0-SNAPSHOT.jar app.jar

RUN bash -c "touch /app.jar"

#EXPOSE 容器暴露端口
EXPOSE 7001

#ENTRYPOINT 应用启动命令 参数设定
#由于tomcat的session id的生成主要通过java.security.SecureRandom生成随机数来实现，导致启动过程很慢
#通过-Djava.security.egd=file:/dev/./urandom参数可以加快随机数产生过程
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app.jar"]
```

**2、创建 Dockerfile 启动项**

**2.1、选择 Edit Configurations…**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/7bc3b6891cb148bd85d7dce8c595a885~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2.2、点击 "+"，找到 Docker，选择 Dockerfile**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/08d2585daf49417d918b5104704a8eec~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2.3、配置 Dockerfile 启动项的相关信息**
 ![image.png](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/51234080fc5c4fa68026d380937b4eb3~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp) **注意： 容器端口，是你项目的 application.yml / application.properties 配置文件中 server.port 指定的端口**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/bc732c8b09ad4abc947f2ecd2028a582~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ac1e3fa4ebb149dfbd85d345f7811bfd~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/6b499b15f22343e8b5b92c1b0003a910~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**3、在 pom.xml 文件中添加 SpringBoot 的 maven 插件，如果不添加，运行容器时，会报错，错误信息为：no main manifest attribute, in /xxx.jar**

```xml
<build>
   <plugins>
       <plugin>
           <groupId>org.springframework.boot</groupId>
           <artifactId>spring-boot-maven-plugin</artifactId>
           <!-- 项目基于maven pom多模块的开发的，需要设置goal-repackage属性为true，否则打包后文件依赖文件没有一起打包，然后镜像内没有可以运行的程序文件 -->
           <executions>
               <execution>
                   <goals>
                       <goal>repackage</goal>
                   </goals>
               </execution>
           </executions>
           <configuration>
               <includeSystemScope>true</includeSystemScope>
           </configuration>
       </plugin>
   </plugins>
</build>
```

**4、执行 mvn clean install 命令，打包项目并安装到本地的 maven 仓库中**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/aeb93094220046bd962ae3420bd7363c~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**5、在本地 maven 仓库中找到刚才安装好的 microservicecloud-eureka-7001-1.0-SNAPSHOT.jar，拷贝到项目的 src/main/docker 目录下，并运行 Docker 启动项，Docker 插件会自动帮我们构建项目镜像，`并启动容器实例`**

**因为我们在 Dockerfile 文件中配置了`ADD microservicecloud-eureka-7001-1.0-SNAPSHOT.jar app.jar`，而 Dockerfile 文件是放在项目的 `src/main/docker` 目录下，所以它会在`当前目录(即：docker目录)下`寻找`microservicecloud-eureka-7001-1.0-SNAPSHOT.jar`**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b02ba467e24748db91f610a1ff61c8bd~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**6、访问项目**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/52bc591cc5794e329a9ebd1999094b48~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**改进：前面说了，我们需要把项目的 jar 包拷贝到 docker 目录下，然后再运行，有什么办法能够不拷贝项目的 jar 包到 docker 目录下，直接运行呢？解决方案如下：**

**1、删除之前的 docker 目录，在`项目的根目录下`，新建一个 Dockerfile 文件，内容如下：**

**注意：需要将之前的`ADD microservicecloud-eureka-7001-1.0-SNAPSHOT.jar app.jar` 修改为 `ADD /target/microservicecloud-eureka-7001-1.0-SNAPSHOT.jar app.jar`，让它去读取 target 目录下的项目 jar 包**

```bash
# Base images 基础镜像
FROM java:8u111

#MAINTAINER 维护者信息
MAINTAINER wubin<1035644768@qq.com>

#VOLUME：挂载目录
VOLUME /temp

#ADD  将microservicecloud-eureka-7001-1.0-SNAPSHOT.jar文件将拷贝到容器中，默认拷贝到根路径下
ADD /target/microservicecloud-eureka-7001-1.0-SNAPSHOT.jar app.jar

RUN bash -c "touch /app.jar"

#EXPOSE 容器暴露端口
EXPOSE 7001

#ENTRYPOINT 应用启动命令 参数设定
#由于tomcat的session id的生成主要通过java.security.SecureRandom生成随机数来实现，导致启动过程很慢
#通过-Djava.security.egd=file:/dev/./urandom参数可以加快随机数产生过程
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app.jar"]
```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/1068900f42764189a3a36aced9e9584b~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2、修改 Docker 启动项，重新指定 Dockerfile 文件的所在路径**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/62a0cbd6f68940f19d73108c7acceee9~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**3、删除之前运行的项目容器实例 和 项目镜像**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b583f4885a884727aa1f554256e97466~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ec108bac6a834425b4e600c93361d30a~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**4、执行 mvn clean package 命令，把项目的 jar 包安装到当前项目的 target 目录下，最后运行 Docker 启动项**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/4958a8dedb5c4261a9bced8c051ce8fe~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**小提示：我们也可以通过 IDEA 的 Docker 插件，进行如下操作：**

**1、运行镜像，创建容器实例**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/a0f2ac06062c43568675cd0ff183f460~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2b9d27cca1c84fd29574d8fb94738ac0~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/a6157cc308f44c98967a1aa4d01500ce~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)

**2、拉取镜像**
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/98392a423eec4ce3a47a03cee217bcb6~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)
 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/58d563c4e78d449298994959732beb12~tplv-k3u1fbpfcp-zoom-in-crop-mark:1512:0:0:0.awebp)