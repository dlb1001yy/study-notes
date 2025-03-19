# Java问题记录

## Illegal key size or default parameters

java.security.InvalidKeyException: Illegal key size or default parameters

使用AES加密时，当密钥大于128时，代码会抛出java.security.InvalidKeyException: Illegal key size or default parameters

Illegal key size or default parameters是指密钥长度是受限制的，java运行时环境读到的是受限的policy文件。文件位于${java_home}/jre/lib/security

这种限制是因为美国对软件出口的控制。

解决办法：

去掉这种限制需要下载Java Cryptography Extension (JCE) Unlimited Strength Jurisdiction Policy Files.

下载包的readme.txt 有安装说明。就是替换${java_home}/jre/lib/security/ 下面的local_policy.jar和US_export_policy.jar

https://www.oracle.com/technetwork/java/javase/downloads/jce-all-download-5170447.html

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2041294-20221118154954618-742396840.png)

