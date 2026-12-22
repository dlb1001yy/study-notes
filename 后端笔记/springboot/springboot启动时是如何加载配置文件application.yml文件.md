# springboot启动时是如何加载配置文件application.yml文件

今天启动springboot时，明明在resources目录下面配置了application.yml的文件，但是却读不出来，无奈看了下源码，总结一下springboot查找配置文件路径的过程，能力有限，欢迎各位大牛指导！！！

spring加载配置文件是通过listener监视器实现的，在springboot启动时：

![img](../../Typora-Images/external/b882290223905823.png)



在容器启动完成后会广播一个SpringApplicationEvent事件，而SpringApplicationEvent事件是继承自ApplicationEvent时间的，代码如下：

![img](../../Typora-Images/external/d45922cb7228dc27.png)



![img](../../Typora-Images/external/4bb5e91575aace61.png)






由于ConfigFileApplicationListener监听器实现了SmartApplicationListener接口，而SmartApplicationListener接口继承了ApplicationListener<ApplicationEvent>接口，所以能监听到上面广播出来的SpringApplicationEvent事件，类的继承图如下：

![img](../../Typora-Images/external/aff05570c09599e7.png)

SmartApplicationListener是继承自ApplicationListener：

![img](../../Typora-Images/external/2bd14f753113f9b3.png)

在ConfigFileApplicationListener中监听事件的方法：

![img](../../Typora-Images/external/8227d4eb314a8ce8.png)

postProcessEnvironment方法是查找application.yml配置文件的入口方法：

![img](../../Typora-Images/external/ea3d289031c2edc2.png)



在load方法里面才是真正查找配置文件的过程：

![img](../../Typora-Images/external/5c23f97d142f5ead.png)

默认先读取的是location，然后是配置文件的名字“application”，最后才是文件类型“properties”或者“yml”；

localtion有多种，可以自行debug：有file:./和file:./config和classpath等目录；

文件类型默认的有四种：properties、xml、yml、yaml


最后查找的具体路径：location + name + "-" + profile + "." + ext

![img](../../Typora-Images/external/2ff94367fc2100ee.png)



根据拼出来的路径去查找配置文件，一般配置文件都放在classpath目录下面，当读取到classpath目录下的配置文件的时候，程序去加载配置文件：

![img](../../Typora-Images/external/df4e072745996eb4.png)

![img](../../Typora-Images/external/e050832424d1db50.png)

当加载配置文件时，程序先会读取配置文件的spring.profiles.active属性，确定加载什么环境的配置文件（我是加载dev的）：

![img](../../Typora-Images/external/0cd1e74a64673367.png)

然后在读取到的配置文件的属性加载到profiles队列中重新加载配置文件，代码如下，所以任何项目都必须现有一个基础的配置文件，如application.yml,然后在这个配置文件里面有一个active属性；

![img](../../Typora-Images/external/bead7c4b32bb16b3.png)

程序会先拿到这个属性，放到profiles属性中，重新去加载配置文件如application-dev.yml，程序如下：

![img](../../Typora-Images/external/471f99c7fe658e65.png)

![img](../../Typora-Images/external/de50984def642e22.png)



注：这篇文章是为了解决配置文件找不到而写的，是为了解决问题而写的，主要是解析查找配置文件路径的过程，具体的解析配置文件的过程，读者可以细看源码，最后我也找到了配置文件为什么找不到的原因，主要是因为idea编译时，classpath路径下面没有application.yml文件，复制配置文件到classpath目录下，问题就解决了！
