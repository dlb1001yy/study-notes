[#](#springboot集成mysql-mybatis-pagehelper分页) SpringBoot集成MySQL - MyBatis PageHelper分页
=====================================================================================

> 前文中，我们展示了Spring Boot与MyBatis的集成，但是没有展示分页实现。本文专门介绍分页相关知识体系和基于MyBatis的物理分页PageHelper。@pdai

* [SpringBoot集成MySQL - MyBatis PageHelper分页](#springboot%E9%9B%86%E6%88%90mysql---mybatis-pagehelper%E5%88%86%E9%A1%B5)
  + [准备知识](#%E5%87%86%E5%A4%87%E7%9F%A5%E8%AF%86)
    - [MyBatis的相关知识体系](#mybatis%E7%9A%84%E7%9B%B8%E5%85%B3%E7%9F%A5%E8%AF%86%E4%BD%93%E7%B3%BB)
    - [逻辑分页和物理分页的区别？](#%E9%80%BB%E8%BE%91%E5%88%86%E9%A1%B5%E5%92%8C%E7%89%A9%E7%90%86%E5%88%86%E9%A1%B5%E7%9A%84%E5%8C%BA%E5%88%AB)
    - [不同数据库的物理分页是如何实现的？](#%E4%B8%8D%E5%90%8C%E6%95%B0%E6%8D%AE%E5%BA%93%E7%9A%84%E7%89%A9%E7%90%86%E5%88%86%E9%A1%B5%E6%98%AF%E5%A6%82%E4%BD%95%E5%AE%9E%E7%8E%B0%E7%9A%84)
    - [PageHelper是如何实现物理分页的前提:MyBatis的插件机制？](#pagehelper%E6%98%AF%E5%A6%82%E4%BD%95%E5%AE%9E%E7%8E%B0%E7%89%A9%E7%90%86%E5%88%86%E9%A1%B5%E7%9A%84%E5%89%8D%E6%8F%90mybatis%E7%9A%84%E6%8F%92%E4%BB%B6%E6%9C%BA%E5%88%B6)
  + [简单示例](#%E7%AE%80%E5%8D%95%E7%A4%BA%E4%BE%8B)
    - [第一种：RowBounds方式的调用](#%E7%AC%AC%E4%B8%80%E7%A7%8Drowbounds%E6%96%B9%E5%BC%8F%E7%9A%84%E8%B0%83%E7%94%A8)
    - [第二种：Mapper接口方式的调用startPage](#%E7%AC%AC%E4%BA%8C%E7%A7%8Dmapper%E6%8E%A5%E5%8F%A3%E6%96%B9%E5%BC%8F%E7%9A%84%E8%B0%83%E7%94%A8startpage)
    - [第三种：Mapper接口方式的调用offsetPage](#%E7%AC%AC%E4%B8%89%E7%A7%8Dmapper%E6%8E%A5%E5%8F%A3%E6%96%B9%E5%BC%8F%E7%9A%84%E8%B0%83%E7%94%A8offsetpage)
    - [第四种:参数方法调用](#%E7%AC%AC%E5%9B%9B%E7%A7%8D%E5%8F%82%E6%95%B0%E6%96%B9%E6%B3%95%E8%B0%83%E7%94%A8)
    - [第五种:参数对象](#%E7%AC%AC%E4%BA%94%E7%A7%8D%E5%8F%82%E6%95%B0%E5%AF%B9%E8%B1%A1)
    - [第六种：ISelect 接口方式](#%E7%AC%AC%E5%85%AD%E7%A7%8Diselect-%E6%8E%A5%E5%8F%A3%E6%96%B9%E5%BC%8F)
  + [进一步理解](#%E8%BF%9B%E4%B8%80%E6%AD%A5%E7%90%86%E8%A7%A3)
    - [PageHelper是如何实现分页的？](#pagehelper%E6%98%AF%E5%A6%82%E4%BD%95%E5%AE%9E%E7%8E%B0%E5%88%86%E9%A1%B5%E7%9A%84)
    - [使用PageHelper有何注意点](#%E4%BD%BF%E7%94%A8pagehelper%E6%9C%89%E4%BD%95%E6%B3%A8%E6%84%8F%E7%82%B9)
  + [示例源码](#%E7%A4%BA%E4%BE%8B%E6%BA%90%E7%A0%81)

[#](#准备知识) 准备知识
---------------

> MyBatis的相关知识体系以及常见的数据库分页方式，MySQL物理分页的方式等。

### [#](#mybatis的相关知识体系) MyBatis的相关知识体系

MyBatis技术栈演化 [SpringBoot集成MySQL - MyBatis XML方式](/md/spring/springboot/springboot-x-mysql-mybatis-xml.html)

MyBatis源码知识体系 [MyBatis详解 - 总体框架设计](/md/framework/orm-mybatis/mybatis-y-arch.html)

### [#](#逻辑分页和物理分页的区别) 逻辑分页和物理分页的区别？

> 为什么会出现PageHelper这类框架？

这便要从逻辑分页和物理分页开始说起：

* **逻辑分页**：从数据库将所有记录查询出来，存储到内存中，展示当前页，然后数据再直接从内存中获取（前台分页）
* **物理分页**：只从数据库中查询当前页的数据（后台分页）

由于MyBatis默认实现中采用的是逻辑分页，所以才诞生了PageHelper一类的物理分页框架。hibernate不要是因为hibernate采用的就是物理分页。

### [#](#不同数据库的物理分页是如何实现的) 不同数据库的物理分页是如何实现的？

> 那物理分页通常是如何实现的呢？

不同的数据库有不同的实现方式：（简单而言：mysql 使用limit ，SQLServer 使用top ，Oracle使用rowNum）

* **MySQL 使用LIMIT**

例如：

```
SELECT username, password 
FROM tb_user 
WHERE id = 1 
LIMIT 100,10

```

* **SQLServer 2012 使用top**

SQL SERVER 2012 支持了OFFSET + TOP方式提高了性能

```
SELECT top(50) LastName, FirstName, EmailAddress
FROM Employee
ORDER BY LastName, FirstName, EmailAddress
OFFSET 14000 ROWS
FETCH NEXT 50 ROWS ONLY;

```

* ORACLE

```
SELECT *  
  FROM (SELECT AA.*, ROWNUM RN  
          FROM (SELECT * FROM USERS ORDER BY ID DESC) AA  
         WHERE ROWNUM <= 10 )  
 WHERE RN > 0 

```

（这里只是给你简单介绍，感兴趣的可以去查找更多的资料）

### [#](#pagehelper是如何实现物理分页的前提-mybatis的插件机制) PageHelper是如何实现物理分页的前提:MyBatis的插件机制？

> 这就要谈到MyBatis的插件机制

具体请参考这两篇文章

* [MyBatis详解 - 插件机制](/md/framework/orm-mybatis/mybatis-y-plugin.html)
  + MyBatis提供了一种插件(plugin)的功能，虽然叫做插件，但其实这是拦截器功能。那么拦截器拦截MyBatis中的哪些内容呢？
* [MyBatis详解 - 插件之分页机制](/md/framework/orm-mybatis/mybatis-y-plugin-page.html)
  + Mybatis的分页功能很弱，它是基于内存的分页（查出所有记录再按偏移量和limit取结果），在大数据量的情况下这样的分页基本上是没有用的。本文基于插件，通过拦截StatementHandler重写sql语句，实现数据库的物理分页

[#](#简单示例) 简单示例
---------------

> PageHelper 有多种用法，这里主要介绍官网提供的几种常见用法。具体请参考[官网的介绍在新窗口打开](https://github.com/pagehelper/Mybatis-PageHelper/blob/master/wikis/zh/HowToUse.md)

### [#](#第一种-rowbounds方式的调用) 第一种：RowBounds方式的调用

第一种，RowBounds方式的调用

```

List<User> list = sqlSession.selectList("x.y.selectIf", null, new RowBounds(0, 10));

```

### [#](#第二种-mapper接口方式的调用startpage) 第二种：Mapper接口方式的调用startPage

第二种，Mapper接口方式的调用，推荐这种使用方式。

```
PageHelper.startPage(1, 10);
List<User> list = userMapper.selectIf(1);

```

### [#](#第三种-mapper接口方式的调用offsetpage) 第三种：Mapper接口方式的调用offsetPage

第三种，Mapper接口方式的调用，推荐这种使用方式。

```
PageHelper.offsetPage(1, 10);
List<User> list = userMapper.selectIf(1);

```

### [#](#第四种-参数方法调用) 第四种:参数方法调用

第四种:参数方法调用

```
//存在以下 Mapper 接口方法，你不需要在 xml 处理后两个参数
public interface CountryMapper {
    List<User> selectByPageNumSize(
            @Param("user") User user,
            @Param("pageNum") int pageNum, 
            @Param("pageSize") int pageSize);
}
//配置supportMethodsArguments=true
//在代码中直接调用：
List<User> list = userMapper.selectByPageNumSize(user, 1, 10);

```

### [#](#第五种-参数对象) 第五种:参数对象

```
//如果 pageNum 和 pageSize 存在于 User 对象中，只要参数有值，也会被分页
//有如下 User 对象
public class User {
    //其他fields
    //下面两个参数名和 params 配置的名字一致
    private Integer pageNum;
    private Integer pageSize;
}
//存在以下 Mapper 接口方法，你不需要在 xml 处理后两个参数
public interface CountryMapper {
    List<User> selectByPageNumSize(User user);
}
//当 user 中的 pageNum!= null && pageSize!= null 时，会自动分页
List<User> list = userMapper.selectByPageNumSize(user);

```

### [#](#第六种-iselect-接口方式) 第六种：ISelect 接口方式

jdk6,7用法，创建接口

```
Page<User> page = PageHelper.startPage(1, 10).doSelectPage(new ISelect() {
    @Override
    public void doSelect() {
        userMapper.selectGroupBy();
    }
});

```

jdk8 lambda用法

```
Page<User> page = PageHelper.startPage(1, 10).doSelectPage(()-> userMapper.selectGroupBy());

```

也可以直接返回PageInfo，注意doSelectPageInfo方法和doSelectPage

```
pageInfo = PageHelper.startPage(1, 10).doSelectPageInfo(new ISelect() {
    @Override
    public void doSelect() {
        userMapper.selectGroupBy();
    }
});

```

对应的lambda用法

```
pageInfo = PageHelper.startPage(1, 10).doSelectPageInfo(() -> userMapper.selectGroupBy());

```

count查询，返回一个查询语句的count数

```
long total = PageHelper.count(new ISelect() {
    @Override
    public void doSelect() {
        userMapper.selectLike(user);
    }
});

对应的lambda用法

```java
total = PageHelper.count(()->userMapper.selectLike(user));

```

[#](#进一步理解) 进一步理解
-----------------

> 我们通过如下问题进一步理解PageHelper分页。@pdai

### [#](#pagehelper是如何实现分页的) PageHelper是如何实现分页的？

> 我们知道如何使用PageHelper后，我们发现使用`PageHelper.startPage(pageNum, pageSize, orderBy)`方法后的第一个select是具备分页能力的，那它是如何做到的呢？

理解它的原理，有两个点：

1. 第一，相对对于JDBC这种嵌入式的分页而言，PageHelper分页是独立的，能做到独立分页查询，那它**必然是通过某个拦截点进行了拦截，这样它才能够进行解耦分离出分页**。
2. 第二，我们通过`PageHelper.startPage(pageNum, pageSize, orderBy)`方法后的第一个select是具备分页能力的，那它**必然缓存了分页信息，同时结合线程知识，这里必然使用的是本地栈ThreadLocal**，即每个线程有一个本地缓存。

所以结合这两点，聪明的你就会想到它大概是如何实现的，关键就是两点（拦截，ThreadLocal), 我们看下源码：

简单看下拦截

```
/**
 * Mybatis拦截器方法
 *
 * @param invocation 拦截器入参
 * @return 返回执行结果
 * @throws Throwable 抛出异常
 */
public Object intercept(Invocation invocation) throws Throwable {
    if (autoRuntimeDialect) {
        SqlUtil sqlUtil = getSqlUtil(invocation);
        return sqlUtil.processPage(invocation);
    } else {
        if (autoDialect) {
            initSqlUtil(invocation);
        }
        return sqlUtil.processPage(invocation);
    }
}

```

进而看下`sqlUtil.processPage(invocation);`方法

```
/**
 *
 * @param invocation 拦截器入参
 * @return 返回执行结果
 * @throws Throwable 抛出异常
 */
private Object _processPage(Invocation invocation) throws Throwable {
    final Object[] args = invocation.getArgs();
    Page page = null;
    //支持方法参数时，会先尝试获取Page
    if (supportMethodsArguments) {
        // 从线程本地变量中获取Page信息，就是我们刚刚设置的
        page = getPage(args);
    }
    //分页信息
    RowBounds rowBounds = (RowBounds) args[2];
    //支持方法参数时，如果page == null就说明没有分页条件，不需要分页查询
    if ((supportMethodsArguments && page == null)
            //当不支持分页参数时，判断LocalPage和RowBounds判断是否需要分页
            || (!supportMethodsArguments && SqlUtil.getLocalPage() == null && rowBounds == RowBounds.DEFAULT)) {
        return invocation.proceed();
    } else {
        //不支持分页参数时，page==null，这里需要获取
        if (!supportMethodsArguments && page == null) {
            page = getPage(args);
        }
        // 进入查看
        return doProcessPage(invocation, page, args);
    }
}

```

所以`startPage方法`和这里的`getPage(args);`这方法里应该包含了ThreadLocal中设置和获取分页参数的，让我们看下startPage方法即可：

```
public static <E> Page<E> startPage(int pageNum, int pageSize, boolean count, Boolean reasonable, Boolean pageSizeZero) {
    Page<E> page = new Page(pageNum, pageSize, count);
    page.setReasonable(reasonable);
    page.setPageSizeZero(pageSizeZero);
    Page<E> oldPage = getLocalPage();
    if (oldPage != null && oldPage.isOrderByOnly()) {
        page.setOrderBy(oldPage.getOrderBy());
    }

    setLocalPage(page);
    return page;
}
// ...
protected static final ThreadLocal<Page> LOCAL_PAGE = new ThreadLocal();

protected static void setLocalPage(Page page) {
    LOCAL_PAGE.set(page); // 看这里
}

// ...

```

> 所以这里提示下想进阶的开发者，源码的阅读是伴随着思路现行的（有了思路，简单看源码），而不是直接源码。

### [#](#使用pagehelper有何注意点) 使用PageHelper有何注意点

> [看官网的说明在新窗口打开](https://github.com/pagehelper/Mybatis-PageHelper/blob/master/wikis/zh/Important.md)

1. 只有紧跟在`PageHelper.startPage`方法后的**第一个**Mybatis的**查询（Select）**方法会被分页。
2. 请不要配置多个分页插件：请不要在系统中配置多个分页插件(使用Spring时,`mybatis-config.xml`和`Spring<bean>`配置方式，请选择其中一种，不要同时配置多个分页插件)！
3. 分页插件不支持带有`for update`语句的分页：对于带有`for update`的sql，会抛出运行时异常，对于这样的sql建议手动分页，毕竟这样的sql需要重视。
4. 分页插件不支持嵌套结果映射: 由于嵌套结果方式会导致结果集被折叠，因此分页查询的结果在折叠后总数会减少，所以无法保证分页结果数量正确。

[#](#示例源码) 示例源码
---------------

（上述代码中一些实体类和配置的完整代码，请参考如下代码仓库）

https://github.com/realpdai/tech-pdai-spring-demos