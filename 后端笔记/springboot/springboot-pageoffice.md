#  springboot-pageoffice

##  一、简介

 springboot-pageoffice项目演示了在SpringBoot框架下如何使用PageOffice产品，此项目演示了PageOffice产品近90%的功能，每个PageOffice功能模块都以一个单独的Controller方式进行了展示，方便初学者学习和使用PageOffice产品。

## 二、Maven项目中引用PageOffice

### 1.下载pageoffice.jar

pageoffice.jar的所有Releases版本都已上传到了Maven中央仓库，具体您要引用哪个版本请在Maven中央仓库地址中查看，建议使用Maven中央仓库中pageoffice.jar的最新版本。(Maven中央仓库中pageoffice.jar的地址：[https://mvnrepository.com/artifact/com.zhuozhengsoft/pageoffice](https://gitee.com/link?target=https%3A%2F%2Fmvnrepository.com%2Fartifact%2Fcom.zhuozhengsoft%2Fpageoffice))

### 2.将服务器本地的jar添加到服务器本地仓库。

1. 拷贝pageoffice4.3.0.2.jar到D盘根目录；

2. 启动CMD命令窗口，输入：D: 回车，切换到D盘根目录下；

3. 输入下面的命令：

   ```bash
   mvn install:install-file -DgroupId=com.zhuozhengsoft -DartifactId=pageoffice -Dversion=4.3.0.2  -Dpackaging=jar  -Dfile=pageoffice4.3.0.2.jar
   ```

运行成功截图：

![beabdca15ba466c7961ca265fd4c51e8_680x444](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/beabdca15ba466c7961ca265fd4c51e8_680x444.png)

### 3.在pom.xml中添加依赖：

```
    <dependency>
		<groupId>com.zhuozhengsoft</groupId>
		<artifactId>pageoffice</artifactId>
		<version>4.3.0.2</version>
	</dependency>
```