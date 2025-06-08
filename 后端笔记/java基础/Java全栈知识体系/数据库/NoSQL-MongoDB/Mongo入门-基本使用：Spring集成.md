[#](#mongo入门-基本使用-spring集成) Mongo入门 - 基本使用：Spring集成
===================================================

> 本文为主要介绍Spring Data对MongoDB原生API的封装，比如Spring-data-mongo，MongoTemplate等。以及原生API和Spring data系列之间的关系。@pdai

* [Mongo入门 - 基本使用：Spring集成](#mongo%E5%85%A5%E9%97%A8---%E5%9F%BA%E6%9C%AC%E4%BD%BF%E7%94%A8spring%E9%9B%86%E6%88%90)
  + [Spring Data 与 MongoDB](#spring-data-%E4%B8%8E-mongodb)
    - [Spring Data的层次结构](#spring-data%E7%9A%84%E5%B1%82%E6%AC%A1%E7%BB%93%E6%9E%84)
    - [springboot-data-mongo层次结构](#springboot-data-mongo%E5%B1%82%E6%AC%A1%E7%BB%93%E6%9E%84)
  + [mongodb+Java用法](#mongodbjava%E7%94%A8%E6%B3%95)
    - [使用方式及依赖包的引入](#%E4%BD%BF%E7%94%A8%E6%96%B9%E5%BC%8F%E5%8F%8A%E4%BE%9D%E8%B5%96%E5%8C%85%E7%9A%84%E5%BC%95%E5%85%A5)
    - [具体使用中文档的参考](#%E5%85%B7%E4%BD%93%E4%BD%BF%E7%94%A8%E4%B8%AD%E6%96%87%E6%A1%A3%E7%9A%84%E5%8F%82%E8%80%83)
    - [一些案例的参考](#%E4%B8%80%E4%BA%9B%E6%A1%88%E4%BE%8B%E7%9A%84%E5%8F%82%E8%80%83)
      * [原生方式](#%E5%8E%9F%E7%94%9F%E6%96%B9%E5%BC%8F)
      * [spring-data-mongo](#spring-data-mongo)

[#](#spring-data-与-mongodb) Spring Data 与 MongoDB
-------------------------------------------------

> 在初学使用者而言，常会分不清Spring-data-jpa, spring-data-mongo, springboot-data-mongo-starter以及mongo-driver之间的关联关系， 本节将带你理解它们之间的关系。

### [#](#spring-data的层次结构) Spring Data的层次结构

首先让我们回顾下Spring runtime体系：

![](/images/db/mongo/mongo-x-usage-spring-4.png)

Spring Data是基于Spring runtime体系的：

> 下面这个图能够直观反映出它们之间的依赖关系，以及包中类之间的以来关系。@pdai

![](/images/db/mongo/mongo-x-usage-spring-5.png)

### [#](#springboot-data-mongo层次结构) springboot-data-mongo层次结构

我们通过引入`springboot-data-mongo-starter`包来看它们之间的层次结构：

![](/images/db/mongo/mongo-x-usage-spring-1.png)

[#](#mongodb-java用法) mongodb+Java用法
-----------------------------------

> 所以通过上面分析我们可以得到基于mongodb+Java的常见用法：

### [#](#使用方式及依赖包的引入) 使用方式及依赖包的引入

* 引入`mongodb-driver`, 使用最原生的方式通过Java调用mongodb提供的Java driver;
* 引入`spring-data-mongo`, 自行配置使用spring data 提供的对MongoDB的封装
  + 使用`MongoTemplate` 的方式
  + 使用`MongoRespository` 的方式
* 引入`spring-data-mongo-starter`, 采用spring autoconfig机制自动装配，然后再使用`MongoTemplate`或者`MongoRespository`方式。

### [#](#具体使用中文档的参考) 具体使用中文档的参考

[spring-data/mongodb 官方的参考文档在新窗口打开](https://docs.spring.io/spring-data/mongodb/docs/3.0.3.RELEASE/reference/html/#preface)

![](/images/db/mongo/mongo-x-usage-spring-2.png)

### [#](#一些案例的参考) 一些案例的参考

#### [#](#原生方式) 原生方式

* 前文我们展示的Java通过[mongodb-driver操作mongodb示例](/md/db/nosql-mongo/mongo-x-usage-4.html)。
* [官方mongo-java-driver 例子在新窗口打开](http://mongodb.github.io/mongo-java-driver/3.12/driver/getting-started/quick-start/)

#### [#](#spring-data-mongo) spring-data-mongo

* [官方spring-data-mongodb 例子在新窗口打开](https://spring.io/projects/spring-data-mongodb#samples)

![](/images/db/mongo/mongo-x-usage-spring-3.png)