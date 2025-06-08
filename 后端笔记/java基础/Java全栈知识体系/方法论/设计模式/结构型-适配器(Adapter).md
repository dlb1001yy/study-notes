[#](#结构型-适配器-adapter) 结构型 - 适配器(Adapter)
========================================

> 适配器模式(Adapter pattern): 将一个类的接口, 转换成客户期望的另一个接口。 适配器让原本接口不兼容的类可以合作无间。 对象适配器使用组合, 类适配器使用多重继承。 @pdai

* [结构型 - 适配器(Adapter)](#%e7%bb%93%e6%9e%84%e5%9e%8b---%e9%80%82%e9%85%8d%e5%99%a8adapter)
  + [意图](#%e6%84%8f%e5%9b%be)
  + [类图](#%e7%b1%bb%e5%9b%be)
  + [实现](#%e5%ae%9e%e7%8e%b0)
  + [JDK](#jdk)

[#](#意图) 意图
-----------

把一个类接口转换成另一个用户需要的接口。

![](/images/pics/3d5b828e-5c4d-48d8-a440-281e4a8e1c92.png)

[#](#类图) 类图
-----------

![](/images/pics/0f754c1d-b5cb-48cd-90e0-4a86034290a1.png)

[#](#实现) 实现
-----------

鸭子(Duck)和火鸡(Turkey)拥有不同的叫声，Duck 的叫声调用 quack() 方法，而 Turkey 调用 gobble() 方法。

要求将 Turkey 的 gobble() 方法适配成 Duck 的 quack() 方法，从而让火鸡冒充鸭子！

```
public interface Duck {
    void quack();
}

```

```
public interface Turkey {
    void gobble();
}

```

```
public class WildTurkey implements Turkey {
    @Override
    public void gobble() {
        System.out.println("gobble!");
    }
}

```

```
public class TurkeyAdapter implements Duck {
    Turkey turkey;

    public TurkeyAdapter(Turkey turkey) {
        this.turkey = turkey;
    }

    @Override
    public void quack() {
        turkey.gobble();
    }
}

```

```
public class Client {
    public static void main(String[] args) {
        Turkey turkey = new WildTurkey();
        Duck duck = new TurkeyAdapter(turkey);
        duck.quack();
    }
}

```

[#](#jdk) JDK
-------------

* [java.util.Arrays#asList()在新窗口打开](http://docs.oracle.com/javase/8/docs/api/java/util/Arrays.html#asList%28T...%29)
* [java.util.Collections#list()在新窗口打开](https://docs.oracle.com/javase/8/docs/api/java/util/Collections.html#list-java.util.Enumeration-)
* [java.util.Collections#enumeration()在新窗口打开](https://docs.oracle.com/javase/8/docs/api/java/util/Collections.html#enumeration-java.util.Collection-)
* [javax.xml.bind.annotation.adapters.XMLAdapter在新窗口打开](http://docs.oracle.com/javase/8/docs/api/javax/xml/bind/annotation/adapters/XmlAdapter.html#marshal-BoundType-)