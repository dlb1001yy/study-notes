# 📚 我的学习笔记

> 系统性整理技术知识，持续学习与沉淀

## 📖 简介

随着工作年限的增长，很多东西都是学了、看了、忘了。没有系统整理过，导致每次使用都要现查，浪费很多时间和精力。

因此萌生了一个想法：把平时看到的、学到的都记录下来，平时没事的时候拿出来复习复习。这些笔记基本上都是摘抄网上的内容，有错误的地方希望大家多担待。

**⚠️ 声明：内容仅供学习参考，不做任何商业用途！禁止任何商业用途！！！**

---

## 🗂️ 笔记分类

### 🔥 后端技术

| 分类 | 内容 |
|------|------|
| **Java 基础** | Java8+ 新特性、JVM 与性能优化、动态代理、基础语法等 |
| **Spring 生态** | Spring、SpringBoot、SpringCloud 整合与实践 |
| **MyBatis** | MyBatis/MyBatis-Plus 使用技巧、批量插入优化等 |
| **MySQL** | 查询优化、递归查询、连接数调查、表设计 18 条军规等 |
| **Redis** | Redis 高可用、SpringBoot3 整合、知识点脑图 |
| **Kafka** | 消息队列知识点脑图 |
| **多线程** | 并发编程相关笔记 |
| **设计模式** | 常用设计模式总结与实践 |
| **数据结构** | 数据结构基础知识 |
| **代码实战** | 业务场景代码、代码习惯积累、问题记录 |

### 🌐 前端技术

| 分类 | 内容 |
|------|------|
| **JavaScript** | ES6+、数组、字符串、定时器、EventSource、jQuery 等 |
| **前端框架** | Vue、React 中文文档与学习 |
| **前端工具** | GitBook 使用与部署 |

### 🤖 AI 学习

- DeepSeek 从入门到精通（清华大学版）
- Spring 宣布接入 DeepSeek
- Ollama 使用 GPU 并提高使用率
- Python Deoldify 黑白照着色工具
- DeepSeek 平替网址合集

### 🛠️ 开发工具

| 工具 | 内容 |
|------|------|
| **版本控制** | Git 常用命令、问题收集 |
| **构建工具** | Maven 配置与使用 |
| **容器化** | Docker 学习笔记 |
| **服务器** | Nginx 配置与命令 |
| **IDE** | IDEA 使用技巧、HBuilderX |
| **其他** | Vmware、NVM、Typora、Axure、SolidWorks 等 |

### 📡 其他语言

- **HarmonyOS**：ArkTS、鸿蒙应用开发、配置文件详解
- **Python**：pip 常用命令、Excel 操作、Tkinter 应用
- **Shell**：18 个工作中常用 Shell 脚本
- **RADIUS**：RADIUS 协议学习指南
- **Windows**：Nginx 查看与常用命令

### 🔒 网络安全

- RADIUS 协议 RFC 文档
- SNMP4J 学习
- 交换机相关笔记

### 💻 操作系统

- **RHEL**：Linux RHEL 9.0 下载及安装
- **Ubuntu**：Ubuntu 使用笔记
- **Windows**：Windows 系统相关技巧

### 📝 面试积累

- 2025 最新 Java 面试八股文题库
- JAVA 8 年工作经验复习指南
- Java 面试问题知识点总结
- 常见面试题集锦
- 项目系统设计模板
- 复习计划制定

### 🎯 项目笔记

- **DHCP 项目**：DHCP 相关开发笔记
- **Blog 项目**：博客系统开发记录

### 📚 学习收集

- 在线工具推荐
- 学习网站导航
- 开源项目收集
- 网络安全资源
- 能力提升方法

### 🎓 学习计划

- Java 开发者 AI 转型指南

### 🇬🇧 英语学习

- QT 学习笔记
- 英语基础学习
- 文档语句语法深度学习

### 🏠 生活积累

- 买房相关
- 家电选购
- 语言表达训练

---

## 🚀 在线文档

本项目使用 [Docsify](https://docsify.js.org/) 构建在线文档系统，支持：

- ✅ 全文搜索（支持 6 级标题深度）
- ✅ 侧边栏导航
- ✅ 代码高亮（Java 等语言）
- ✅ 响应式设计

### 本地预览

```bash
# 安装 docsify-cli
npm i docsify-cli -g

# 启动本地服务
docsify serve .
```

然后访问：`http://localhost:3000`

---

## 📊 项目结构

```
study-notes/
├── AI学习/              # AI 相关学习
├── 后端笔记/            # Java 后端技术栈
│   ├── java基础/
│   ├── spring/
│   ├── springboot/
│   ├── springcloud/
│   ├── mysql/
│   ├── redis/
│   ├── kafka/
│   ├── MyBatis/
│   ├── 多线程/
│   ├── 设计模式/
│   └── ...
├── 前端笔记/            # 前端技术
├── 工具笔记/            # 开发工具使用
├── 其他语言笔记/        # Python、HarmonyOS 等
├── 网络安全/            # 安全相关
├── 操作系统/            # Linux、Windows
├── 面试积累/            # 面试准备
├── 项目笔记/            # 实战项目
├── 学习收集/            # 资源收集
├── 学习计划/            # 学习规划
├── 英语学习/            # 英语学习
├── 生活积累/            # 生活相关
├── Typora-Images/       # 图片资源
├── README.md            # 项目说明
├── _sidebar.md          # 侧边栏配置
└── index.html           # Docsify 入口
```

---

<p align="center">
  <em>持续学习，持续成长 💪</em>
</p>
