# StirlingPDF的安装和使用

## 前言

PDF (便携式文档格式) 目前已经成为了文档交换和存储的标准。然而，找到一个功能全面、安全可靠、且完全本地化的 PDF 处理工具并不容易。

很多在线 PDF 工具存在隐私和安全风险，而桌面软件往往价格昂贵或功能有限。盗版和破解风险更大。

那么，有没有一种解决方案能够兼顾功能强大、安全可靠和经济实惠呢？

![图片](https://mmbiz.qpic.cn/sz_mmbiz_jpg/WqeajEMWSazYyAsrok1s2AnF497kN6OZZ7TH5dMKh2hWRRG8D0iaE9b9P3SulexxrRzYaSbbdOk4kJu2PSxnX1Q/640?wx_fmt=other&from=appmsg&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

有的！今天给大家推荐一款强大的、基于 Web 的开源 PDF 处理工具`Stirling-PDF`。

## 简介

`Stirling-PDF`，全面、易用的PDF处理工具，满足用户对 PDF 文件操作的各种需求。以其强大的功能和用户友好的界面。

![图片](https://mmbiz.qpic.cn/sz_mmbiz_jpg/WqeajEMWSazYyAsrok1s2AnF497kN6OZrdjgNo0L79iadGjssQxWJRdCFFDeBD03N92j9Dy8Ll1ialgqhyxOiaRNQ/640?wx_fmt=jpeg&from=appmsg&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

在 GitHub 上赢得了众多开发者们的青睐，目前已经获得了 30k 的 Star 。

`Stirling-PDF`不仅支持 PDF 文件的分割、合并、转换、重新组织、添加图像、旋转、压缩等多种操作，而且完全在本地运行，确保了数据的安全性和隐私性。

## 安装部署

`Stirling-PDF` 的安装和使用相对来说比较简单，使用 Docker 就可以直接安装，但是环境变量和配置文件有点多，看着有点头晕。

此处使用的镜像是作者提供好的。如果大家需要最新代码镜像的话，可以根据作者在项目中给我们提供好的Dockerfile文件自行构建。

首先，我们要创建docker-compose.yml文件

```
version: '3.3'
services:
  stirling-pdf:
    image: frooodle/s-pdf:latest
    ports:
      - 8070:8080
    volumes:
      - ./trainingData:/usr/share/tesseract-ocr/4.00/tessdata
      #Required for extra OCR languages
      - ./extraConfigs:/configs
      - ./customFiles:/customFiles/
    environment:
      - DOCKER_ENABLE_SECURITY=false
```

创建好之后我们只需要在docker-compose.yml的同级目录下执行如下启动命令

```
docker-compose up -d
```

启动之后查看日志

```
docker-compose logs -f
```

![图片](https://mmbiz.qpic.cn/sz_mmbiz_jpg/WqeajEMWSazYyAsrok1s2AnF497kN6OZrBGL8Y3Cxr7BOfNojkx8etQibzKsk4dpOImpbvg7Ia2EZ0hdkaWM9gg/640?wx_fmt=other&from=appmsg&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

如此我们的项目则启动成功了。然后就可以访问了。

## Stirling-PDF的功能

Stirling-PDF 提供了丰富多样的 PDF 处理功能，可以满足从个人用户到专业人士的各种需求。

![图片](https://mmbiz.qpic.cn/sz_mmbiz_jpg/ePw3ZeGRruystGIicShhxGzuCkGVkEUiaNLlpdmVOd5CuZDHKCRHTZXhe0EBJmfiaiclcX8icsmGo4mvnJiaSIIlZqbg/640?wx_fmt=other&from=appmsg&wxfrom=5&wx_lazy=1&wx_co=1&tp=webp)



我们可以修改语言为简体中文，这样方便我们使用。



![图片](https://mmbiz.qpic.cn/sz_mmbiz_jpg/WqeajEMWSazYyAsrok1s2AnF497kN6OZXnFXWGqf6zN3ZQS88LtFROCLtpooMU9LY8qDnMECicq36Xw2u40vicEA/640?wx_fmt=other&from=appmsg&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

核心功能如下：

**页面操作**：包括PDF查看、编辑、合并、分割、旋转、删除页面等。

**转换操作**：支持PDF与多种格式之间的转换，如图像、Word、PPT等。

**安全与权限**：提供密码添加、PDF权限设置、水印添加、PDF签名等功能。

**其他高级操作**：包括PDF修复、空白页检测、PDF压缩、OCR处理等。

全部功能远不止这些。Stirling-PDF涵盖了日常工作和专业需求中的绝大多数 PDF 处理场景！反正就是强~

## 其他

Stirling-PDF 还有如下这些特点。

**自定义：**提供了多种自定义选项，你可以根据自己的需求进行调整。当然，前提是你能看得懂那些环境变量和配置文件，如果没看懂，还是建议不要乱改。

**安全性**：Stirling-PDF 不进行任何外发调用，所有文件操作都在本地完成，确保了用户数据的安全性。

**功能丰富**：支持 PDF 的页面操作、转换操作、安全与权限设置以及其他多种操作，几乎涵盖了用户对 PDF 处理的所有需求。

**技术栈**：使用Spring Boot + Thymeleaf、PDFBox、LibreOffice、OcrMyPdf等技术构建，保证了应用的性能和稳定性。

## 小结

Stirling-PDF 是一个功能全面、操作简便、安全性高的 PDF 处理工具。无论您是需要进行日常的 PDF 编辑，还是需要进行专业的 PDF 转换和处理，Stirling-PDF 都能满足您的需求。

你可以在 GitHub 上搜索 Stirling-PDF 项目来访问该开源项目的主页。

> github地址：
> https://github.com/Frooodle/Stirling-PDF