[#](#springboot接口-如何访问外部接口) SpringBoot接口 - 如何访问外部接口
===================================================

> 在SpringBoot接口开发中，存在着本模块的代码需要访问外面模块接口或外部url链接的需求, 比如调用外部的地图API或者天气API。那么有哪些方式可以调用外部接口呢？@pdai

* [SpringBoot接口 - 如何访问外部接口](#springboot%E6%8E%A5%E5%8F%A3---%E5%A6%82%E4%BD%95%E8%AE%BF%E9%97%AE%E5%A4%96%E9%83%A8%E6%8E%A5%E5%8F%A3)
  + [什么样的场景需要访问外部接口](#%E4%BB%80%E4%B9%88%E6%A0%B7%E7%9A%84%E5%9C%BA%E6%99%AF%E9%9C%80%E8%A6%81%E8%AE%BF%E9%97%AE%E5%A4%96%E9%83%A8%E6%8E%A5%E5%8F%A3)
  + [访问外部接口的常见方案](#%E8%AE%BF%E9%97%AE%E5%A4%96%E9%83%A8%E6%8E%A5%E5%8F%A3%E7%9A%84%E5%B8%B8%E8%A7%81%E6%96%B9%E6%A1%88)
    - [方案一: 采用原生的Http请求](#%E6%96%B9%E6%A1%88%E4%B8%80-%E9%87%87%E7%94%A8%E5%8E%9F%E7%94%9F%E7%9A%84http%E8%AF%B7%E6%B1%82)
    - [方案二: 采用Feign进行消费](#%E6%96%B9%E6%A1%88%E4%BA%8C-%E9%87%87%E7%94%A8feign%E8%BF%9B%E8%A1%8C%E6%B6%88%E8%B4%B9)
    - [方案三: 采用RestTemplate方法](#%E6%96%B9%E6%A1%88%E4%B8%89-%E9%87%87%E7%94%A8resttemplate%E6%96%B9%E6%B3%95)
      * [Get请求之——getForEntity(Stringurl,Class responseType,Object…urlVariables)](#get%E8%AF%B7%E6%B1%82%E4%B9%8Bgetforentitystringurlclass-responsetypeobjecturlvariables)
    - [Get请求之——getForEntity(URI url,Class responseType)](#get%E8%AF%B7%E6%B1%82%E4%B9%8Bgetforentityuri-urlclass-responsetype)
      * [Get请求之——getForObject](#get%E8%AF%B7%E6%B1%82%E4%B9%8Bgetforobject)
      * [Post 请求](#post-%E8%AF%B7%E6%B1%82)
  + [进一步理解](#%E8%BF%9B%E4%B8%80%E6%AD%A5%E7%90%86%E8%A7%A3)
    - [在接口调用中需要注意什么?](#%E5%9C%A8%E6%8E%A5%E5%8F%A3%E8%B0%83%E7%94%A8%E4%B8%AD%E9%9C%80%E8%A6%81%E6%B3%A8%E6%84%8F%E4%BB%80%E4%B9%88)
  + [参考文章](#%E5%8F%82%E8%80%83%E6%96%87%E7%AB%A0)

[#](#什么样的场景需要访问外部接口) 什么样的场景需要访问外部接口
-----------------------------------

调用其它模块的API，或者其它三方服务，比如调用外部的地图API或者天气API等。

[#](#访问外部接口的常见方案) 访问外部接口的常见方案
-----------------------------

> 主要有如下几种方案，其中RestTemplate需要重点掌握。

### [#](#方案一-采用原生的http请求) 方案一: 采用原生的Http请求

在代码中采用原生的http请求，代码参考如下:

```
@RequestMapping("/doPostGetJson")
public String doPostGetJson() throws ParseException {
   //此处将要发送的数据转换为json格式字符串
   String jsonText = "{id: 1}";
   JSONObject json = (JSONObject) JSONObject.parse(jsonText);
   JSONObject sr = this.doPost(json);
   System.out.println("返回参数: " + sr);
   return sr.toString();
}

public static JSONObject doPost(JSONObject date) {
   HttpClient client = HttpClients.createDefault();
   // 要调用的接口方法
   String url = "http://192.168.1.101:8080/getJson";
   HttpPost post = new HttpPost(url);
   JSONObject jsonObject = null;
   try {
      StringEntity s = new StringEntity(date.toString());
      s.setContentEncoding("UTF-8");
      s.setContentType("application/json");
      post.setEntity(s);
      post.addHeader("content-type", "text/xml");
      HttpResponse res = client.execute(post);
      String response1 = EntityUtils.toString(res.getEntity());
      System.out.println(response1);
      if (res.getStatusLine().getStatusCode() == HttpStatus.SC_OK) {
         String result = EntityUtils.toString(res.getEntity());// 返回json格式: 
         jsonObject = JSONObject.parseObject(result);
      }
   } catch (Exception e) {
      throw new RuntimeException(e);
   }
   return jsonObject;
}

```

### [#](#方案二-采用feign进行消费) 方案二: 采用Feign进行消费

1、在maven项目中添加依赖

```
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-feign</artifactId>
    <version>1.2.2.RELEASE</version>
</dependency>

```

2、编写接口，放置在service层

这里的decisionEngine.url 是配置在properties中的 是ip地址和端口号 decisionEngine.url=http://10.2.1.148:3333/decision/person 是接口名字

```
@FeignClient(url = "${decisionEngine.url}",name="engine")
public interface DecisionEngineService {
　　@RequestMapping(value="/decision/person",method= RequestMethod.POST)
　　public JSONObject getEngineMesasge(@RequestParam("uid") String uid,@RequestParam("productCode") String productCode);

}

```

3、在Java的启动类上加上@EnableFeignClients

```
@EnableFeignClients //参见此处
@EnableDiscoveryClient
@SpringBootApplication
@EnableResourceServer
public class Application   implements CommandLineRunner {
    private static final Logger LOGGER = LoggerFactory.getLogger(Application.class);
    @Autowired
    private AppMetricsExporter appMetricsExporter;

    @Autowired
    private AddMonitorUnitService addMonitorUnitService;

    public static void main(String[] args) {
        new SpringApplicationBuilder(Application.class).web(true).run(args);
    }    
}

```

4、在代码中调用接口即可

```
@Autowired
private DecisionEngineService decisionEngineService ;
// ...
decisionEngineService.getEngineMesasge("uid" ,  "productCode");

```

### [#](#方案三-采用resttemplate方法) 方案三: 采用RestTemplate方法

> 在Spring-Boot开发中，RestTemplate同样提供了对外访问的接口API，这里主要介绍Get和Post方法的使用。Get请求提供了两种方式的接口getForObject 和 getForEntity，getForEntity提供如下三种方法的实现。

#### [#](#get请求之——getforentity-stringurl-class-responsetype-object-urlvariables) Get请求之——getForEntity(Stringurl,Class responseType,Object…urlVariables)

该方法提供了三个参数，其中url为请求的地址，responseType为请求响应body的包装类型，urlVariables为url中的参数绑定，该方法的参考调用如下:

```
// http://USER-SERVICE/user?name={name)
RestTemplate restTemplate=new RestTemplate();
Map<String,String> params=new HashMap<>();
params.put("name","dada");  //
ResponseEntity<String> responseEntity=restTemplate.getForEntity("http://USERSERVICE/user?name={name}",String.class,params);

```

### [#](#get请求之——getforentity-uri-url-class-responsetype) Get请求之——getForEntity(URI url,Class responseType)

该方法使用URI对象来替代之前的url和urlVariables参数来指定访问地址和参数绑定。URI是JDK java.net包下的一个类，表示一个统一资源标识符(Uniform Resource Identifier)引用。参考如下:

```
RestTemplate restTemplate=new RestTemplate();
UriComponents uriComponents=UriComponentsBuilder.fromUriString("http://USER-SERVICE/user?name={name}")
    .build()
    .expand("dodo")
    .encode();
URI uri=uriComponents.toUri();
ResponseEntity<String> responseEntity=restTemplate.getForEntity(uri,String.class).getBody();

```

#### [#](#get请求之——getforobject) Get请求之——getForObject

getForObject方法可以理解为对getForEntity的进一步封装，它通过HttpMessageConverterExtractor对HTTP的请求响应体body内容进行对象转换，实现请求直接返回包装好的对象内容。getForObject方法有如下:

```
getForObject(String url,Class responseType,Object...urlVariables)
getForObject(String url,Class responseType,Map urlVariables)
getForObject(URI url,Class responseType)

```

#### [#](#post-请求) Post 请求

Post请求提供有三种方法，postForEntity、postForObject和postForLocation。其中每种方法都存在三种方法，postForEntity方法使用如下:

```
RestTemplate restTemplate=new RestTemplate();
User user=newUser("didi",30);
ResponseEntity<String> responseEntity=restTemplate.postForEntity("http://USER-SERVICE/user",user,String.class); //提交的body内容为user对象，请求的返回的body类型为String
String body=responseEntity.getBody();

```

postForEntity存在如下三种方法的重载

```
postForEntity(String url,Object request,Class responseType,Object... uriVariables)
postForEntity(String url,Object request,Class responseType,Map uriVariables)
postForEntity(URI url,Object request，Class responseType)

```

postForEntity中的其它参数和getForEntity的参数大体相同在此不做介绍。

[#](#进一步理解) 进一步理解
-----------------

> 通过如下问题帮助你更深入理解接口调用的注意点。

### [#](#在接口调用中需要注意什么) 在接口调用中需要注意什么?

需要注意两点：

1. 需要设置超时时间
2. 需要自行处理异常

具体原因可以参考[使用Spring Schedule要注意什么](/md/spring/springboot/springboot-x-task-spring-task-timer.html#%E4%BD%BF%E7%94%A8spring-schedule%E8%A6%81%E6%B3%A8%E6%84%8F%E4%BB%80%E4%B9%88)

[#](#参考文章) 参考文章
---------------

* 参考 https://blog.csdn.net/polo2044/article/details/85002282