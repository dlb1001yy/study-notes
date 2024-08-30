# mysql.help_topic的作用以及使用方法

> 介绍了关于mysql.help_topic的作用以及使用方法,mysql.help_topic表是MySQL数据库中的一个系统表,它存储了MySQL数据库中所有可用的帮助主题的信息

**mysql.help_topic本身是mysql的一张信息表,用来存储各种注释等帮助信息.比如**

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2023112416172759.png)

同时它有一个特点,拥有一个自增为1的id属性--help_topic_id 并且 拥有固定数量的数据

**这时就可以通过这两个特点做一些表关联操作来达到简单sql无法达到的事情.**

比如如下这段

```sql
SELECT
	DATE ( DATE_ADD( '2022-05-01' , INTERVAL @s DAY  ) ) AS  date ,
	'异常总条数'  AS  e_name,
	@s := @s + 1 AS ` index`
FROM
	mysql.help_topic,
	( SELECT  @s := 0 ) temp 
WHERE
	@s <= DATEDIFF( '2022-05-31' , '2022-05-01' );
```

 查询结果

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2023112416172760.png)

```
( SELECT @s := 0 ) temp
```

**原本只有一条记录,和mysql.help_topic关联后就可以展示多条数据.**

再举一个例子可以将自定义的字符串转换为列数据

```sql
SELECT
	substring_index( substring_index( a.phone, ',', b.help_topic_id + 1 ), ',', - 1 ) AS phone 
FROM
	( SELECT '15555555555,12222222222' AS phone FROM DUAL ) a
	INNER JOIN mysql.help_topic b ON b.help_topic_id < (
		length( a.phone ) - length(
		REPLACE ( a.phone, ',', '' )) + 1 
	)
```

老规矩本来只有一条记录的a表,关联查询后查询出多条数据,where条件根据分隔符','判断共几条数据,select中查询固定范围字符串,substring_index先从左向右截取到第b.help_topic_id+1个','字符串,再从右向左截取第一个也就是最后一个,由此取出当前应该显示的字符

查询结果

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/2023112416172961.png)

# mysql使用mysql.help_topic表实现一行转多行功能详解

使用到数据库自带的mysql.help_topic表来属性拆分，help_topic表就是实现行转列功能

```sql
SELECT
	SUBSTRING_INDEX(
		SUBSTRING_INDEX('1,2,3,4,5',',',help_topic_id + 1),',' ,- 1) test
FROM
	mysql.help_topic
WHERE
	help_topic_id < (LENGTH('1,2,3,4,5')) - LENGTH(REPLACE ('1,2,3,4,5', ',', '')) + 1;
```

![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/bad551c0b6da6d6247157818f96b94b7.png)

**SUBSTRING_INDEX(‘1,2,3,4,5’,‘,’,help_topic_id + 1)作用：**

> 层级输出(‘10,21,13,34,15’)
>
> ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ea828da7511269df4fe1e0cda674d58d.png)
>
> 如下所示：

**SUBSTRING_INDEX(SUBSTRING_INDEX(‘10,21,13,34,15’,‘,’,help_topic_id + 1),‘,’ ,- 1)作用：**

> 参数-1取最后一个值，示例如下：
>
> ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/488355a700e1965e3d339fcb547efbe1.png)

**(LENGTH(‘10,21,13,34,15’))作用：**

> 计算字符串总长度
>
> ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/69e3b238d6e7452dad69d7af1cdb3a78.png)

**LENGTH(REPLACE (‘10,21,13,34,15’, ‘,’, ‘’))作用：**

> 计算去除逗号的长度：
>
> ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/3e6dd49a2a86eb108e67fab939e3144b.png)


(LENGTH(‘10,21,13,34,15’)) - LENGTH(REPLACE (‘10,21,13,34,15’, ‘,’, ‘’)) + 1作用：

> 两者相减，计算出逗号分隔的字符串数量