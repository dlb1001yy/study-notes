[#](#springboot应用部署-打包成war部署) SpringBoot应用部署 - 打包成war部署
=======================================================

> 前文我们知道SpringBoot web项目默认打包成jar部署是非常方便的，那什么样的场景下还会打包成war呢？本文主要介绍SpringBoot应用打包成war包的示例。@pdai

* [SpringBoot应用部署 - 打包成war部署](#springboot%E5%BA%94%E7%94%A8%E9%83%A8%E7%BD%B2---%E6%89%93%E5%8C%85%E6%88%90war%E9%83%A8%E7%BD%B2)
  + [概述](#%E6%A6%82%E8%BF%B0)
  + [打包成war](#%E6%89%93%E5%8C%85%E6%88%90war)
    - [将pom中packaging设置为war类型](#%E5%B0%86pom%E4%B8%ADpackaging%E8%AE%BE%E7%BD%AE%E4%B8%BAwar%E7%B1%BB%E5%9E%8B)
    - [移除内嵌的Tomcat，并增加servlet-api的依赖包](#%E7%A7%BB%E9%99%A4%E5%86%85%E5%B5%8C%E7%9A%84tomcat%E5%B9%B6%E5%A2%9E%E5%8A%A0servlet-api%E7%9A%84%E4%BE%9D%E8%B5%96%E5%8C%85)
    - [启动类继承SpringBootServletInitialize](#%E5%90%AF%E5%8A%A8%E7%B1%BB%E7%BB%A7%E6%89%BFspringbootservletinitialize)
    - [maven打包成war的插件](#maven%E6%89%93%E5%8C%85%E6%88%90war%E7%9A%84%E6%8F%92%E4%BB%B6)
    - [打包测试](#%E6%89%93%E5%8C%85%E6%B5%8B%E8%AF%95)
  + [进一步理解](#%E8%BF%9B%E4%B8%80%E6%AD%A5%E7%90%86%E8%A7%A3)
    - [如何将三方jar打包进来？](#%E5%A6%82%E4%BD%95%E5%B0%86%E4%B8%89%E6%96%B9jar%E6%89%93%E5%8C%85%E8%BF%9B%E6%9D%A5)
    - [如何打包成jar包呢？](#%E5%A6%82%E4%BD%95%E6%89%93%E5%8C%85%E6%88%90jar%E5%8C%85%E5%91%A2)
    - [如何打包成docker镜像呢？](#%E5%A6%82%E4%BD%95%E6%89%93%E5%8C%85%E6%88%90docker%E9%95%9C%E5%83%8F%E5%91%A2)
  + [示例源码](#%E7%A4%BA%E4%BE%8B%E6%BA%90%E7%A0%81)

[#](#概述) 概述
-----------

> 前文我们知道SpringBoot web项目默认打包成jar部署是非常方便的，那什么样的场景下还会打包成war呢？

这主要是由于在早期没有SpringBoot时，一些老的项目已经通过Tomcat独立部署war包，并构建了相应的部署体系和闭环。而且对于老的成熟的项目不期望在投入精力去升级和改造，只需要最小大家的保证运行稳定，为了投入和产出的平衡。

在这种情况下，如果有一些必要性的更新（比如高危漏洞的修复），需要编译成war包。

[#](#打包成war) 打包成war
-------------------

> 这里以一个Helloworld项目（[SpringBoot入门 - 创建第一个Hello world工程](/md/spring/springboot/springboot-x-hello-world.html)）为例打包成war。

### [#](#将pom中packaging设置为war类型) 将pom中packaging设置为war类型

默认是jar类型，需要添加或者改成war类型

```
<groupId>tech.pdai</groupId>
<artifactId>103-springboot-demo-helloworld-build-war</artifactId>
<packaging>war</packaging>
<version>1.0-SNAPSHOT</version>

```

### [#](#移除内嵌的tomcat-并增加servlet-api的依赖包) 移除内嵌的Tomcat，并增加servlet-api的依赖包

因为默认内嵌了tomcat，所以需要移除；并增加servlet-api相关的包。

![](/images/spring/springboot/springboot-x-war-1.png)

```
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <exclusions>
        <exclusion>
            <artifactId>spring-boot-starter-tomcat</artifactId>
            <groupId>org.springframework.boot</groupId>
        </exclusion>
    </exclusions>
</dependency>
<dependency>
    <groupId>javax.servlet</groupId>
    <artifactId>javax.servlet-api</artifactId>
    <scope>provided</scope>
</dependency>

```

### [#](#启动类继承springbootservletinitialize) 启动类继承SpringBootServletInitialize

修改项目默认启动方式，启动类继承SpringBootServletInitializer类并重写configure()方法

![](/images/spring/springboot/springboot-x-war-2.png)

完整代码如下

```
/**
 * @author pdai
 */
@SpringBootApplication
@RestController
public class SpringBootHelloWorldApplication extends SpringBootServletInitializer {

    /**
     * main interface.
     *
     * @param args args
     */
    public static void main(String[] args) {
        SpringApplication.run(SpringBootHelloWorldApplication.class, args);
    }

    /**
     * hello world.
     *
     * @return hello
     */
    @GetMapping("/hello")
    public ResponseEntity<String> hello() {
        return new ResponseEntity<>("hello world", HttpStatus.OK);
    }

    @Override
    protected SpringApplicationBuilder configure(SpringApplicationBuilder builder) {
        return builder.sources(SpringBootHelloWorldApplication.class);
    }
}

```

### [#](#maven打包成war的插件) maven打包成war的插件

使用maven-war-plugin插件进行打包

```
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-war-plugin</artifactId>
    <version>3.3.1</version>
    <configuration>
        <failOnMissingWebXml>false</failOnMissingWebXml>
    </configuration>
</plugin>

```

### [#](#打包测试) 打包测试

通过maven 进行打包测试

![](/images/spring/springboot/springboot-x-war-3.png)

[#](#进一步理解) 进一步理解
-----------------

> 通过几个问题进一步理解。

### [#](#如何将三方jar打包进来) 如何将三方jar打包进来？

> 在项目中我们经常需要使用第三方的Jar，比如某些SDK，这些SDK没有直接发布到公开的maven仓库中，这种情况下如何使用这些三方JAR呢？

请参看：[SpringBoot应用部署 - 使用第三方JAR包](/md/spring/springboot/springboot-x-deploy-jar-3rd.html)

### [#](#如何打包成jar包呢) 如何打包成jar包呢？

请参看：[SpringBoot应用部署 - 打包成jar部署](/md/spring/springboot/springboot-x-deploy-jar.html)

### [#](#如何打包成docker镜像呢) 如何打包成docker镜像呢？

请参看：[SpringBoot应用部署 - 打包成docker镜像](/md/spring/springboot/springboot-x-deploy-docker.html)

[#](#示例源码) 示例源码
---------------

https://github.com/realpdai/tech-pdai-spring-demos