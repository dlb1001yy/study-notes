# win系统如何同时安装MySQL5和MySQL8

## 1、准备好两种版本的数据库

```
下载链接https://downloads.mysql.com/archives/community/
```

![image-20240304200302401](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/67dd1681f7ba629f258a06795f597e1f.png)


注意

> 1、不要下载成安装版本的也就是带上Install的
> 2、最上边的Prodect Version可以选择版本，5的同理下载 

## 2、下载后解压到你指定的目录

建议在同一目录，方便后期查找维护，解压后的效果如下所示

![image-20240304200623026](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/c1aecde308c1b4a19b504f141afca2da.png)

## 3、手动配置安装MySQL5和8

打开解压好的文件夹，里面是没有data文件夹和my.ini文件的，如果有data，删掉它

![image-20240304201112828](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b9ee8a967f6ebd7264a72c50fc048ae1.png)

安装过程

> 1、创建配置文件my.ini
> 2、生成date文件

### 安装MySQL5

#### 3.1创建my.ini文件

你需要做的事情：

```
1、创建my.ini文件，新手记得先去把文件拓展名打开
	然后新建一个记事本文件，将名字和后缀全部删掉，更改问my.ini，然后点击确认修改
2、拷贝下面的内容到你所新建的my.ini文件里面
3、修改
	# 设置mysql的安装目录
	basedir=你的安装目录（建议复制，避免写错）
	# 设置mysql数据库的数据的存放目录（自动生成，不然可能报错）
	datadir=你的安装目录\data
4、点击保存（Ctrl + S）	
```

注意：这里为了区分MySQL5和MySQL8，将MySQL5 的端口设置为了3305，同理由，MySQL8的为3308，后续在使用的时候记得要根据不同的版本设置不同的版本端口

```ini
[mysql]

# 设置mysql客户端默认字符集

default-character-set=utf8
port = 3305
[mysqld]

# 设置3305端口

port = 3305

# 设置mysql的安装目录

basedir=D:\No Install\mysql\mysql-5.7.31-winx64

# 设置mysql数据库的数据的存放目录（自动生成，不然可能报错）

datadir=D:\No Install\mysql\mysql-5.7.31-winx64\data

# 允许最大连接数

max_connections=10000

# 允许最大连接人数

max_user_connections=1000

# 服务端使用的字符集默认为8比特编码的latin1字符集

character-set-server=utf8

# 创建新表时将使用的默认存储引擎

default-storage-engine=INNODB

# 连接时间

wait_timeout=31536000
interactive_timeout=31536000
```



#### 3.2生成data文件夹

```
1、以管理员身份进入dos命令窗口
	win+R 输入cmd，同时按下ctrl+Shift+Enter，点击是
2、进入到你的MySQL安装目录的bin文件夹里（不会看下图）
3、输入指令 mysqld --initialize【此时，如果出现了下述错误，稍等，去看我这个博客】
4、去生成的data文件夹里面找到一个后缀名为.err的文件，
	在里面搜索password，记录下刚才生成的密码！！
```

![image-20240304205441089](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/f1776544bfde8fd0539ac1955f5422af.png)

![image-20240304202714639](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/9b08f32165df49c400252efb065d664a.png)

![image-20240304202824293](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/118946281f4753abfa3a4ed31a445318.png)

### 安装MySQL8

#### 3.1创建my.ini文件

你需要做的事情：

```
1、创建my.ini文件，新手记得先去把文件拓展名打开
	然后新建一个记事本文件，将名字和后缀全部删掉，更改问my.ini，然后点击确认修改
2、拷贝下面的内容到你所新建的my.ini文件里面
3、修改

	# 设置mysql的安装目录

	basedir=你的MySQL8安装目录（建议复制，避免写错）

	# 设置mysql数据库的数据的存放目录（自动生成，不然可能报错）

	datadir=你的MySQL8安装目录\data
4、点击保存（Ctrl + S）	
```

```ini
[mysql]

# 设置mysql客户端默认字符集

default-character-set=utf8
[mysqld]

# 设置3308端口

port = 3308

# 设置mysql的安装目录

basedir=D:\\No Install\\mysql\\mysql-8.3.0-winx64

# 设置mysql数据库的数据的存放目录（自动生成，不然可能报错）

datadir=D:\\No Install\\mysql\\mysql-8.3.0-winx64\\data

# 允许最大连接数

max_connections=10000

# 允许最大连接人数

max_user_connections=1000

# 服务端使用的字符集默认为8比特编码的latin1字符集

character-set-server=utf8

# 创建新表时将使用的默认存储引擎

default-storage-engine=INNODB# 连接时间一年
wait_timeout=31536000
interactive_timeout=31536000
```

#### 3.2生成data文件夹

```
1、以管理员身份进入dos命令窗口
	win+R 输入cmd，同时按下ctrl+Shift+Enter，点击是
2、进入到你的MySQL安装目录的bin文件夹里（不会看下图）
3、输入指令 mysqld --initialize
4、去生成的data文件夹里面找到一个后缀名为.err的文件，
	在里面搜索password，记录下刚才生成的密码！！！
```

![image-20240304202714639](https://i-blog.csdnimg.cn/blog_migrate/9b08f32165df49c400252efb065d664a.png)

![image-20240304202824293](https://i-blog.csdnimg.cn/blog_migrate/118946281f4753abfa3a4ed31a445318.png)



## 4、配置环境变量

```
1、进入环境变量，新建系统变量
MYSQL5_HOME、MYSQL8_HOME
2、找到path，双击进入后，新建两个新的值
%MYSQL5_HOME\bin%、%MYSQL8_HOME\bin%
3、点击三次确定即可
```

![image-20240304204108362](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/b258094ea98143699a798fbd30d1006b.png)

![image-20240304203314177](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ada11d3e7e8d6d4b6be47bde6c68a227.png)

![image-20240304204244635](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/eaefbc4fc0337fa42143f5727ea61990.png)

![image-20240304203757417](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/63cc401175d277c594ff758b3f6049cc.png)



## 5、配置服务

配置MySQL5

```
1、按照上述步骤3，进入MYSQL5的bin目录下
2、输入指令 mysqld --install MYSQL5
		这里后边的MySQL5是为了防止配置8的时候产生冲突
3、启动服务 net start MySQL5
4、登录MySQL，输入指令mysql -u root -P 3305 -h localhost -p
	按下回车，输入刚才查找出来的密码，进入系统
5、修改密码，输入指令，注意末尾分号
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '你的密码';
6、刷新权限：flush privileges;
```

![image-20240304205214828](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/a754aaa37f2d821dc1a2a05839a3bfb6.png)

配置MySQL8

```
1、按照上述步骤3，进入MYSQL8的bin目录下
2、输入指令 mysqld --install MYSQL8
		这里后边的MySQL5是为了防止配置8的时候产生冲突
3、启动服务 net start MySQL8
4、登录MySQL，输入指令mysql -u root -P 3308 -h localhost -p
	按下回车，输入刚才查找出来的密码，进入系统
5、修改密码，输入指令，注意末尾分号
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '你的密码';
6、刷新权限：flush privileges;
```


![image-20240304205039711](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/779ee1cc9a499699fe95003b00b9e152.png)

