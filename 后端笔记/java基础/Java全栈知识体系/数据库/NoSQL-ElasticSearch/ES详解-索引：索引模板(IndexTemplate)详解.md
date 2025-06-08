[#](#es详解-索引-索引模板-index-template-详解) ES详解 - 索引：索引模板(Index Template)详解
=====================================================================

> 前文介绍了索引的一些操作，特别是手动创建索引，但是批量和脚本化必然需要提供一种模板方式快速构建和管理索引，这就是本文要介绍的索引模板(Index Template)，它是一种告诉Elasticsearch在创建索引时如何配置索引的方法。为了更好的复用性，在7.8中还引入了组件模板。@pdai

* [ES详解 - 索引：索引模板(Index Template)详解](#es%E8%AF%A6%E8%A7%A3---%E7%B4%A2%E5%BC%95%E7%B4%A2%E5%BC%95%E6%A8%A1%E6%9D%BFindex-template%E8%AF%A6%E8%A7%A3)
  + [索引模板](#%E7%B4%A2%E5%BC%95%E6%A8%A1%E6%9D%BF)
    - [模板类型](#%E6%A8%A1%E6%9D%BF%E7%B1%BB%E5%9E%8B)
    - [索引模板中的优先级](#%E7%B4%A2%E5%BC%95%E6%A8%A1%E6%9D%BF%E4%B8%AD%E7%9A%84%E4%BC%98%E5%85%88%E7%BA%A7)
    - [内置索引模板](#%E5%86%85%E7%BD%AE%E7%B4%A2%E5%BC%95%E6%A8%A1%E6%9D%BF)
    - [案例](#%E6%A1%88%E4%BE%8B)
  + [模拟多组件模板](#%E6%A8%A1%E6%8B%9F%E5%A4%9A%E7%BB%84%E4%BB%B6%E6%A8%A1%E6%9D%BF)
    - [模拟某个索引结果](#%E6%A8%A1%E6%8B%9F%E6%9F%90%E4%B8%AA%E7%B4%A2%E5%BC%95%E7%BB%93%E6%9E%9C)
    - [模拟组件模板结果](#%E6%A8%A1%E6%8B%9F%E7%BB%84%E4%BB%B6%E6%A8%A1%E6%9D%BF%E7%BB%93%E6%9E%9C)
    - [模拟组件模板和自身模板结合后的结果](#%E6%A8%A1%E6%8B%9F%E7%BB%84%E4%BB%B6%E6%A8%A1%E6%9D%BF%E5%92%8C%E8%87%AA%E8%BA%AB%E6%A8%A1%E6%9D%BF%E7%BB%93%E5%90%88%E5%90%8E%E7%9A%84%E7%BB%93%E6%9E%9C)
  + [参考文章](#%E5%8F%82%E8%80%83%E6%96%87%E7%AB%A0)

[#](#索引模板) 索引模板
---------------

> 索引模板是一种告诉Elasticsearch在创建索引时如何配置索引的方法。

* **使用方式**

在创建索引之前可以先配置模板，这样在创建索引（手动创建索引或通过对文档建立索引）时，模板设置将用作创建索引的基础。

### [#](#模板类型) 模板类型

模板有两种类型：**索引模板**和**组件模板**。

1. **组件模板**是可重用的构建块，用于配置映射，设置和别名；它们不会直接应用于一组索引。
2. **索引模板**可以包含组件模板的集合，也可以直接指定设置，映射和别名。

### [#](#索引模板中的优先级) 索引模板中的优先级

1. 可组合模板优先于旧模板。如果没有可组合模板匹配给定索引，则旧版模板可能仍匹配并被应用。
2. 如果使用显式设置创建索引并且该索引也与索引模板匹配，则创建索引请求中的设置将优先于索引模板及其组件模板中指定的设置。
3. 如果新数据流或索引与多个索引模板匹配，则使用优先级最高的索引模板。

### [#](#内置索引模板) 内置索引模板

Elasticsearch具有内置索引模板，每个索引模板的优先级为100，适用于以下索引模式：

1. `logs-*-*`
2. `metrics-*-*`
3. `synthetics-*-*`

所以在涉及内建索引模板时，要避免索引模式冲突。更多可以参考[这里在新窗口打开](https://www.elastic.co/guide/en/elasticsearch/reference/current/index-templates.html)

### [#](#案例) 案例

* 首先**创建两个索引组件模板**：

```
PUT _component_template/component_template1
{
  "template": {
    "mappings": {
      "properties": {
        "@timestamp": {
          "type": "date"
        }
      }
    }
  }
}

PUT _component_template/runtime_component_template
{
  "template": {
    "mappings": {
      "runtime": { 
        "day_of_week": {
          "type": "keyword",
          "script": {
            "source": "emit(doc['@timestamp'].value.dayOfWeekEnum.getDisplayName(TextStyle.FULL, Locale.ROOT))"
          }
        }
      }
    }
  }
}

```

执行结果如下

![](/images/db/es/es-index-template-1.png)

* **创建使用组件模板的索引模板**

```
PUT _index_template/template_1
{
  "index_patterns": ["bar*"],
  "template": {
    "settings": {
      "number_of_shards": 1
    },
    "mappings": {
      "_source": {
        "enabled": true
      },
      "properties": {
        "host_name": {
          "type": "keyword"
        },
        "created_at": {
          "type": "date",
          "format": "EEE MMM dd HH:mm:ss Z yyyy"
        }
      }
    },
    "aliases": {
      "mydata": { }
    }
  },
  "priority": 500,
  "composed_of": ["component_template1", "runtime_component_template"], 
  "version": 3,
  "_meta": {
    "description": "my custom"
  }
}

```

执行结果如下

![](/images/db/es/es-index-template-2.png)

* 创建一个匹配`bar*`的索引`bar-test`

```
PUT /bar-test

```

然后获取mapping

```
GET /bar-test/_mapping

```

执行结果如下

![](/images/db/es/es-index-template-3.png)

[#](#模拟多组件模板) 模拟多组件模板
---------------------

> 由于模板不仅可以由多个组件模板组成，还可以由索引模板自身组成；那么最终的索引设置将是什么呢？ElasticSearch设计者考虑到这个，提供了API进行模拟组合后的模板的配置。

### [#](#模拟某个索引结果) 模拟某个索引结果

比如上面的template\_1, 我们不用创建bar\*的索引(这里模拟bar-pdai-test)，也可以模拟计算出索引的配置：

```
POST /_index_template/_simulate_index/bar-pdai-test

```

执行结果如下

![](/images/db/es/es-index-template-4.png)

### [#](#模拟组件模板结果) 模拟组件模板结果

当然，由于template\_1模板是由两个组件模板组合的，我们也可以模拟出template\_1被组合后的索引配置：

```
POST /_index_template/_simulate/template_1

```

执行结果如下：

```
{
  "template" : {
    "settings" : {
      "index" : {
        "number_of_shards" : "1"
      }
    },
    "mappings" : {
      "runtime" : {
        "day_of_week" : {
          "type" : "keyword",
          "script" : {
            "source" : "emit(doc['@timestamp'].value.dayOfWeekEnum.getDisplayName(TextStyle.FULL, Locale.ROOT))",
            "lang" : "painless"
          }
        }
      },
      "properties" : {
        "@timestamp" : {
          "type" : "date"
        },
        "created_at" : {
          "type" : "date",
          "format" : "EEE MMM dd HH:mm:ss Z yyyy"
        },
        "host_name" : {
          "type" : "keyword"
        }
      }
    },
    "aliases" : {
      "mydata" : { }
    }
  },
  "overlapping" : [ ]
}

```

### [#](#模拟组件模板和自身模板结合后的结果) 模拟组件模板和自身模板结合后的结果

* 新建两个模板

```
PUT /_component_template/ct1
{
  "template": {
    "settings": {
      "index.number_of_shards": 2
    }
  }
}

PUT /_component_template/ct2
{
  "template": {
    "settings": {
      "index.number_of_replicas": 0
    },
    "mappings": {
      "properties": {
        "@timestamp": {
          "type": "date"
        }
      }
    }
  }
}

```

模拟在两个组件模板的基础上，添加自身模板的配置

```


POST /_index_template/_simulate
{
  "index_patterns": ["my*"],
  "template": {
    "settings" : {
        "index.number_of_shards" : 3
    }
  },
  "composed_of": ["ct1", "ct2"]
}

```

执行的结果如下

```
{
  "template" : {
    "settings" : {
      "index" : {
        "number_of_shards" : "3",
        "number_of_replicas" : "0"
      }
    },
    "mappings" : {
      "properties" : {
        "@timestamp" : {
          "type" : "date"
        }
      }
    },
    "aliases" : { }
  },
  "overlapping" : [ ]
}

```

![](/images/db/es/es-index-template-5.png)

[#](#参考文章) 参考文章
---------------

https://www.elastic.co/guide/en/elasticsearch/reference/current/index-templates.html

https://www.elastic.co/guide/en/elasticsearch/reference/current/simulate-multi-component-templates.html