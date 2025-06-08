[#](#es详解-查询-dsl查询之term详解) ES详解 - 查询：DSL查询之Term详解
=================================================

> DSL查询另一种极为常用的是对词项进行搜索，官方文档中叫”term level“查询，本文主要对term level搜索进行详解。@pdai

* [ES详解 - 查询：DSL查询之Term详解](#es%E8%AF%A6%E8%A7%A3---%E6%9F%A5%E8%AF%A2dsl%E6%9F%A5%E8%AF%A2%E4%B9%8Bterm%E8%AF%A6%E8%A7%A3)
  + [Term查询引入](#term%E6%9F%A5%E8%AF%A2%E5%BC%95%E5%85%A5)
  + [Term查询](#term%E6%9F%A5%E8%AF%A2)
    - [字段是否存在:exist](#%E5%AD%97%E6%AE%B5%E6%98%AF%E5%90%A6%E5%AD%98%E5%9C%A8exist)
    - [id查询:ids](#id%E6%9F%A5%E8%AF%A2ids)
    - [前缀:prefix](#%E5%89%8D%E7%BC%80prefix)
    - [分词匹配:term](#%E5%88%86%E8%AF%8D%E5%8C%B9%E9%85%8Dterm)
    - [多个分词匹配:terms](#%E5%A4%9A%E4%B8%AA%E5%88%86%E8%AF%8D%E5%8C%B9%E9%85%8Dterms)
    - [按某个数字字段分词匹配:term set](#%E6%8C%89%E6%9F%90%E4%B8%AA%E6%95%B0%E5%AD%97%E5%AD%97%E6%AE%B5%E5%88%86%E8%AF%8D%E5%8C%B9%E9%85%8Dterm-set)
    - [通配符:wildcard](#%E9%80%9A%E9%85%8D%E7%AC%A6wildcard)
    - [范围:range](#%E8%8C%83%E5%9B%B4range)
    - [正则:regexp](#%E6%AD%A3%E5%88%99regexp)
    - [模糊匹配:fuzzy](#%E6%A8%A1%E7%B3%8A%E5%8C%B9%E9%85%8Dfuzzy)
  + [参考文章](#%E5%8F%82%E8%80%83%E6%96%87%E7%AB%A0)

[#](#term查询引入) Term查询引入
-----------------------

如前文所述，查询分基于文本查询和基于词项的查询:

![](/images/db/es/es-dsl-full-text-3.png)

本文主要讲基于词项的查询。

![](/images/db/es/es-dsl-term-1.png)

[#](#term查询) Term查询
-------------------

> 很多比较常用，也不难，就是需要结合实例理解。这里综合官方文档的内容，我设计一个测试场景的数据，以覆盖所有例子。@pdai

准备数据

```
PUT /test-dsl-term-level
{
  "mappings": {
    "properties": {
      "name": {
        "type": "keyword"
      },
      "programming_languages": {
        "type": "keyword"
      },
      "required_matches": {
        "type": "long"
      }
    }
  }
}

POST /test-dsl-term-level/_bulk
{ "index": { "_id": 1 }}
{"name": "Jane Smith", "programming_languages": [ "c++", "java" ], "required_matches": 2}
{ "index": { "_id": 2 }}
{"name": "Jason Response", "programming_languages": [ "java", "php" ], "required_matches": 2}
{ "index": { "_id": 3 }}
{"name": "Dave Pdai", "programming_languages": [ "java", "c++", "php" ], "required_matches": 3, "remarks": "hello world"}

```

### [#](#字段是否存在-exist) 字段是否存在:exist

由于多种原因，文档字段的索引值可能不存在：

* 源JSON中的字段是null或[]
* 该字段已"index" : false在映射中设置
* 字段值的长度超出ignore\_above了映射中的设置
* 字段值格式错误，并且ignore\_malformed已在映射中定义

所以exist表示查找是否存在字段。

![](/images/db/es/es-dsl-term-2.png)

### [#](#id查询-ids) id查询:ids

ids 即对id查找

```
GET /test-dsl-term-level/_search
{
  "query": {
    "ids": {
      "values": [3, 1]
    }
  }
}

```

![](/images/db/es/es-dsl-term-3.png)

### [#](#前缀-prefix) 前缀:prefix

通过前缀查找某个字段

```
GET /test-dsl-term-level/_search
{
  "query": {
    "prefix": {
      "name": {
        "value": "Jan"
      }
    }
  }
}

```

![](/images/db/es/es-dsl-term-4.png)

### [#](#分词匹配-term) 分词匹配:term

前文最常见的根据分词查询

```
GET /test-dsl-term-level/_search
{
  "query": {
    "term": {
      "programming_languages": "php"
    }
  }
}

```

![](/images/db/es/es-dsl-term-5.png)

### [#](#多个分词匹配-terms) 多个分词匹配:terms

按照读个分词term匹配，它们是or的关系

```
GET /test-dsl-term-level/_search
{
  "query": {
    "terms": {
      "programming_languages": ["php","c++"]
    }
  }
}

```

![](/images/db/es/es-dsl-term-6.png)

### [#](#按某个数字字段分词匹配-term-set) 按某个数字字段分词匹配:term set

设计这种方式查询的初衷是用文档中的数字字段动态匹配查询满足term的个数

```
GET /test-dsl-term-level/_search
{
  "query": {
    "terms_set": {
      "programming_languages": {
        "terms": [ "java", "php" ],
        "minimum_should_match_field": "required_matches"
      }
    }
  }
}

```

![](/images/db/es/es-dsl-term-7.png)

### [#](#通配符-wildcard) 通配符:wildcard

通配符匹配，比如`*`

```
GET /test-dsl-term-level/_search
{
  "query": {
    "wildcard": {
      "name": {
        "value": "D*ai",
        "boost": 1.0,
        "rewrite": "constant_score"
      }
    }
  }
}

```

![](/images/db/es/es-dsl-term-8.png)

### [#](#范围-range) 范围:range

常常被用在数字或者日期范围的查询

```
GET /test-dsl-term-level/_search
{
  "query": {
    "range": {
      "required_matches": {
        "gte": 3,
        "lte": 4
      }
    }
  }
}

```

![](/images/db/es/es-dsl-term-9.png)

### [#](#正则-regexp) 正则:regexp

通过[正则表达式](/md/develop/regex/dev-regex-all.html)查询

以"Jan"开头的name字段

```
GET /test-dsl-term-level/_search
{
  "query": {
    "regexp": {
      "name": {
        "value": "Ja.*",
        "case_insensitive": true
      }
    }
  }
}

```

![](/images/db/es/es-dsl-term-10.png)

### [#](#模糊匹配-fuzzy) 模糊匹配:fuzzy

官方文档对模糊匹配：编辑距离是将一个术语转换为另一个术语所需的一个字符更改的次数。这些更改可以包括：

* 更改字符（box→ fox）
* 删除字符（black→ lack）
* 插入字符（sic→ sick）
* 转置两个相邻字符（act→ cat）

```
GET /test-dsl-term-level/_search
{
  "query": {
    "fuzzy": {
      "remarks": {
        "value": "hell"
      }
    }
  }
}

```

![](/images/db/es/es-dsl-term-11.png)

[#](#参考文章) 参考文章
---------------

https://www.elastic.co/guide/en/elasticsearch/reference/current/term-level-queries.html