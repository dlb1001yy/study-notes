# 在docker上部署自己的drawio

## 1）介绍Drawio.io

**GitHub：https://github.com/jgraph/drawio**

> `Draw.io`是一款开源的绘制流程图的工具，拥有大量免费素材和模板。程序本身支持中文在内的多国语言，创建的文档可以导出到多种网盘或本地。无论是创建流程图、组织结构图、网络拓扑图还是其他类型的图表，Draw.io 基本都能满足你对图形展示的多样需求。

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/37af70e5320444c0b7f915aaefef848a.png)

## 2）功能特性

- **支持多种类型的图表和图形**： Drawio 支持多种类型的图表和图形，包括流程图、网络拓扑图、组织结构图、UML 和 ER 图等。这使得 Drawio 能够满足不同用户的不同需求。
- **易于使用的用户界面**： Drawio 采用了简洁易懂的用户界面，即使是新手也能快速上手。
- **可导出多个文件格式**： Drawio 可以导出多种文件格式，包括 PDF、PNG、SVG、JPG等。这使得用户可以方便地分享和保存图表。
- **可与云存储服务集成**： Drawio 可与 Google Drive 和 OneDrive 等云存储服务集成。这使得用户可以方便地在云端存储和访问图表。
- **多平台客户端支持**： 如果觉得使用 Web 版不方便，Draw.io 也提供了多平台的离线桌面版可供下载。

## 3）在线体验

**Demo：https://app.diagrams.net/**

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/a429b89bdcbc75f316b59245b64c4968.png)

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/50ffcbb10be79cbcabfa4a6f90dc727d.png)

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/d340f3ab067e3a4a8857fa87d7fe5f87.png)

## 4）在线部署

### 4.1）部署 Draw.io

```
docker run -dit --name=drawio -p 8080:8080 -p 8443:8443 --restart=always jgraph/drawio
```

### 4.2）验证 Draw.io

```bash
docker ps -a
```

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/c974368e3d3ddf204bea0d56c2a2406f.png)

## 5）访问 Draw.io

> 使用浏览器访问 `Draw.io` 前台，http://服务器IP地址:9090

选择 **Device**

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/67530ef499c2dc5b5dcc34982a605f97.png)

可选择 **创建新的流程图**（ Create New Diagram ）
或选择 **打开现有的流程图**（ Open Existing Diagram ）

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/f09e135db82f228a48e8298dc4efd0d6.png)

可选择 **流程图** 类型（ 然后选择对应模板 ）
当然，也可以直接 **基于空白页** 自行绘制流程图

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/975a81a822236d715ce131bd81bf5b57.png)

**效果展示**

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/68cd1ecbf3e2b1574405e27ddb597fd8.png)

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/2831ee3223df42345889c3e256c171c5.png)

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/bcdf9b3af06d92dbd5086e381bedad89.png)
![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/f000bce24ca49ccf6177bd9e2221815c.png)

## 6）总结

> `Drawio` 是一款功能丰富的在线绘图工具，提供流程图、组织结构图等多种类型的图表。用户可以轻松拖放元素，实时编辑并与团队共享。支持多种文件格式导入导出，无需安装即可使用，适用于个人和团队快速创建各种图表。