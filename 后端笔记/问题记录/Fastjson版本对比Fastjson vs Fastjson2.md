# Fastjson 之版本对比：Fastjson vs Fastjson2

# 1 Fastjson2

## 1.1 简述

- FASTJSON相对其他JSON库的特点是**快**，从2011年fastjson发布1.1.x版本之后，其**性能**从未被其他Java实现的JSON库超越。

![img](https://img2023.cnblogs.com/blog/1173617/202311/1173617-20231107143128768-2102080890.png)

- Fastjson2相对Fastjson1版本可以说是一次**完全重构**。
  - 这里从代码的角度，分析两者的一些区别；
  - 并总结一些新的，让小伙伴们使用Fastjson2或者进行功能扩展的时候，能更加顺畅。
  - 除了在性能方面的提升之外，Fastjson 2还解决了一系列**安全方面**的问题和**兼容性**的问题，这很大的提高了使用的**便捷性**。
- FASTJSON v2是FASTJSON项目的重要升级，目标是为**下一个十年**提供一个**高性能的JSON库**。
- 通过同一套API：
  - 更安全: AutoType 必须显式打开才能使用，没有任何白名单，也不包括任何 Exception 类的白名单。这可以保证缺省配置下是安全的。
  - 支持**JSON/JSONB**两种协议；
  - **JSONPath** 是一等公民；
  - 支持**全量解析**和**部分解析(基于`JSONPath`)**；
  - 支持**Java服务端**、**客户端Android**、大数据场景；支持**Kotlin**；
  - 支持**JSON Schema** ；
  - 支持**Graal Native-Image**。

## 1.2 安全漏洞问题

### 1.2.1 罪魁祸首 AutoType

fastjson、jackson 都支持 **AutoType** 功能，这个功能在**序列化**的 JSON 字符串中带上类型信息，在**反序列化**时，不需要传入类型，实现**自动类型识别**。

### 1.2.2 Fastjson V1

fastjson 1.x 内部维护了一个`AutoType`的**白名单**，java 发展近 30 年难免有些漏网之鱼，这也造成近几年 fastjson 安全漏洞频发。

### 1.2.3 Fastjson V2

- fastjson2 AutoType 必须**显式打开**才能使用，没有任何**白名单**，也不包括任何 **Exception** 类的白名单。这可以保证**缺省配置下是安全的**。

- 序列化时带上类型信息，需要使用 `JSONWriter.Feature.WriteClassName`。比如：

```java
Bean bean = ...;
String jsonString = JSON.toJSONString(bean, JSONWriter.Feature.WriteClassName);
```

- 很多时候，root对象是可以知道类型的，里面的对象字段是基类或者不确定类型，这个时候不输出root对象的类型信息，可以减少序列化结果的大小，也能提升反序列化的性能。

```java
Bean bean = ...;
String jsonString = JSON.toJSONString(bean, JSONWriter.Feature.WriteClassName, JSONWriter.Feature.NotWriteRootClassName);
```

- 反序列化打开AutoType功能支持自动类型

```java
Bean bean = (Bean) JSON.parseObject(jsonString, Object.class, JSONReader.Feature.SupportAutoType);
```

- fastjson2 AutoType 支持配置 **safeMode**，在 safeMode 打开后，显式传入 AutoType 参数也不起作用，具体配置如下：

```shell
-Dfastjson2.parser.safeMode=true
```

- fastjson2 AutoType 会经过

  内置黑名单

  过滤。

  - 虽然该黑名单能拦截大部分常见风险，但是这个机制**不能保证绝对安全**。
  - 故：**打开 AutoType** 【不应该】在**暴露在公网的场景**下使用

# 2 版本对比

## 2.1 引入依赖

- V1

> https://github.com/alibaba/fastjson/releases
> https://repo1.maven.org/maven2/com/alibaba/fastjson/

```xml
<dependency>
     <groupId>com.alibaba</groupId>
     <artifactId>fastjson</artifactId>
     <version>1.2.83</version>
</dependency>
```

> 截止 2023-11-07 的最新版本为 1.2.83

- V2

> https://github.com/alibaba/fastjson2/releases
> https://repo1.maven.org/maven2/com/alibaba/fastjson2/fastjson2/

```xml
<dependency>
	<groupId>com.alibaba.fastjson2</groupId>
	<artifactId>fastjson2</artifactId>
	<version>2.0.42</version>
</dependency>
```

> 截止 2023-11-07 的最新版本为 2.0.42
> 截止 2024-08-09 的最新版本为 2.0.52

注意：groupId 和v1版本的相比，有所改变。

> 官方说明：如果原来使用fastjson 1.2.x版本，可以使用**兼容包**，兼容包不能保证100%兼容，请仔细测试验证，发现问题请及时反馈。兼容包坐标如下：

- 兼容包

```xml
<dependency>
  <groupId>com.alibaba</groupId>
  <artifactId>fastjson</artifactId>
  <version>2.0.1</version>
</dependency>
```

## 2.2 源码对比

### 2.2.1 整体继承类的修改

在fastjson 2.0中，package和1.x不一样，是com.alibaba.fastjson2。如果你之前用的是fastjson1，**大多数情况**直接**更换包名**就即可。

#### V1

```java
//1.Fastjson 1 JSONObject类定义
public class JSONObject extends JSON implements Map<String,Object> ... {

}

//2.Fastjson 1 JSONArray类定义
public class JSONArray extends JSON implements List<Object> ... {

}
```

#### V2

```java
//1.Fastjson2 JSONObject类定义
public class JSONObject extends LinkedHashMap<String, Object> implements InvocationHandler {

}

//2.Fastjson2 JSONArray类定义
public class JSONArray extends ArrayList<Object> {

}
```

`Fastjson2` 的`JSONObject` 实现了`链结构的Map`，是`有序的Map容器`。
无论是`JSONObject`或者`JSONArray`都摆脱了`JSON`的类，使`JSON`由抽象类变成了接口。

```java
package com.alibaba.fastjson2;

class JSON {
    // 将字符串解析成JSONObject
    static JSONObject parseObject(String str);
    
    // 将字符串解析成JSONArray
    static JSONArray parseArray(String str);
    
    // 将字符串解析成Java对象
    static T parseObject(byte[] utf8Bytes, Class<T> objectClass);

    // 将Java对象输出成字符串
    static String toJSONString(Object object);
    
    // 将Java对象输出成UT8编码的byte[]
    static byte[] toJSONBytes(Object object);
}

class JSONB {
    // 将jsonb格式的byte[]解析成Java对象
    static T parseObject(byte[] jsonbBytes, Class<T> objectClass);
    
    // 将Java对象输出成jsonb格式的byte[]
    static byte[] toBytes(Object object);
}

class JSONObject {
    Object get(String key);
    int getIntValue(String key);
    Integer getInteger(String key);
    long getLongValue(String key);
    Long getLong(String key);
    T getObject(String key, Class<T> objectClass);
    
    // 将JSONObject对象转换为Java对象
    T toJavaObject(Class<T> objectClass);
}

class JSONArray {
    Object get(int index);
    int getIntValue(int index);
    Integer getInteger(int index);
    long getLongValue(int index);
    Long getLong(int index);
    T getObject(int index, Class<T> objectClass);
}

class JSONPath {
    // 构造JSONPath
    static JSONPath of(String path);

    // 根据path直接解析输入，会部分解析优化，不会全部解析
    Object extract(JSONReader jsonReader);
    
    // 根据path对对象求值
    Object eval(Object rootObject);
}

class JSONReader {
    // 构造基于String输入的JSONReader
    static JSONReader of(String str);
    
    // 构造基于ut8编码byte数组输入的JSONReader
    static JSONReader of(byte[] utf8Bytes);
    
    // 构造基于char[]输入的JSONReader
    static JSONReader of(char[] chars);
    
    // 构造基于json格式byte数组输入的JSONReader
    static JSONReader ofJSONB(byte[] jsonbBytes)
}
```

## 2.2.2 常见类型的优化

- 时间转化类由原来使用SimpleDateFormat转化为 JDK8 提供的`java.time API`，吸收了 joda-time的部分精华，功能更强大，性能也更好。
- 同时，`DateTimeFormatter` 是**线程安全**的。
- 测试类

```java
@Builder
@Data
@ToString
public class Entity {
    private String field1;
    private Integer field2;
}

@Builder
@Data
@ToString
public class BasePage {
    private Integer currentPage;
    private Integer pageSize; 
}
```

# 3 常见使用

## 3.1 案例：将JSON字符串解析为JSONObject | JSON协议

```java
String text = "...";
JSONObject data = JSON.parseObject(text);

byte[] bytes = ...;
JSONObject data = JSON.parseObject(bytes);
```

## 3.2 案例：将JSON字符串解析为JSONArray | JSON协议

```java
String text = "...";
JSONArray data = JSON.parseArray(text);
```

## 3.3 案例：将JSON字符串解析为Java对象 | JSON协议

```java
String text = "...";
User data = JSON.parseObject(text, User.class);
```

## 3.4 案例：将Java对象序列化为JSON字符串 | JSON协议

```java
Object data = "...";
String text = JSON.toJSONString(data);
byte[] text = JSON.toJSONBytes(data);
```

## 3.5 案例：使用JSONObject、JSONArray | JSON协议

```java
String jsonText = "{\"id\": 2,\"name\": \"fastjson2\"}";
JSONObject obj = JSON.parseObject(jsonText);

int id = obj.getIntValue("id");
String name = obj.getString("name");
String text = "[2, \"fastjson2\"]";

JSONArray array = JSON.parseArray(text);
int id = array.getIntValue(0);
String name = array.getString(1);
```

## 3.6 案例：将Java对象序列化为JSONB字节数组 | JSONB协议

```java
byte [] jsonBytes = JSONB.toBytes(new BasePage(1,10) ) 
//[-90, 84, 99, 117, 114, 114, 101, 110, 116, 80, 97, 103, 101, 1, 81, 112, 97, 103, 101, 83, 105, 122, 101, 10, -91]
```

## 3.7 案例：将JSONB字节数组序列化为JSON字符串 | JSONB协议

```java
byte [] jsonBytes = JSONB.toBytes(new BasePage(1,10) ) 
//[-90, 84, 99, 117, 114, 114, 101, 110, 116, 80, 97, 103, 101, 1, 81, 112, 97, 103, 101, 83, 105, 122, 101, 10, -91]

String jsonString = JSONB.toJSONString( jsonBytes );
/**
{
	"currentPage":1,
	"pageSize":10
}
**/
```

## 3.8 案例：将JSONB字节数组反序列化为JSONObject/JSONArray、Java对象 | JSONB协议

```java
byte [] jsonBytes = JSONB.toBytes(new BasePage(1,10) ); 
//[-90, 84, 99, 117, 114, 114, 101, 110, 116, 80, 97, 103, 101, 1, 81, 112, 97, 103, 101, 83, 105, 122, 101, 10, -91]

BasePage [] pages = new BasePage [] { new BasePage(1,10) };
byte [] jsonArrayBytes = JSONB.toBytes(pages );
//[-107, -90, 84, 99, 117, 114, 114, 101, 110, 116, 80, 97, 103, 101, 1, 81, 112, 97, 103, 101, 83, 105, 122, 101, 10, -91]

JSONObject jsonObject = JSONB.parseObject( jsonBytes ); //反序列化为 JSONObject
JSONObject jsonObject = JSONB.parse( jsonArrayBytes ); //反序列化为 JSONObject (方式2)

JSONArray jsonArray = JSONB.parseArray( jsonArrayBytes ); //反序列化为 JSONArray

BasePage page = JSONB.parseObject( jsonBytes , BasePage.class );//反序列化为 Java对象
```

## 3.9 案例：JSON Schema

- `JSON Schema`可用于**反序列化**时对`JSON`字段进行**验证使用**，配置`Schema`可以通过`@JSONField`/`@JSONType`，这里以`@JSONField`为例

```java
public class Entity {
    private String field1;
    @JSONField(schema = "{'minimum':0,'maximum':100}")
    private Integer field2;
}
```

- Test Code

```java
Entity entity1 = Entity.builder().field2(-1).build();
Entity entity2 = Entity.builder().field2(50).build();
Entity entity3 = Entity.builder().field2(101).build();

String str1 = JSON.toJSONString(entity1);
String str2 = JSON.toJSONString(entity2);
String str3 = JSON.toJSONString(entity3);

try {
    JSON.parseObject(str1, Entity.class);
} catch (Exception e) {
    e.printStackTrace();
}

JSON.parseObject(str2, Entity.class);

try {
    JSON.parseObject(str3, Entity.class);
} catch (Exception e) {
    e.printStackTrace();
}
```

![img](https://img2024.cnblogs.com/blog/1173617/202408/1173617-20240809163442593-494031697.png)

# Y FAQ

## Q1: Fastjson2 序列化原理

序列化的实现可以参考[官方](https://github.com/alibaba/fastjson2/wiki/design_doc_cn#3-解析关键算法)的一张类图：

![img](https://img2024.cnblogs.com/blog/1173617/202408/1173617-20240809163159242-2133233566.png)

大致流程：

- 获取`ObjectWriter`
- 如果从`ObjectWriterProvider`缓存有`ObjectWriter`，直接提取
- 如果`ObjectWriterProvider`缓存没有`ObjectWriter`，构造对应的`ObjectWriter`，并缓存
- 获取到`ObjectWriter`后，将`JavaBean`对象写入`JSONWriter`
- `JSONWriter`对基础类型进行写入
- 返回结果

## Q2: `com.alibaba.fastjson2.writer.ObjectWriterImplEnum#write`

- https://github.com/alibaba/fastjson2/blob/3e0bc5500c56791ea61e8239b0bf029eb2bfd340/core/src/main/java/com/alibaba/fastjson2/writer/ObjectWriterImplEnum.java#L11

> com.alibaba.fastjson2.writer.ObjectWriterImplEnum#write | version=2.0.3
> 当待JSON序列化的类对象的枚举类属性字段的值为null时：
>
> 1. 当用户没有自定义 `NameFilter`时，序列化结果中枚举属性字段将被序列化为:`"null":`。
> 2. 当用户序列化时在`com.alibaba.fastjson2.JSON.toJSONString(executeOperationResult, new MyFilter())`调用重新自定义的`NameFilter`时，`com.alibaba.fastjson2.writer.ObjectWriterImplEnum#write`方法将因值为null而在`com.alibaba.fastjson2.writer.ObjectWriterAdapter#writeWithFilter`将报空指针异常。

> 注：官方`2.0.52`版中已修复此问题
>
> - https://github.com/alibaba/fastjson2/commit/9ec75783de7320797dc961f6a194eb44c5f45f04
> - https://github.com/alibaba/fastjson2/blob/3e0bc5500c56791ea61e8239b0bf029eb2bfd340/core/src/main/java/com/alibaba/fastjson2/writer/ObjectWriterImplEnum.java#L11

```log
Exception in thread "main" java.lang.NullPointerException
	at com.alibaba.fastjson2.writer.ObjectWriterImplEnum.write(ObjectWriterImplEnum.java:100)
	at com.alibaba.fastjson2.writer.ObjectWriterAdapter.writeWithFilter(ObjectWriterAdapter.java:399)
	at com.alibaba.fastjson2.writer.ObjectWriter_2.write(Unknown Source)
	at com.alibaba.fastjson2.JSON.toJSONString(JSON.java:802)
	at com.xxxx.datasource.datasourcex.connector.XX.main(XX.java:19)
```

## Q3 : JSONB 协议与 JSON 协议的区别？

- json是保存为文本格式的
- jsonb是保存为二进制格式的
- 这主要有三方面的影响：

> - jsonb通常比json占用更多的磁盘空间（有些情况不是）
> - jsonb比json的写入更耗时间
> - json的操作比jsonb的操作明显更耗时间（在操作一个json类型值时需要每次都去解析）

> 详情参见:
>
> - [JSON和JSONB两者有什么区别 - 亿速云](https://www.yisu.com/jc/527685.html)

# X 参考文献

- [阿里Fastjson2强势发布，快看看它有什么改变 - 百度](https://baijiahao.baidu.com/s?id=1763023253997214493&wfr=spider)
- [Fastjon2他来了，性能显著提升，还能再战十年 - CSDN](https://blog.csdn.net/qq_35427589/article/details/124361290)
- [安全问题我们需要重视，立刻升级fastjson2 - 百度](https://baijiahao.baidu.com/s?id=1768556398988780894&wfr=spider)
- [Fastjson2基础使用以及底层序列化/反序列化实现探究 - 博客园](https://www.cnblogs.com/6b7b5fc3/p/17134421.html) 【推荐】

> Fastjson 的原理 / JSONPath的使用 等

- maven
  - https://github.com/alibaba/fastjson/releases
  - https://github.com/alibaba/fastjson2/releases
  - https://repo1.maven.org/maven2/com/alibaba/fastjson/
  - https://repo1.maven.org/maven2/com/alibaba/fastjson2/fastjson2/
- github
  - https://github.com/alibaba/fastjson
    - https://github.com/alibaba/fastjson2/wiki/fastjson_1_upgrade_cn
  - https://github.com/alibaba/fastjson2
  - https://alibaba.github.io/fastjson2/ 【推荐】