[#](#创建型-抽象工厂-abstract-factory) 创建型 - 抽象工厂(Abstract Factory)
============================================================

> 本文主要分析设计模式 - 抽象工厂(Abstract Factory)，抽象工厂模式创建的是对象家族，也就是很多对象而不是一个对象，并且这些对象是相关的，也就是说必须一起创建出来。而工厂方法模式只是用于创建一个对象，这和抽象工厂模式有很大不同。 @pdai

* [创建型 - 抽象工厂(Abstract Factory)](#%e5%88%9b%e5%bb%ba%e5%9e%8b---%e6%8a%bd%e8%b1%a1%e5%b7%a5%e5%8e%82abstract-factory)
  + [意图](#%e6%84%8f%e5%9b%be)
  + [类图](#%e7%b1%bb%e5%9b%be)
  + [代码实现](#%e4%bb%a3%e7%a0%81%e5%ae%9e%e7%8e%b0)
  + [JDK](#jdk)
  + [参考](#%e5%8f%82%e8%80%83)
  + [总结](#%e6%80%bb%e7%bb%93)

[#](#意图) 意图
-----------

提供一个接口，用于创建 **相关的对象家族** 。

[#](#类图) 类图
-----------

抽象工厂模式创建的是对象家族，也就是很多对象而不是一个对象，并且这些对象是相关的，也就是说必须一起创建出来。而工厂方法模式只是用于创建一个对象，这和抽象工厂模式有很大不同。

抽象工厂模式用到了工厂方法模式来创建单一对象，AbstractFactory 中的 createProductA() 和 createProductB() 方法都是让子类来实现，这两个方法单独来看就是在创建一个对象，这符合工厂方法模式的定义。

至于创建对象的家族这一概念是在 Client 体现，Client 要通过 AbstractFactory 同时调用两个方法来创建出两个对象，在这里这两个对象就有很大的相关性，Client 需要同时创建出这两个对象。

从高层次来看，抽象工厂使用了组合，即 Cilent 组合了 AbstractFactory，而工厂方法模式使用了继承。

![](/images/pics/8668a3e1-c9c7-4fcb-98b2-a96a5d841579.png)

[#](#代码实现) 代码实现
---------------

```
public class AbstractProductA {
}

```

```
public class AbstractProductB {
}

```

```
public class ProductA1 extends AbstractProductA {
}

```

```
public class ProductA2 extends AbstractProductA {
}

```

```
public class ProductB1 extends AbstractProductB {
}

```

```
public class ProductB2 extends AbstractProductB {
}

```

```
public abstract class AbstractFactory {
    abstract AbstractProductA createProductA();
    abstract AbstractProductB createProductB();
}

```

```
public class ConcreteFactory1 extends AbstractFactory {
    AbstractProductA createProductA() {
        return new ProductA1();
    }

    AbstractProductB createProductB() {
        return new ProductB1();
    }
}

```

```
public class ConcreteFactory2 extends AbstractFactory {
    AbstractProductA createProductA() {
        return new ProductA2();
    }

    AbstractProductB createProductB() {
        return new ProductB2();
    }
}

```

```
public class Client {
    public static void main(String[] args) {
        AbstractFactory abstractFactory = new ConcreteFactory1();
        AbstractProductA productA = abstractFactory.createProductA();
        AbstractProductB productB = abstractFactory.createProductB();
        // do something with productA and productB
    }
}

```

[#](#jdk) JDK
-------------

* [javax.xml.parsers.DocumentBuilderFactory在新窗口打开](http://docs.oracle.com/javase/8/docs/api/javax/xml/parsers/DocumentBuilderFactory.html)
* [javax.xml.transform.TransformerFactory在新窗口打开](http://docs.oracle.com/javase/8/docs/api/javax/xml/transform/TransformerFactory.html#newInstance--)
* [javax.xml.xpath.XPathFactory在新窗口打开](http://docs.oracle.com/javase/8/docs/api/javax/xml/xpath/XPathFactory.html#newInstance--)

[#](#参考) 参考
-----------

* 抽象工厂(Abstract Factory) https://www.jianshu.com/p/e873855e88a0
* 抽象工厂(Abstract Factory)- 最易懂的设计模式解析 https://www.jianshu.com/p/7deb64f902db

[#](#总结) 总结
-----------

> 知识点的东西在上面参考文章中写的非常详细，读完之后问自己下面几个问题，直到可以流利的回答。

* 使用的场景?
* 本质是什么?
* 它解决了什么问题?
* 它体现了设计模式中什么原则?
* 存在的缺陷?
* 你认为与它相关的设计模式有哪些? 它们之间的区别有哪些?
* \*开源架构中哪些使用了这一模式?