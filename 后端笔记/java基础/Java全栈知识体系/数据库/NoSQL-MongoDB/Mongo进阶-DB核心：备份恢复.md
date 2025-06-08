[#](#mongo进阶-db核心-备份恢复) Mongo进阶 - DB核心：备份恢复
===========================================

> mongoexport/mongoimport导入/导出的是JSON格式，而mongodump/mongorestore导入/导出的是BSON格式

* [Mongo进阶 - DB核心：备份恢复](#mongo%E8%BF%9B%E9%98%B6---db%E6%A0%B8%E5%BF%83%E5%A4%87%E4%BB%BD%E6%81%A2%E5%A4%8D)
  + [MongoDB的备份恢复](#mongodb%E7%9A%84%E5%A4%87%E4%BB%BD%E6%81%A2%E5%A4%8D)
    - [JSON格式：mongoexport/mongoimport](#json%E6%A0%BC%E5%BC%8Fmongoexportmongoimport)
    - [BSON格式：mongoexport/mongoimport](#bson%E6%A0%BC%E5%BC%8Fmongoexportmongoimport)
  + [参考文章](#%E5%8F%82%E8%80%83%E6%96%87%E7%AB%A0)

[#](#mongodb的备份恢复) MongoDB的备份恢复
-------------------------------

> mongoexport/mongoimport导入/导出的是JSON格式，而mongodump/mongorestore导入/导出的是BSON格式。

JSON可读性强但体积较大，BSON则是二进制文件，体积小但对人类几乎没有可读性。

在一些mongodb版本之间，BSON格式可能会随版本不同而有所不同，所以不同版本之间用mongodump/mongorestore可能不会成功，具体要看版本之间的兼容性。当无法使用BSON进行跨版本的数据迁移的时候，使用JSON格式即mongoexport/mongoimport是一个可选项。跨版本的mongodump/mongorestore并不推荐，实在要做请先检查文档看两个版本是否兼容（大部分时候是的）。

JSON虽然具有较好的跨版本通用性，但其只保留了数据部分，不保留索引，账户等其他基础信息。使用时应该注意。

### [#](#json格式-mongoexport-mongoimport) JSON格式：mongoexport/mongoimport

JSON可读性强但体积较大，JSON虽然具有较好的跨版本通用性，但其只保留了数据部分，不保留索引，账户等其他基础信息。

### [#](#bson格式-mongoexport-mongoimport) BSON格式：mongoexport/mongoimport

BSON则是二进制文件，体积小但对人类几乎没有可读性。

[#](#参考文章) 参考文章
---------------

https://www.cnblogs.com/clsn/p/8244206.html