# springboot启动时是如何加载配置文件application.yml文件

今天启动springboot时，明明在resources目录下面配置了application.yml的文件，但是却读不出来，无奈看了下源码，总结一下springboot查找配置文件路径的过程，能力有限，欢迎各位大牛指导！！！

spring加载配置文件是通过listener监视器实现的，在springboot启动时：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/84c02f933f24851cdafe04895f5bcd02.png)



在容器启动完成后会广播一个SpringApplicationEvent事件，而SpringApplicationEvent事件是继承自ApplicationEvent时间的，代码如下：

![img](https://i-blog.csdnimg.cn/blog_migrate/f4740d5725f3782728bbca175ba0dc88.png)



![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/12d595ef77249408d6bed75e935e7dd6.png)






由于ConfigFileApplicationListener监听器实现了SmartApplicationListener接口，而SmartApplicationListener接口继承了ApplicationListener<ApplicationEvent>接口，所以能监听到上面广播出来的SpringApplicationEvent事件，类的继承图如下：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/f4b2acbbcb21d32c171e3d7a49a39456.png)

SmartApplicationListener是继承自ApplicationListener：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/07a8c00fd555f9730d74a5292ddeb38f.png)

在ConfigFileApplicationListener中监听事件的方法：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/3b58d351b1a5a097d784a3d878d4696b.png)

postProcessEnvironment方法是查找application.yml配置文件的入口方法：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/63b0443c0df2186b5fd3bcb1805528e7.png)



在load方法里面才是真正查找配置文件的过程：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/68327a9082448cd847c8c4eecc90ac87.png)

默认先读取的是location，然后是配置文件的名字“application”，最后才是文件类型“properties”或者“yml”；

localtion有多种，可以自行debug：有file:./和file:./config和classpath等目录；

文件类型默认的有四种：properties、xml、yml、yaml


最后查找的具体路径：location + name + "-" + profile + "." + ext

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/7ed5b250baae5ede8390abab42deeb9e.png)



根据拼出来的路径去查找配置文件，一般配置文件都放在classpath目录下面，当读取到classpath目录下的配置文件的时候，程序去加载配置文件：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/c3ce9e2f598a98a8e6edcfc7a8ba224c.png)

![img](https://i-blog.csdnimg.cn/blog_migrate/4b27f414a2ef31280b85b205480353e0.png)

当加载配置文件时，程序先会读取配置文件的spring.profiles.active属性，确定加载什么环境的配置文件（我是加载dev的）：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/bdef816aa4781a12c8928731d31f470b.png)

然后在读取到的配置文件的属性加载到profiles队列中重新加载配置文件，代码如下，所以任何项目都必须现有一个基础的配置文件，如application.yml,然后在这个配置文件里面有一个active属性；

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/62cd2c3bfa36f9b1ab29296d5bbf7224.png)

程序会先拿到这个属性，放到profiles属性中，重新去加载配置文件如application-dev.yml，程序如下：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/595ee7b77d161cf75e692627e6017c35.png)

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/58898eeb6c27eb9ea2afe17ab035496c.png)



注：这篇文章是为了解决配置文件找不到而写的，是为了解决问题而写的，主要是解析查找配置文件路径的过程，具体的解析配置文件的过程，读者可以细看源码，最后我也找到了配置文件为什么找不到的原因，主要是因为idea编译时，classpath路径下面没有application.yml文件，复制配置文件到classpath目录下，问题就解决了！
