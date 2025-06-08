[#](#▶springboot应用部署-打包成jar部署) ▶SpringBoot应用部署 - 打包成jar部署
=========================================================

> 我们知道spring-boot-starter-web默认已经集成了web容器（tomcat)，在部署前只需要将项目打包成jar即可。那么怎么将springboot web项目打包成jar呢？本文主要介绍常见的几种方式。@pdai

* [▶SpringBoot应用部署 - 打包成jar部署](#springboot%E5%BA%94%E7%94%A8%E9%83%A8%E7%BD%B2---%E6%89%93%E5%8C%85%E6%88%90jar%E9%83%A8%E7%BD%B2)
  + [概述](#%E6%A6%82%E8%BF%B0)
  + [打包成jar](#%E6%89%93%E5%8C%85%E6%88%90jar)
    - [通过Maven打包成jar](#%E9%80%9A%E8%BF%87maven%E6%89%93%E5%8C%85%E6%88%90jar)
    - [通过Idea打包成jar](#%E9%80%9A%E8%BF%87idea%E6%89%93%E5%8C%85%E6%88%90jar)
  + [进一步理解](#%E8%BF%9B%E4%B8%80%E6%AD%A5%E7%90%86%E8%A7%A3)
    - [如何将三方jar打包进来？](#%E5%A6%82%E4%BD%95%E5%B0%86%E4%B8%89%E6%96%B9jar%E6%89%93%E5%8C%85%E8%BF%9B%E6%9D%A5)
    - [如何打包成war包呢？](#%E5%A6%82%E4%BD%95%E6%89%93%E5%8C%85%E6%88%90war%E5%8C%85%E5%91%A2)
    - [如何打包成docker镜像呢？](#%E5%A6%82%E4%BD%95%E6%89%93%E5%8C%85%E6%88%90docker%E9%95%9C%E5%83%8F%E5%91%A2)

[#](#概述) 概述
-----------

我们知道spring-boot-starter-web默认已经集成了web容器（tomcat)，在部署前只需要将项目打包成jar即可。那么怎么将springboot web项目打包成jar呢？

[#](#打包成jar) 打包成jar
-------------------

> 这里以一个Helloworld项目（[SpringBoot入门 - 创建第一个Hello world工程](/md/spring/springboot/springboot-x-hello-world.html)）为例打包成jar。

### [#](#通过maven打包成jar) 通过Maven打包成jar

> 通过Maven打包成jar，最为常用，因为可以脚本化，这是所有自动化部署的前提。

首先， 在pom中使用SpringBoot的build插件

```
<build>
    <plugins>
        <plugin>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-maven-plugin</artifactId>
        </plugin>
    </plugins>
</build>

```

然后通过如下步骤进行build

![](/images/spring/springboot/springboot-x-jar-8.png)

### [#](#通过idea打包成jar) 通过Idea打包成jar

> 此外一些IDE工具也集成了打包的功能，我们看下如下通过idea打包成jar。

1. File栏选择Project Structure

![](/images/spring/springboot/springboot-x-jar-1.png)

2. 在Artifacts下添加jar

![](/images/spring/springboot/springboot-x-jar-2.png)

3. 选择module，main class等

![](/images/spring/springboot/springboot-x-jar-3.png)

4. 确认编译后的jar输出位置

![](/images/spring/springboot/springboot-x-jar-4.png)

5. 进行build

![](/images/spring/springboot/springboot-x-jar-5.png)

点击build/rebuild

![](/images/spring/springboot/springboot-x-jar-6.png)

6. 编译后的jar

![](/images/spring/springboot/springboot-x-jar-7.png)

[#](#进一步理解) 进一步理解
-----------------

> 通过几个问题进一步理解。

### [#](#如何将三方jar打包进来) 如何将三方jar打包进来？

> 在项目中我们经常需要使用第三方的Jar，比如某些SDK，这些SDK没有直接发布到公开的maven仓库中，这种情况下如何使用这些三方JAR呢？

请参看：[SpringBoot应用部署 - 使用第三方JAR包](/md/spring/springboot/springboot-x-deploy-jar-3rd.html)

### [#](#如何打包成war包呢) 如何打包成war包呢？

请参看：[SpringBoot应用部署 - 打包成war部署](/md/spring/springboot/springboot-x-deploy-war.html)

### [#](#如何打包成docker镜像呢) 如何打包成docker镜像呢？

请参看：[SpringBoot应用部署 - 打包成docker镜像](/md/spring/springboot/springboot-x-deploy-docker.html)