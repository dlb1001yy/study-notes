# 如何Typora自动上传图片到minio图床

#### 1.点击 **下载或更新** 按钮，会发现正在安装PicGO-Core。

 ![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260427102957.png)

#### 2.修改 `C:\Users\{username}\.picgo` 这个隐藏目录config.<span style="color: #3391E5">json配置</span>文件

```
{
  "picBed": {
    "uploader": "minio",
    "minio": {
      "endPoint": "127.0.0.1",
      "port": "8062",
      "useSSL": false,
      "accessKey": "xxxx",
      "secretKey": "dddd",
      "bucket": "yj-io",
      "sameNameFileProcessingMode": "跳过",
      "baseDir": "ty/",
      "customDomain": "",
      "isAutoArchive": true
    }
  },
  "picgoPlugins": {
    "picgo-plugin-minio": true
  }
}
```

#### 3.安装picgo-<span style="color: #3391E5">plugin</span>-minio

```
在C:\Users\{username}\.picgo中执行npm install picgo-plugin-minio
```

 ![在这里插入图片描述](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260427103005.png)

#### 4.配置minio

 ![](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260427103009.png)

#### 5.上传验证

**验证图片上传选项** 验证配置是否正确，当然也能验证 **minio** 是否配置正确，最后定能看到如下所示：

 ![image-20230519184645898](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20260427103014.png)

