[#](#工具详解-maven私有仓库nexus) 工具详解 - Maven私有仓库Nexus
===============================================

> Maven私有仓库Nexus介绍和使用, 工具的使用查查资料就可以，给几个链接减少下查找的时间。@pdai

* [工具详解 - Maven私有仓库Nexus](#%e5%b7%a5%e5%85%b7%e8%af%a6%e8%a7%a3---maven%e7%a7%81%e6%9c%89%e4%bb%93%e5%ba%93nexus)
  + [Nexus是什么](#nexus%e6%98%af%e4%bb%80%e4%b9%88)
  + [Nexus安装](#nexus%e5%ae%89%e8%a3%85)
  + [Nexus功能介绍](#nexus%e5%8a%9f%e8%83%bd%e4%bb%8b%e7%bb%8d)
  + [Nexus配置和使用](#nexus%e9%85%8d%e7%bd%ae%e5%92%8c%e4%bd%bf%e7%94%a8)
  + [Nexus上传第三方jar包](#nexus%e4%b8%8a%e4%bc%a0%e7%ac%ac%e4%b8%89%e6%96%b9jar%e5%8c%85)

[#](#nexus是什么) Nexus是什么
-----------------------

1、有些公司都不提供外网给项目组人员，因此就不能使用maven访问远程的仓库地址，所以很有必要在局域网里找一台有外网权限的机器，搭建nexus私服，然后开发人员连到这台私服上，这样的话就可以通过这台搭建了nexus私服的电脑访问maven的远程仓库。而且自己maven私服更容易维护，由于在内网，公司的开发人员从maven私服迁出jar到本地仓库更快。

2、当需要上传第三方或者自己的jar到maven仓库时，就需要私服了。

[#](#nexus安装) Nexus安装
---------------------

https://blog.csdn.net/yjclsx/article/details/83992321

[#](#nexus功能介绍) Nexus功能介绍
-------------------------

https://blog.csdn.net/yjclsx/article/details/83994535

[#](#nexus配置和使用) Nexus配置和使用
---------------------------

https://blog.csdn.net/yjclsx/article/details/83996224

[#](#nexus上传第三方jar包) Nexus上传第三方jar包
-----------------------------------

上传含Maven依赖的jar包和源码包到Nexus并下载引入到其他项目中

* https://www.jianshu.com/p/b8ec688c388e
* https://blog.csdn.net/yjclsx/article/details/84027055