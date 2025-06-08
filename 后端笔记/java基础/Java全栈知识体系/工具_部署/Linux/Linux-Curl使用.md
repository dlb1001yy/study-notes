[#](#linux-curl使用) Linux - Curl使用
=================================

> 主要总结Linux Curl的一些常见用法。@pdai

* [Linux - Curl使用](#linux---curl%e4%bd%bf%e7%94%a8)
  + [Linux Curl使用](#linux-curl%e4%bd%bf%e7%94%a8)
    - [下载单个文件](#%e4%b8%8b%e8%bd%bd%e5%8d%95%e4%b8%aa%e6%96%87%e4%bb%b6)
    - [同时获取多个文件](#%e5%90%8c%e6%97%b6%e8%8e%b7%e5%8f%96%e5%a4%9a%e4%b8%aa%e6%96%87%e4%bb%b6)
    - [通过-L选项进行重定向](#%e9%80%9a%e8%bf%87-l%e9%80%89%e9%a1%b9%e8%bf%9b%e8%a1%8c%e9%87%8d%e5%ae%9a%e5%90%91)
    - [断点续传](#%e6%96%ad%e7%82%b9%e7%bb%ad%e4%bc%a0)
    - [对CURL使用网络限速](#%e5%af%b9curl%e4%bd%bf%e7%94%a8%e7%bd%91%e7%bb%9c%e9%99%90%e9%80%9f)
    - [下载指定时间内修改过的文件](#%e4%b8%8b%e8%bd%bd%e6%8c%87%e5%ae%9a%e6%97%b6%e9%97%b4%e5%86%85%e4%bf%ae%e6%94%b9%e8%bf%87%e7%9a%84%e6%96%87%e4%bb%b6)
    - [CURL授权](#curl%e6%8e%88%e6%9d%83)
    - [从FTP服务器下载文件](#%e4%bb%8eftp%e6%9c%8d%e5%8a%a1%e5%99%a8%e4%b8%8b%e8%bd%bd%e6%96%87%e4%bb%b6)
    - [上传文件到FTP服务器](#%e4%b8%8a%e4%bc%a0%e6%96%87%e4%bb%b6%e5%88%b0ftp%e6%9c%8d%e5%8a%a1%e5%99%a8)
    - [获取更多信息](#%e8%8e%b7%e5%8f%96%e6%9b%b4%e5%a4%9a%e4%bf%a1%e6%81%af)
    - [为CURL设置代理](#%e4%b8%bacurl%e8%ae%be%e7%bd%ae%e4%bb%a3%e7%90%86)
    - [保存与使用网站cookie信息](#%e4%bf%9d%e5%ad%98%e4%b8%8e%e4%bd%bf%e7%94%a8%e7%bd%91%e7%ab%99cookie%e4%bf%a1%e6%81%af)
    - [传递请求数据](#%e4%bc%a0%e9%80%92%e8%af%b7%e6%b1%82%e6%95%b0%e6%8d%ae)
    - [上传文件](#%e4%b8%8a%e4%bc%a0%e6%96%87%e4%bb%b6)
  + [参考](#%e5%8f%82%e8%80%83)

[#](#linux-curl使用-1) Linux Curl使用
---------------------------------

### [#](#下载单个文件) 下载单个文件

默认将输出打印到标准输出中(STDOUT)中

```
curl http://www.centos.org

```

通过-o/-O选项保存下载的文件到指定的文件中: -o: 将文件保存为命令行中指定的文件名的文件中 -O: 使用URL中默认的文件名保存文件到本地

```
# 将文件下载到本地并命名为mygettext.html
curl -o mygettext.html http://www.gnu.org/software/gettext/manual/gettext.html
 
# 将文件保存到本地并命名为gettext.html
curl -O http://www.gnu.org/software/gettext/manual/gettext.html

```

同样可以使用转向字符">"对输出进行转向输出

### [#](#同时获取多个文件) 同时获取多个文件

```
curl -O URL1 -O URL2

```

若同时从同一站点下载多个文件时，curl会尝试重用链接(connection)。

### [#](#通过-l选项进行重定向) 通过-L选项进行重定向

默认情况下CURL不会发送HTTP Location headers(重定向).当一个被请求页面移动到另一个站点时，会发送一个HTTP Loaction header作为请求，然后将请求重定向到新的地址上。 例如: 访问google.com时，会自动将地址重定向到google.com.hk上。

```
curl http://www.google.com
 <HTML>
 <HEAD>
     <meta http-equiv="content-type" content="text/html;charset=utf-8">
     <TITLE>302 Moved</TITLE>
 </HEAD>
 <BODY>
     <H1>302 Moved</H1>
     The document has moved
     <A HREF="http://www.google.com.hk/url?sa=p&amp;hl=zh-CN&amp;pref=hkredirect&amp;pval=yes&amp;q=http://www.google.com.hk/&amp;ust=1379402837567135amp;usg=AFQjCNF3o7umf3jyJpNDPuF7KTibavE4aA">here</A>.
</BODY>
</HTML>

```

上述输出说明所请求的档案被转移到了http://www.google.com.hk。

这是可以通过使用-L选项进行强制重定向

```
# 让curl使用地址重定向，此时会查询google.com.hk站点
curl -L http://www.google.com

```

### [#](#断点续传) 断点续传

通过使用-C选项可对大文件使用断点续传功能，如:

```
# 当文件在下载完成之前结束该进程
$ curl -O http://www.gnu.org/software/gettext/manual/gettext.html
#############             20.1%
# 通过添加-C选项继续对该文件进行下载，已经下载过的文件不会被重新下载
curl -C - -O http://www.gnu.org/software/gettext/manual/gettext.html
##############            21.1%

```

### [#](#对curl使用网络限速) 对CURL使用网络限速

通过--limit-rate选项对CURL的最大网络使用进行限制

```
# 下载速度最大不会超过1000B/second
curl --limit-rate 1000B -O http://www.gnu.org/software/gettext/manual/gettext.html

```

### [#](#下载指定时间内修改过的文件) 下载指定时间内修改过的文件

当下载一个文件时，可对该文件的最后修改日期进行判断，如果该文件在指定日期内修改过，就进行下载，否则不下载。 该功能可通过使用-z选项来实现:

```
# 若yy.html文件在2011/12/21之后有过更新才会进行下载
curl -z 21-Dec-11 http://www.example.com/yy.html

```

### [#](#curl授权) CURL授权

在访问需要授权的页面时，可通过-u选项提供用户名和密码进行授权

```
curl -u username:password URL
 
# 通常的做法是在命令行只输入用户名，之后会提示输入密码，这样可以保证在查看历史记录时不会将密码泄露
curl -u username URL

```

### [#](#从ftp服务器下载文件) 从FTP服务器下载文件

CURL同样支持FTP下载，若在url中指定的是某个文件路径而非具体的某个要下载的文件名，CURL则会列出该目录下的所有文件名而并非下载该目录下的所有文件

```
# 列出public_html下的所有文件夹和文件
curl -u ftpuser:ftppass -O ftp://ftp_server/public_html/

# 下载xss.php文件
curl -u ftpuser:ftppass -O ftp://ftp_server/public_html/xss.php

```

### [#](#上传文件到ftp服务器) 上传文件到FTP服务器

通过 -T 选项可将指定的本地文件上传到FTP服务器上 复制代码

```
# 将myfile.txt文件上传到服务器
curl -u ftpuser:ftppass -T myfile.txt ftp://ftp.testserver.com

# 同时上传多个文件
curl -u ftpuser:ftppass -T "{file1,file2}" ftp://ftp.testserver.com

# 从标准输入获取内容保存到服务器指定的文件中
curl -u ftpuser:ftppass -T - ftp://ftp.testserver.com/myfile_1.txt

```

### [#](#获取更多信息) 获取更多信息

通过使用 -v 和 -trace获取更多的链接信息

通过字典查询单词

```
1 # 查询bash单词的含义
2 curl dict://dict.org/d:bash
3 
4 # 列出所有可用词典
5 curl dict://dict.org/show:db
6 
7 # 在foldoc词典中查询bash单词的含义
8 curl dict://dict.org/d:bash:foldoc

```

### [#](#为curl设置代理) 为CURL设置代理

-x 选项可以为CURL添加代理功能

```
1 # 指定代理主机和端口
2 curl -x proxysever.test.com:3128 http://google.co.in

```

### [#](#保存与使用网站cookie信息) 保存与使用网站cookie信息

```
1 # 将网站的cookies信息保存到sugarcookies文件中
2 curl -D sugarcookies http://localhost/sugarcrm/index.php
3 
4 # 使用上次保存的cookie信息
5 curl -b sugarcookies http://localhost/sugarcrm/index.php

```

### [#](#传递请求数据) 传递请求数据

默认curl使用GET方式请求数据，这种方式下直接通过URL传递数据 可以通过 --data/-d 方式指定使用POST方式传递数据

```
1 # GET
2 curl -u username https://api.github.com/user?access_token=XXXXXXXXXX
3 
4 # POST
5 curl -u username --data "param1=value1&param2=value" https://api.github.com
6 
7 # 也可以指定一个文件，将该文件中的内容当作数据传递给服务器端
8 curl --data @filename https://github.api.com/authorizations

```

注: 默认情况下，通过POST方式传递过去的数据中若有特殊字符，首先需要将特殊字符转义在传递给服务器端，如value值中包含有空格，则需要先将空格转换成%20，如:

```
1 curl -d "value%201" http://hostname.com

```

在新版本的CURL中，提供了新的选项 --data-urlencode，通过该选项提供的参数会自动转义特殊字符。

```
1 curl --data-urlencode "value 1" http://hostname.com

```

除了使用GET和POST协议外，还可以通过 -X 选项指定其它协议，如:

```
1 curl -I -X DELETE https://api.github.cim

```

### [#](#上传文件) 上传文件

```
1 curl --form "fileupload=@filename.txt" http://hostname/resource

```

[#](#参考) 参考
-----------

* http://www.thegeekstuff.com/2012/04/curl-examples/
* http://www.cnblogs.com/gbyukg/p/3326825.html