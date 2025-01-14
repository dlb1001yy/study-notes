 

首先需要下载一个叫Teleport Ultra的[软件](https://marketing.csdn.net/p/3127db09a98e0723b83b2914d9256174?pId=2782&utm_source=glcblog&spm=1001.2101.3001.7020)，可以百度下载，然后安装，安装的步骤很简单就是典型的windows应用程序的安装过程。  
其他还要下载一个叫Easy CHM的软件，安装同上。  
这里制作SNMP4J，网站为：[http://www.snmp4j.org/doc/index.html](http://www.snmp4j.org/doc/index.html)  
1、先利用第一个软件将网页全部下载下来。步骤如下：

![11997621-597af983375ee6b8.png](https://i-blog.csdnimg.cn/blog_migrate/ff0719c6dd68468d11cf859bfbdd533b.png)

然后，弹出对话框，我们选择第二项"复制一个网站，包含该网站的目录结构"，然后单击"下一步"。

![11997621-0e15a74640ba3b64.png](https://i-blog.csdnimg.cn/blog_migrate/a3f2df32345449d6d26e29114a60a79a.png)

然后，我们输入地址: [http://www.snmp4j.org/doc/index.html](http://www.snmp4j.org/doc/index.html)，单击"下一步"。

![11997621-38eaf6659cdcb536.png](https://i-blog.csdnimg.cn/blog_migrate/f6f1148b32a8381eea75b1a73de592ef.png)

然后选择第四项"所有文件"，因为这个网站不用注册用户，所以下面的用户名和密码留空即可，单击"下一步"。

![11997621-8506c83e8c4d4878.png](https://i-blog.csdnimg.cn/blog_migrate/607230f536e01921495f4d42c5f08391.png)

此时，向导对话框提示恭喜！，项目就已经创建好了，单击"完成"按钮，左边栏里面会出现我们建好的项目。

![11997621-488d7031d465c174.png](https://i-blog.csdnimg.cn/blog_migrate/ac31a3a34e0673446ef4d6b4bd1ed827.png)

这时候，系统会弹出对话框询问我们项目保存在哪里，此时自己新建一个文件夹用于保存要下载的网页文件和项目即可。项目格式为.tpu和这个文件同目录下会建立一个和项目同名的文件夹，具体文件会保存在这个文件夹内。

![11997621-98d4b19d13bc5db1.png](https://i-blog.csdnimg.cn/blog_migrate/0226057e4a662f731c5770234acc9f66.png)

好了，现在我们单击工具栏中蓝色三角符号的运行按钮，项目就开始下载了，这个时候会从我们指定的网站下载所有的页面到本地。

![11997621-85bd1eb69c8d0947.png](https://i-blog.csdnimg.cn/blog_migrate/f3122cc6d62dac0561243aca794235e1.png)

这时候我们需要耐心等待下载完毕即可，如果我们下载了一部分不想继续下载了，我们可以单击工具栏的方框，方框背景为白色，这个是"停止"按钮。

![11997621-d7fd07df9ef1ee46.png](https://i-blog.csdnimg.cn/blog_migrate/271fc4c102c9331b14f3d23c9ca9a9dd.png)

停止后，系统弹出提示，一共下载了多少文件，这些文件已经保存到我们本地，我们单击"确定"。

![11997621-d24a986cde8fc5a5.png](https://i-blog.csdnimg.cn/blog_migrate/f0790e5a01bb26e8275fa9f6e3035983.png)

这个时候我们打开相应的文件夹，会找到很多网页文件，可以用浏览器打开index.html看一下首页，如下图所示:

![11997621-80a11fe13b0ba770.png](https://i-blog.csdnimg.cn/blog_migrate/4a07ba7d3c9bd8e423a76f0b3e5426a0.png)

好了，到这里网站就已经下载完毕了，我们接下来进行第二步就是翻译成中文了。编辑.HTML文件我们还要用到一款软件Dreamweaver来编辑，过程非常简单。

2、下载安装好Dreamweaver后，对要翻译的文件鼠标右键，打开方式选择Dreamweaver。

![11997621-50cd10f7d649006a.png](https://i-blog.csdnimg.cn/blog_migrate/588a98eda25880e9e36991ce0cc378be.png)

打开主界面后单击工具栏的设计按钮，对需要翻译的地方修改为中文，然后单击保存。

![11997621-14584c754b40bd9f.png](https://i-blog.csdnimg.cn/blog_migrate/7bb8c042fe29f3ce73bce455c4a91a0d.png)

好了，到这里网站就已经翻译完毕了，我们接下来进行第三步就是编译成.CHM文件了。

2、编译.CHM文件我们还要用到一款软件Easy CHM来编译，过程非常简单。

下载好Easy CHM后，我们安装好双击打开，打开主界面后单击工具栏的新建按钮，新建一个项目。

![11997621-4d128acda43dbe31.png](https://i-blog.csdnimg.cn/blog_migrate/b670586cbeedd84cc9ccb7269e8045a3.png)

这时候弹出窗口，询问我们要编译的文件位置，我们选好刚才下载下来的项目文件夹下的[www.snmp4j.org](http://www.snmp4j.org)文件夹即可，单击"确定"按钮。

![11997621-46d875b5793bd258.png](https://i-blog.csdnimg.cn/blog_migrate/0c8836b51976f1326c6a6f4852e028ea.png)

这时候会让我们指定新工程目录，根据需要自己选择就行了，然后文件类型下拉菜单要选择_._意思是所有格式的文件，然后包括所有的子目录前面打上勾，单击"确定"按钮。

![11997621-6dc6d3d9d3811410.png](https://i-blog.csdnimg.cn/blog_migrate/1c4363dc734c5b5b093d4c0f55fc223b.png)

![11997621-82882425d05fe705.png](https://i-blog.csdnimg.cn/blog_migrate/839c217b50b22e783e7ecd8542bf8f68.png)

然后会搜索文件，搜索完毕后，可以查看源文件和预览，也可以看到网站结构，确认无误后，我们单击"编译"按钮。

![11997621-9e518c8ea19a2cfc.png](https://i-blog.csdnimg.cn/blog_migrate/52868104dcd0a965697c6d4f1c57f2d1.png)

然后弹出对话框，我们设置好CHM的标题，其他默认就可以，如果需要我们首先单击"CHM设置"，设置完毕后单击"应用"按钮，都确认好了，单击"生成CHM"按钮即可开始生成。看下图:

![11997621-3735713f738c0063.png](https://i-blog.csdnimg.cn/blog_migrate/3b9060fdaa26979bfe62bae86ef66963.png)

我们耐心等待文件输出完毕，然后保存项目并关闭Easy CHM后打开我们刚才编译好的CHM文件目录，双击打开[www.snmp4j.CHM](http://www.snmp4j.CHM)文件，就可以查看啦。

![11997621-afc189c1d6c254c9.png](https://i-blog.csdnimg.cn/blog_migrate/4970af857e36891a110d8028f4db44ff.png)

到这里我们的.CHM文件就制作完毕了，过程虽然有点长，但实际很简单。 
