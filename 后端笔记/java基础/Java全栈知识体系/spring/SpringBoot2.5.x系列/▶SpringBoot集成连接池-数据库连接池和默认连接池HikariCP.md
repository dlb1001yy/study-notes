[#](#▶springboot集成连接池-数据库连接池和默认连接池hikaricp) ▶SpringBoot集成连接池 - 数据库连接池和默认连接池HikariCP
===================================================================================

> 本文主要介绍数据库连接池，以及SpringBoot集成默认的HikariCP的实践。@pdai

* [▶SpringBoot集成连接池 - 数据库连接池和默认连接池HikariCP](#springboot%E9%9B%86%E6%88%90%E8%BF%9E%E6%8E%A5%E6%B1%A0---%E6%95%B0%E6%8D%AE%E5%BA%93%E8%BF%9E%E6%8E%A5%E6%B1%A0%E5%92%8C%E9%BB%98%E8%AE%A4%E8%BF%9E%E6%8E%A5%E6%B1%A0hikaricp)
  + [知识准备](#%E7%9F%A5%E8%AF%86%E5%87%86%E5%A4%87)
    - [什么是数据库连接池？](#%E4%BB%80%E4%B9%88%E6%98%AF%E6%95%B0%E6%8D%AE%E5%BA%93%E8%BF%9E%E6%8E%A5%E6%B1%A0)
    - [数据库连接池基本原理？](#%E6%95%B0%E6%8D%AE%E5%BA%93%E8%BF%9E%E6%8E%A5%E6%B1%A0%E5%9F%BA%E6%9C%AC%E5%8E%9F%E7%90%86)
    - [有哪些常见的数据库连接池？](#%E6%9C%89%E5%93%AA%E4%BA%9B%E5%B8%B8%E8%A7%81%E7%9A%84%E6%95%B0%E6%8D%AE%E5%BA%93%E8%BF%9E%E6%8E%A5%E6%B1%A0)
  + [简单示例](#%E7%AE%80%E5%8D%95%E7%A4%BA%E4%BE%8B)
  + [进一步理解](#%E8%BF%9B%E4%B8%80%E6%AD%A5%E7%90%86%E8%A7%A3)
    - [SpringBoot2默认连接池HikariCP是如何起作用的？](#springboot2%E9%BB%98%E8%AE%A4%E8%BF%9E%E6%8E%A5%E6%B1%A0hikaricp%E6%98%AF%E5%A6%82%E4%BD%95%E8%B5%B7%E4%BD%9C%E7%94%A8%E7%9A%84)
    - [更多HikariCP配置参数？](#%E6%9B%B4%E5%A4%9Ahikaricp%E9%85%8D%E7%BD%AE%E5%8F%82%E6%95%B0)
    - [为什么HikariCP会成为默认连接池？](#%E4%B8%BA%E4%BB%80%E4%B9%88hikaricp%E4%BC%9A%E6%88%90%E4%B8%BA%E9%BB%98%E8%AE%A4%E8%BF%9E%E6%8E%A5%E6%B1%A0)
    - [更多常见的使用问题](#%E6%9B%B4%E5%A4%9A%E5%B8%B8%E8%A7%81%E7%9A%84%E4%BD%BF%E7%94%A8%E9%97%AE%E9%A2%98)
  + [源码示例](#%E6%BA%90%E7%A0%81%E7%A4%BA%E4%BE%8B)

[#](#知识准备) 知识准备
---------------

> 需要理解数据库连接池的基本原理，Java DataSource规范，常见的连接池等。部分内容整理自[百度百科在新窗口打开](https://baike.baidu.com/item/%E6%95%B0%E6%8D%AE%E5%BA%93%E8%BF%9E%E6%8E%A5%E6%B1%A0/1518538?fr=aladdin)

### [#](#什么是数据库连接池) 什么是数据库连接池？

> 什么是连接池，它要解决什么样的问题呢？

数据库连接池负责分配、管理和释放数据库连接，它允许应用程序重复使用一个现有的数据库连接，而不是再重新建立一个；释放空闲时间超过最大空闲时间的数据库连接来避免因为没有释放数据库连接而引起的数据库连接遗漏。这项技术能明显提高对数据库操作的性能。

### [#](#数据库连接池基本原理) 数据库连接池基本原理？

连接池基本的思想是在系统初始化的时候，将数据库连接作为对象存储在内存中，当用户需要访问数据库时，并非建立一个新的连接，而是从连接池中取出一个已建立的空闲连接对象。使用完毕后，用户也并非将连接关闭，而是将连接放回连接池中，以供下一个请求访问使用。而连接的建立、断开都由连接池自身来管理。同时，还可以通过设置连接池的参数来控制连接池中的初始连接数、连接的上下限数以及每个连接的最大使用次数、最大空闲时间等等。也可以通过其自身的管理机制来监视数据库连接的数量、使用情况等。

数据库连接池的最小连接数和最大连接数的设置要考虑到下列几个因素：

* 最小连接数

是连接池一直保持的数据库连接，所以如果应用程序对数据库连接的使用量不大，将会有大量的数据库连接资源被浪费。

* 最大连接数

是连接池能申请的最大连接数，如果数据库连接请求超过此数，后面的数据库连接请求将被加入到等待队列中，这会影响之后的数据库操作。

* 最小连接数与最大连接数差距

最小连接数与最大连接数相差太大，那么最先的连接请求将会获利，之后超过最小连接数量的连接请求等价于建立一个新的数据库连接。不过，这些大于最小连接数的数据库连接在使用完不会马上被释放，它将被放到连接池中等待重复使用或是空闲超时后被释放。

### [#](#有哪些常见的数据库连接池) 有哪些常见的数据库连接池？

> 开源的数据库连接池众多，这里我们需要了解曾经常用的开源数据库连接池及其被淘汰原因，并了解目前最常用的数据库连接池。

* **C3P0(被淘汰：历史悠久，过于复杂，性能差)**

是一个开放源代码的JDBC连接池，它在lib目录中与Hibernate一起发布，包括了实现jdbc3和jdbc2扩展规范说明的Connection 和Statement 池的DataSources 对象。由于一度是Hibernate内置的数据库连接池而被开发者熟知，但是由于性能和复杂度，官方已经放弃维护。

* **DBCP（被淘汰：依赖Commons-Pool，性能差）** DBCP（DataBase Connection Pool）属于Apache顶级项目Commons中的核心子项目。但DBCP并不是独立实现连接池功能的，它内部依赖于Commons-Pool项目，连接池最核心的“池”，就是由Commons-Pool组件提供的，因此，DBCP的性能实际上就是Pool的性能。

终于在tomcat 7.0版本中，tomcat重新设计开发出了一套连接池（**Tomcat JDBC Pool**）并且于13年9月发布了Commons-Pool 2.0。命脉已经更新的DBCP终于在14年2月份发布了DBCP2.0。但是，毕竟由于长时间没有更新突破的DBCP，已经被人放弃了。

* **BoneCP（被淘汰：为解决C3P0/DBCP性能而生，后续出现了更高性能的hikariCP，BoneCP也不再更新）**

是一个快速、开源的数据库连接池。帮用户管理数据连接，让应用程序能更快速地访问数据库。

BoneCP的出现主要是为了解决C3P0/DBCP连接池性能问题，有一些测试表明其性能提升了25倍。

后来出现了更高性能的hikariCP，BoneCP也不再更新，所以BoneCP目前也很少被使用。

* **Druid**

Druid功能最为全面，sql拦截等功能，统计数据较为全面，具有良好的扩展性

[#](#简单示例) 简单示例
---------------

> 主要展示HikariCP的使用配置等。

如下是常用的HikariCP的使用配置

```
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/test_db?useSSL=false&autoReconnect=true&characterEncoding=utf8
    driver-class-name: com.mysql.cj.jdbc.Driver
    username: root
    password: bfXa4Pt2lUUScy8jakXf
    # 指定为HikariDataSource
    type: com.zaxxer.hikari.HikariDataSource
    # hikari连接池配置
    hikari:
      #连接池名
      pool-name: HikariCP
      #最小空闲连接数
      minimum-idle: 5
      # 空闲连接存活最大时间，默认10分钟
      idle-timeout: 600000
      # 连接池最大连接数，默认是10
      maximum-pool-size: 10
      # 此属性控制从池返回的连接的默认自动提交行为,默认值：true
      auto-commit: true
      # 此属性控制池中连接的最长生命周期，值0表示无限生命周期，默认30分钟
      max-lifetime: 1800000
      # 数据库连接超时时间,默认30秒
      connection-timeout: 30000
      # 连接测试query
      connection-test-query: SELECT 1

```

[#](#进一步理解) 进一步理解
-----------------

> 通过如下几个问题，进一步理解HikariCP。

### [#](#springboot2默认连接池hikaricp是如何起作用的) SpringBoot2默认连接池HikariCP是如何起作用的？

> 从SpringBoot自动初始化配置 和 默认的数据源 两个角度理解。

* **SpringBoot自动初始化配置**

关键代码如下

![](/images/spring/springboot/springboot-hikari-1.png)

然后可以找到HikariCP数据源的配置

![](/images/spring/springboot/springboot-hikari-2.png)

你可以发现，为了支持动态更新配置（基于MXBean)，这里还设计了一层HikariConfigMXBean接口

* **为什么说是默认的数据源呢**？

首先，springboot-starter-jdbc中默认加载了Hikari

![](/images/spring/springboot/springboot-hikari-3.png)

其次，在配置初始化或者加载时都是第一个被加载的

```
private static <T extends DataSource> MappedDataSourceProperties<T> lookupPooled(ClassLoader classLoader,
    Class<T> type) {
  MappedDataSourceProperties<T> result = null;
  result = lookup(classLoader, type, result, "com.zaxxer.hikari.HikariDataSource",
      HikariDataSourceProperties::new);
  result = lookup(classLoader, type, result, "org.apache.tomcat.jdbc.pool.DataSource",
      TomcatPoolDataSourceProperties::new);
  result = lookup(classLoader, type, result, "org.apache.commons.dbcp2.BasicDataSource",
      MappedDbcp2DataSource::new);
  result = lookup(classLoader, type, result, "oracle.ucp.jdbc.PoolDataSourceImpl",
      OraclePoolDataSourceProperties::new, "oracle.jdbc.OracleConnection");
  return result;
}

```

### [#](#更多hikaricp配置参数) 更多HikariCP配置参数？

从代码的角度，你已经可以看到，可以配置如下：

![](/images/spring/springboot/springboot-hikari-2.png)

更具体的可以看[官方配置在新窗口打开](https://github.com/brettwooldridge/HikariCP)或者如下[深蓝Blog总结翻译的配置在新窗口打开](http://www.lanxinbase.com/?p=2482)

| 属性 | 描述 | 构造器默认值 | 默认配置validate之后的值 | validate重置 |
| --- | --- | --- | --- | --- |
| autoCommit | 自动提交从池中返回的连接 | TRUE | TRUE | – |
| connectionTimeout | 等待来自池的连接的最大毫秒数 | SECONDS.toMillis(30) = 30000 | 30000 | 如果小于250毫秒，则被重置回30秒 |
| idleTimeout | 连接允许在池中闲置的最长时间 MINUTES.toMillis(10) = 600000 | 600000 | 如果idleTimeout+1秒>maxLifetime 且 maxLifetime>0，则会被重置为0（代表永远不会退出）；如果idleTimeout!=0且小于10秒，则会被重置为10秒 |  |
| maxLifetime | 池中连接最长生命周期 | MINUTES.toMillis(30) = 1800000 | 1800000 | 如果不等于0且小于30秒则会被重置回30分钟 |
| connectionTestQuery | 如果您的驱动程序支持JDBC4，我们强烈建议您不要设置此属性 | null | null | – |
| minimumIdle | 池中维护的最小空闲连接数 | -1 | 10 | minIdle<0或者minIdle>maxPoolSize,则被重置为maxPoolSize |
| maximumPoolSize | 池中最大连接数，包括闲置和使用中的连接 | -1 | 10 | 如果maxPoolSize小于1，则会被重置。当minIdle<=0被重置为DEFAULT\_POOL\_SIZE则为10;如果minIdle>0则重置为minIdle的值 |
| metricRegistry | 该属性允许您指定一个 Codahale / Dropwizard MetricRegistry 的实例，供池使用以记录各种指标 | null | null | – |
| healthCheckRegistry | 该属性允许您指定池使用的Codahale / Dropwizard HealthCheckRegistry的实例来报告当前健康信息 | null | null | – |
| poolName | 连接池的用户定义名称，主要出现在日志记录和JMX管理控制台中以识别池和池配置 | null | HikariPool-1 | – |
| initializationFailTimeout | 如果池无法成功初始化连接，则此属性控制池是否将 fail fast | 1 | 1 | – |
| isolateInternalQueries | 是否在其自己的事务中隔离内部池查询，例如连接活动测试 | FALSE | FALSE | – |
| allowPoolSuspension | 控制池是否可以通过JMX暂停和恢复 | FALSE | FALSE | – |
| readOnly | 从池中获取的连接是否默认处于只读模式 | FALSE | FALSE – |  |
| registerMbeans | 是否注册JMX管理Bean（MBeans） | FALSE | FALSE – |  |
| catalog | 为支持 catalog 概念的数据库设置默认 catalog driver | default | null | – |
| connectionInitSql | 该属性设置一个SQL语句，在将每个新连接创建后，将其添加到池中之前执行该语句。 | null | null | – |
| driverClassName | HikariCP将尝试通过仅基于jdbcUrl的DriverManager解析驱动程序，但对于一些较旧的驱动程序，还必须指定driverClassName | null | null | – |
| transactionIsolation | 控制从池返回的连接的默认事务隔离级别 | null | null | – |
| validationTimeout | 连接将被测试活动的最大时间量 | SECONDS.toMillis(5) = 5000 | 5000 | 如果小于250毫秒，则会被重置回5秒 |
| leakDetectionThreshold | 记录消息之前连接可能离开池的时间量，表示可能的连接泄漏 | 0 | 0 | 如果大于0且不是单元测试，则进一步判断：(leakDetectionThreshold < SECONDS.toMillis(2) or (leakDetectionThreshold > maxLifetime && maxLifetime > 0)，会被重置为0 . 即如果要生效则必须>0，而且不能小于2秒，而且当maxLifetime > 0时不能大于maxLifetime |
| dataSource | 这个属性允许你直接设置数据源的实例被池包装，而不是让HikariCP通过反射来构造它 | null | null | – |
| schema | 该属性为支持模式概念的数据库设置默认模式 driver | default | null | – |
| threadFactory | 此属性允许您设置将用于创建池使用的所有线程的java.util.concurrent.ThreadFactory的实例。 | null | null | – |
| scheduledExecutor | 此属性允许您设置将用于各种内部计划任务的java.util.concurrent.ScheduledExecutorService实例 | null | null | – |

### [#](#为什么hikaricp会成为默认连接池) 为什么HikariCP会成为默认连接池？

> 官网详细地说明了HikariCP所做的一些优化，总结如下：

* **字节码精简** ：优化代码，直到编译后的字节码最少，这样，CPU缓存可以加载更多的程序代码；
* **优化代理和拦截器**：减少代码，例如HikariCP的Statement proxy只有100行代码，只有BoneCP的十分之一；
* **自定义数组类型（FastStatementList）代替ArrayList**：避免每次get()调用都要进行range check，避免调用remove()时的从头到尾的扫描；
* **自定义集合类型（ConcurrentBag)**：提高并发读写的效率；
* **其它**：针对BoneCP缺陷的优化，比如对于耗时超过一个CPU时间片的方法调用的研究等。

更多可以参考：[Down the Rabbit Hole在新窗口打开](https://github.com/brettwooldridge/HikariCP/wiki/Down-the-Rabbit-Hole)

### [#](#更多常见的使用问题) 更多常见的使用问题

请参考 [官方WIKI - FAQ在新窗口打开](https://github.com/brettwooldridge/HikariCP/wiki/FAQ)

[#](#源码示例) 源码示例
---------------

https://github.com/realpdai/tech-pdai-spring-demos

参考文章

https://github.com/brettwooldridge/HikariCP

http://www.lanxinbase.com/?p=2482