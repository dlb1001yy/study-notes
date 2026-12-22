# 在docker上部署自己的drawio

## 1）介绍Drawio.io

**GitHub：https://github.com/jgraph/drawio**

> `Draw.io`是一款开源的绘制流程图的工具，拥有大量免费素材和模板。程序本身支持中文在内的多国语言，创建的文档可以导出到多种网盘或本地。无论是创建流程图、组织结构图、网络拓扑图还是其他类型的图表，Draw.io 基本都能满足你对图形展示的多样需求。

![在这里插入图片描述](../../../Typora-Images/external/5da235bed865b3e1.png)

## 2）功能特性

- **支持多种类型的图表和图形**： Drawio 支持多种类型的图表和图形，包括流程图、网络拓扑图、组织结构图、UML 和 ER 图等。这使得 Drawio 能够满足不同用户的不同需求。
- **易于使用的用户界面**： Drawio 采用了简洁易懂的用户界面，即使是新手也能快速上手。
- **可导出多个文件格式**： Drawio 可以导出多种文件格式，包括 PDF、PNG、SVG、JPG等。这使得用户可以方便地分享和保存图表。
- **可与云存储服务集成**： Drawio 可与 Google Drive 和 OneDrive 等云存储服务集成。这使得用户可以方便地在云端存储和访问图表。
- **多平台客户端支持**： 如果觉得使用 Web 版不方便，Draw.io 也提供了多平台的离线桌面版可供下载。

## 3）在线体验

**Demo：https://app.diagrams.net/**

![在这里插入图片描述](../../../Typora-Images/external/7cec608710ab68f4.png)

![在这里插入图片描述](../../../Typora-Images/external/f0efecfff5fcacc2.png)

![在这里插入图片描述](../../../Typora-Images/external/2bafda940dca1045.png)

## 4）在线部署

### 4.1）部署 Draw.io

```
docker run -dit --name=drawio -p 8080:8080 -p 8443:8443 --restart=always jgraph/drawio
```

### 4.2）验证 Draw.io

```bash
docker ps -a
```

![在这里插入图片描述](../../../Typora-Images/external/a060b08fd2a34c18.png)

## 5）访问 Draw.io

> 使用浏览器访问 `Draw.io` 前台，http://服务器IP地址:9090

选择 **Device**

![在这里插入图片描述](../../../Typora-Images/external/e2809c88ae79d8dd.png)

可选择 **创建新的流程图**（ Create New Diagram ）
或选择 **打开现有的流程图**（ Open Existing Diagram ）

![在这里插入图片描述](../../../Typora-Images/external/5fd6027f18d1d689.png)

可选择 **流程图** 类型（ 然后选择对应模板 ）
当然，也可以直接 **基于空白页** 自行绘制流程图

![在这里插入图片描述](../../../Typora-Images/external/61bd900014741345.png)

**效果展示**

![在这里插入图片描述](../../../Typora-Images/external/1d707b4cac82d7f7.png)

![在这里插入图片描述](../../../Typora-Images/external/b7bd46172d85c6d8.png)

![在这里插入图片描述](../../../Typora-Images/external/2f074843d77e4e55.png)
![在这里插入图片描述](../../../Typora-Images/external/529368c0a80ad679.png)

## 6）总结

> `Drawio` 是一款功能丰富的在线绘图工具，提供流程图、组织结构图等多种类型的图表。用户可以轻松拖放元素，实时编辑并与团队共享。支持多种文件格式导入导出，无需安装即可使用，适用于个人和团队快速创建各种图表。