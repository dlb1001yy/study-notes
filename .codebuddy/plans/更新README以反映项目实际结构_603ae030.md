---
name: 更新README以反映项目实际结构
overview: 修订 README.md，使其准确反映 study-notes 项目的实际目录结构和内容（重点是补充缺失的「项目需求」目录、更新 AI学习 与后端笔记子目录、说明 Generate-Sidebar.ps1 脚本和封面功能），移除过时描述，保持与代码库一致。
todos:
  - id: audit-structure
    content: 核对实际目录与文件，列出 README 需修正的不一致清单
    status: completed
  - id: rewrite-classification
    content: 重写笔记分类章节，补全项目需求与新增子目录
    status: completed
    dependencies:
      - audit-structure
  - id: update-structure-block
    content: 修正项目结构代码块，补齐项目需求与功能文件
    status: completed
    dependencies:
      - audit-structure
  - id: add-tooling-sections
    content: 新增脚本工具、安装增强、贡献指南与依赖说明章节
    status: completed
    dependencies:
      - audit-structure
  - id: verify-readme
    content: 通读 README 校验与实际结构一致且无遗漏
    status: completed
    dependencies:
      - rewrite-classification
      - update-structure-block
      - add-tooling-sections
---

## 用户需求
分析当前目录的完整内容与结构，识别自上次提交以来的文件/目录变更，并据此更新 README.md，使其准确反映项目当前状态。

## 产品概述
本项目是一个基于 Docsify 构建的在线学习笔记文档系统，内容覆盖后端、前端、AI、其他语言、工具、网络安全、操作系统、面试、项目等多个分类。当前 git 工作树干净（无未提交变更），真正需要修正的是 README.md 与实际文件/目录结构之间的不一致。

## 核心功能（README 更新要点）
- 修正「项目结构」代码块：补全缺失的 `项目需求/` 目录，以及根级功能性文件 `Generate-Sidebar.ps1`、`_coverpage.md`、`LICENSE`。
- 完善「笔记分类」章节：新增「项目需求」分类并列出 9 篇文档；补充后端笔记新增子目录（nio、即时通信、springboot3整合redis、代码与业务场景等）；更新 AI学习 分类，体现新增的 easy-vibe、vibe-coding 子体系。
- 新增「脚本工具」章节：说明 `Generate-Sidebar.ps1` 自动生成侧边栏的用法与排除规则。
- 新增「安装与本地预览」增强说明：明确 Docsify 依赖、封面页、插件能力，补充 `_coverpage.md` 描述。
- 新增「贡献指南」与「目录约定/依赖说明」章节：说明如何新增笔记、运行侧边栏生成脚本、封面与搜索配置。
- 移除过时/不准确内容，确保描述与实际目录一一对应。

## 技术栈
- 文档框架：Docsify（纯前端，`index.html` 配置 + `_sidebar.md` + `_coverpage.md`）
- 脚本语言：Windows PowerShell 5.x（`Generate-Sidebar.ps1`）
- 无构建步骤、无后端、无 npm 运行时依赖（仅 `docsify-cli` 用于本地预览）

## 实现方法
采用「读取实际结构 → 重写 README 相关章节」的策略。以 `list_dir`、`_sidebar.md`、`Generate-Sidebar.ps1`、`index.html`、`_coverpage.md` 作为唯一事实来源，重新生成 README，确保每一处目录/文件描述都能在仓库中验证，避免凭记忆编造。

关键决策：
1. 以 `_sidebar.md` 自动生成的菜单作为分类与文件存在的权威证据，反向校验 README 的「笔记分类」与「项目结构」。
2. 保留 Docsify 既有配置描述（搜索 depth=6、回到顶部、编辑本页、zoom-image、封面页），不改动 index.html 行为，仅同步说明。
3. 对空目录（面试积累、生活积累、学习计划、英语学习）保留分类标题但标注「待补充」，避免误导。
4. 性能与可靠性：README 为静态文档，无运行时开销；变更仅为文本编辑，不影响 Docsify 渲染与现有脚本。

## 实现注意事项
- 不改动 `index.html`、`_sidebar.md`、`Generate-Sidebar.ps1` 等任何其他文件，控制变更范围为单一 README.md，避免回归。
- 所有目录/文件名称使用中文原样，与仓库实际命名一致；路径分隔使用 `/`。
- 仓库地址使用 `https://gitee.com/dlbyy/study-notes.git`（来自 index.html 配置），保持一致。
- 章节顺序建议：简介 → 笔记分类 → 在线文档/安装预览 → 脚本工具 → 项目结构 → 目录约定与依赖 → 贡献指南。

## 架构设计
单一静态文档更新，无架构图必要。数据流：实际目录结构 → 校验 README 描述 → 文本修正 → 人工/预览核对。

## 目录结构
```
d:/学习资料/study-notes/
└── README.md   # [MODIFY] 唯一修改文件。依据实际目录与文件重写项目结构图、笔记分类、新增脚本工具/安装增强/贡献指南/依赖说明章节，移除过时内容，确保与实际结构一致。
```
