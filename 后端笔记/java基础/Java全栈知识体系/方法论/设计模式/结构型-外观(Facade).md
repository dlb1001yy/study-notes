[#](#结构型-外观-facade) 结构型 - 外观(Facade)
====================================

> 本文主要分析设计模式 - 结构型 - 外观(Facade)，它提供了一个统一的接口，用来访问子系统中的一群接口，从而让子系统更容易使用。@pdai

* [结构型 - 外观(Facade)](#%e7%bb%93%e6%9e%84%e5%9e%8b---%e5%a4%96%e8%a7%82facade)
  + [意图](#%e6%84%8f%e5%9b%be)
  + [类图](#%e7%b1%bb%e5%9b%be)
  + [实现](#%e5%ae%9e%e7%8e%b0)
  + [设计原则](#%e8%ae%be%e8%ae%a1%e5%8e%9f%e5%88%99)

[#](#意图) 意图
-----------

提供了一个统一的接口，用来访问子系统中的一群接口，从而让子系统更容易使用。

[#](#类图) 类图
-----------

![](/images/pics/f9978fa6-9f49-4a0f-8540-02d269ac448f.png)

[#](#实现) 实现
-----------

观看电影需要操作很多电器，使用外观模式实现一键看电影功能。

```
public class SubSystem {
    public void turnOnTV() {
        System.out.println("turnOnTV()");
    }

    public void setCD(String cd) {
        System.out.println("setCD( " + cd + " )");
    }

    public void starWatching(){
        System.out.println("starWatching()");
    }
}

```

```
public class Facade {
    private SubSystem subSystem = new SubSystem();

    public void watchMovie() {
        subSystem.turnOnTV();
        subSystem.setCD("a movie");
        subSystem.starWatching();
    }
}

```

```
public class Client {
    public static void main(String[] args) {
        Facade facade = new Facade();
        facade.watchMovie();
    }
}

```

[#](#设计原则) 设计原则
---------------

最少知识原则: 只和你的密友谈话。也就是说客户对象所需要交互的对象应当尽可能少。