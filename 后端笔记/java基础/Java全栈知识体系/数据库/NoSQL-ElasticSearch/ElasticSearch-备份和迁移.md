[#](#elasticsearch-备份和迁移) ElasticSearch - 备份和迁移
===============================================

* [ElasticSearch - 备份和迁移](#elasticsearch---%e5%a4%87%e4%bb%bd%e5%92%8c%e8%bf%81%e7%a7%bb)
  + [方案](#%e6%96%b9%e6%a1%88)
    - [离线方案](#%e7%a6%bb%e7%ba%bf%e6%96%b9%e6%a1%88)
    - [增量备份方案](#%e5%a2%9e%e9%87%8f%e5%a4%87%e4%bb%bd%e6%96%b9%e6%a1%88)
  + [使用快照进行备份](#%e4%bd%bf%e7%94%a8%e5%bf%ab%e7%85%a7%e8%bf%9b%e8%a1%8c%e5%a4%87%e4%bb%bd)
    - [配置信息](#%e9%85%8d%e7%bd%ae%e4%bf%a1%e6%81%af)
    - [创建仓库](#%e5%88%9b%e5%bb%ba%e4%bb%93%e5%ba%93)
    - [创建快照](#%e5%88%9b%e5%bb%ba%e5%bf%ab%e7%85%a7)
    - [恢复数据](#%e6%81%a2%e5%a4%8d%e6%95%b0%e6%8d%ae)
  + [方案使用场景](#%e6%96%b9%e6%a1%88%e4%bd%bf%e7%94%a8%e5%9c%ba%e6%99%af)
  + [迁移考虑的问题](#%e8%bf%81%e7%a7%bb%e8%80%83%e8%99%91%e7%9a%84%e9%97%ae%e9%a2%98)

[#](#方案) 方案
-----------

### [#](#离线方案) 离线方案

* Snapshot
* Reindex
* Logstash
* ElasticSearch-dump
* ElasticSearch-Exporter

### [#](#增量备份方案) 增量备份方案

* logstash

[#](#使用快照进行备份) 使用快照进行备份
-----------------------

### [#](#配置信息) 配置信息

注册前要注意配置文件加上: elasticsearch.yml

```
path.repo: ["/opt/elasticsearch/backup"]

```

### [#](#创建仓库) 创建仓库

> 注册一个仓库，存放快照，记住，这里不是生成快照，只是注册一个仓库

```
curl -XPUT 'http://10.11.60.5:9200/_snapshot/repo_backup_1' -H 'Content-Type: application/json' -d '{
	"type": "fs",
	"settings": {
		"location": "/opt/elasticsearch/backup",
		"max_snapshot_bytes_per_sec": "20mb",
		"max_restore_bytes_per_sec": "20mb",
		"compress": true
	}
}'

```

查看仓库信息:

```
curl -XGET 'http://10.11.60.5:9200/_snapshot/repo_backup_1?pretty'

```

返回内容

```
[root@STOR-ES elasticsearch]# curl -XGET 'http://10.11.60.5:9200/_snapshot/repo_backup_1?pretty'
{
  "repo_backup_1" : {
    "type" : "fs",
    "settings" : {
      "location" : "/opt/elasticsearch/backup",
      "max_restore_bytes_per_sec" : "20mb",
      "compress" : "true",
      "max_snapshot_bytes_per_sec" : "20mb"
    }
  }
}

```

### [#](#创建快照) 创建快照

```
curl -XPUT 'http://10.11.60.5:9200/_snapshot/repo_backup_1/snapshot_1?wait_for_completion=true&pretty' -H 'Content-Type: application/json' -d '{
	"indices": "bro-2019-09-14,bro-2019-09-15,wmi-2019-09-14,wmi-2019-09-15,syslog-2019-09-14,sylog-2019-09-15",
	"rename_pattern": "bro_(.+)",
	"rename_replacement": "dev_bro_$1",
	"ignore_unavailable": true,
	"include_global_state": true
}'

```

执行

```
{
  "snapshot" : {
    "snapshot" : "snapshot_1",
    "version_id" : 2040399,
    "version" : "2.4.3",
    "indices" : [ "bro-2019-09-14", "bro-2019-09-15", "wmi-2019-09-15", "syslog-2019-09-14", "wmi-2019-09-14" ],
    "state" : "SUCCESS",
    "start_time" : "2019-09-18T05:58:08.860Z",
    "start_time_in_millis" : 1568786288860,
    "end_time" : "2019-09-18T06:02:18.037Z",
    "end_time_in_millis" : 1568786538037,
    "duration_in_millis" : 249177,
    "failures" : [ ],
    "shards" : {
      "total" : 25,
      "failed" : 0,
      "successful" : 25
    }
  }
}

```

### [#](#恢复数据) 恢复数据

[#](#方案使用场景) 方案使用场景
-------------------

[#](#迁移考虑的问题) 迁移考虑的问题
---------------------

* 版本问题，从低版本到高版本数据的迁移
* 多租户的适配问题

> 多个工厂的数据进入不同index, 原有的数据bro-2019-09-15的数据需要进入factorycode-bro-2019-09-15

* 多次或者分批迁移数据
* 数据在迁移时候富化
* FieldMapping 和 数据信息 分离?