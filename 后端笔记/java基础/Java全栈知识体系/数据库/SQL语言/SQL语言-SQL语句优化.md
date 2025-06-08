[#](#sql语言-sql语句优化) SQL语言 - SQL语句优化
===================================

> 最后，再总结一些SQL语句的优化建议。@pdai

* [SQL语言 - SQL语句优化](#sql%e8%af%ad%e8%a8%80---sql%e8%af%ad%e5%8f%a5%e4%bc%98%e5%8c%96)
  + [负向查询不能使用索引](#%e8%b4%9f%e5%90%91%e6%9f%a5%e8%af%a2%e4%b8%8d%e8%83%bd%e4%bd%bf%e7%94%a8%e7%b4%a2%e5%bc%95)
  + [前导模糊查询不能使用索引](#%e5%89%8d%e5%af%bc%e6%a8%a1%e7%b3%8a%e6%9f%a5%e8%af%a2%e4%b8%8d%e8%83%bd%e4%bd%bf%e7%94%a8%e7%b4%a2%e5%bc%95)
  + [数据区分不明显的不建议创建索引](#%e6%95%b0%e6%8d%ae%e5%8c%ba%e5%88%86%e4%b8%8d%e6%98%8e%e6%98%be%e7%9a%84%e4%b8%8d%e5%bb%ba%e8%ae%ae%e5%88%9b%e5%bb%ba%e7%b4%a2%e5%bc%95)
  + [字段的默认值不要为 null](#%e5%ad%97%e6%ae%b5%e7%9a%84%e9%bb%98%e8%ae%a4%e5%80%bc%e4%b8%8d%e8%a6%81%e4%b8%ba-null)
  + [在字段上进行计算不能命中索引](#%e5%9c%a8%e5%ad%97%e6%ae%b5%e4%b8%8a%e8%bf%9b%e8%a1%8c%e8%ae%a1%e7%ae%97%e4%b8%8d%e8%83%bd%e5%91%bd%e4%b8%ad%e7%b4%a2%e5%bc%95)
  + [最左前缀问题](#%e6%9c%80%e5%b7%a6%e5%89%8d%e7%bc%80%e9%97%ae%e9%a2%98)
  + [如果明确知道只有一条记录返回](#%e5%a6%82%e6%9e%9c%e6%98%8e%e7%a1%ae%e7%9f%a5%e9%81%93%e5%8f%aa%e6%9c%89%e4%b8%80%e6%9d%a1%e8%ae%b0%e5%bd%95%e8%bf%94%e5%9b%9e)
  + [不要让数据库帮我们做强制类型转换](#%e4%b8%8d%e8%a6%81%e8%ae%a9%e6%95%b0%e6%8d%ae%e5%ba%93%e5%b8%ae%e6%88%91%e4%bb%ac%e5%81%9a%e5%bc%ba%e5%88%b6%e7%b1%bb%e5%9e%8b%e8%bd%ac%e6%8d%a2)
  + [如果需要进行 join 的字段两表的字段类型要相同](#%e5%a6%82%e6%9e%9c%e9%9c%80%e8%a6%81%e8%bf%9b%e8%a1%8c-join-%e7%9a%84%e5%ad%97%e6%ae%b5%e4%b8%a4%e8%a1%a8%e7%9a%84%e5%ad%97%e6%ae%b5%e7%b1%bb%e5%9e%8b%e8%a6%81%e7%9b%b8%e5%90%8c)
* [参考](#%e5%8f%82%e8%80%83)

[#](#负向查询不能使用索引) 负向查询不能使用索引
---------------------------

```
select name from user where id not in (1,3,4);

```

应该修改为:

```
select name from user where id in (2,5,6);

```

[#](#前导模糊查询不能使用索引) 前导模糊查询不能使用索引
-------------------------------

如:

```
select name from user where name like '%zhangsan'

```

非前导则可以:

```
select name from user where name like 'zhangsan%'

```

建议可以考虑使用 `Lucene` 等全文索引工具来代替频繁的模糊查询。

[#](#数据区分不明显的不建议创建索引) 数据区分不明显的不建议创建索引
-------------------------------------

如 user 表中的性别字段，可以明显区分的才建议创建索引，如身份证等字段。

[#](#字段的默认值不要为-null) 字段的默认值不要为 null
-----------------------------------

这样会带来和预期不一致的查询结果。

[#](#在字段上进行计算不能命中索引) 在字段上进行计算不能命中索引
-----------------------------------

```
select name from user where FROM_UNIXTIME(create_time) < CURDATE();

```

应该修改为:

```
select name from user where create_time < FROM_UNIXTIME(CURDATE());

```

[#](#最左前缀问题) 最左前缀问题
-------------------

如果给 user 表中的 username pwd 字段创建了复合索引那么使用以下SQL 都是可以命中索引:

```
select username from user where username='zhangsan' and pwd ='axsedf1sd'

select username from user where pwd ='axsedf1sd' and username='zhangsan'

select username from user where username='zhangsan'

```

但是使用

```
select username from user where pwd ='axsedf1sd'

```

是不能命中索引的。

[#](#如果明确知道只有一条记录返回) 如果明确知道只有一条记录返回
-----------------------------------

```
select name from user where username='zhangsan' limit 1

```

可以提高效率，可以让数据库停止游标移动。

[#](#不要让数据库帮我们做强制类型转换) 不要让数据库帮我们做强制类型转换
---------------------------------------

```
select name from user where telno=18722222222

```

这样虽然可以查出数据，但是会导致全表扫描。

需要修改为

```
select name from user where telno='18722222222'

```

[#](#如果需要进行-join-的字段两表的字段类型要相同) 如果需要进行 join 的字段两表的字段类型要相同
---------------------------------------------------------

不然也不会命中索引。

[#](#参考) 参考
===========

* https://github.com/realpdai/JCSprout/blob/master/MD/SQL-optimization.md
* http://blog.csdn.net/u010003835/article/details/54381080
* + [MySQL 大表优化方案在新窗口打开](https://mp.weixin.qq.com/s/BMQC2oJlhLoeBDtveXgHpw)