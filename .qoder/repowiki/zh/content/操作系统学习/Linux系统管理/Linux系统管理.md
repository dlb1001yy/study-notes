# Linux系统管理

<cite>
**本文引用的文件**
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md)
- [Ubuntu常用命令大全.md](file://操作系统/ubuntu/Ubuntu常用命令大全.md)
- [Linux环境下的问题收录.md](file://操作系统/ubuntu/Linux环境下的问题收录.md)
- [Linux安装filebrowser.md](file://操作系统/ubuntu/Linux安装filebrowser.md)
- [ubuntu22自定义安装java.md](file://操作系统/ubuntu/ubuntu22自定义安装java.md)
- [Docker常用命令讲解.md](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md)
- [使用IDEA中的SSH连接远程Linux系统服务器.md](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md)
- [18个工作中常用Shell脚本.md](file://其他语言笔记/shell/18个工作中常用Shell脚本.md)
- [README.md](file://README.md)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考量](#性能考量)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本指南聚焦于企业级Linux系统管理，围绕两大主流发行版：RHEL与Ubuntu，提供从安装、配置到日常运维的系统化知识。内容涵盖：
- RHEL 9.0的下载、虚拟机安装、系统配置（网络、用户、磁盘分区等）
- Ubuntu常用命令、软件安装、服务管理、文件系统操作
- 性能监控、安全加固、备份与恢复
- 结合Docker容器化、IDEA远程运维、Shell自动化脚本的实际案例，帮助读者掌握企业级Linux运维技能

## 项目结构
本仓库按主题分类组织，Linux系统管理相关内容集中在“操作系统”目录下，并与“工具笔记”“其他语言笔记”交叉引用，形成“命令—工具—脚本—案例”的闭环。

```mermaid
graph TB
A["项目根目录"] --> B["操作系统"]
A --> C["工具笔记"]
A --> D["其他语言笔记"]
B --> B1["rhel/Linux rhel 9.0下载及安装过程全网最详细攻略.md"]
B --> B2["ubuntu/Ubuntu常用命令大全.md"]
B --> B3["ubuntu/Linux环境下的问题收录.md"]
B --> B4["ubuntu/Linux安装filebrowser.md"]
B --> B5["ubuntu/ubuntu22自定义安装java.md"]
C --> C1["docker/docker入门到实践/Docker常用命令讲解.md"]
C --> C2["idea/使用IDEA中的SSH连接远程Linux系统服务器.md"]
D --> D1["shell/18个工作中常用Shell脚本.md"]
```

图表来源
- [README.md:142-174](file://README.md#L142-L174)
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md:1-192](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md#L1-L192)
- [Ubuntu常用命令大全.md:1-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L1-L1067)
- [Docker常用命令讲解.md:1-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L1-L425)
- [使用IDEA中的SSH连接远程Linux系统服务器.md:1-28](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md#L1-L28)
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

章节来源
- [README.md:142-174](file://README.md#L142-L174)

## 核心组件
- RHEL 9.0安装与系统配置：从虚拟机创建、ISO镜像选择、UEFI固件、网络适配器、磁盘分区到安装后配置（root密码、用户、主机名、网络与主机名、安装目的地、开始安装与重启）。
- Ubuntu常用命令与系统管理：文件/目录管理、系统信息查看、用户与组管理、服务控制、打包/解压、apt软件包管理、网络配置、进程与内存监控、数据库（MySQL）管理等。
- Docker容器化：镜像与容器生命周期管理、端口映射、数据卷挂载、日志查看、服务启停与状态检查。
- IDE远程运维：通过IDEA的SSH配置与终端，直接在IDE中执行Linux命令，提升开发与运维效率。
- Shell自动化：18个实用脚本示例，覆盖文件一致性校验、定时清空日志、网卡流量统计、Nginx 502监控、批量改名、端口扫描、iptables封禁、用户密码管理等。

章节来源
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md:7-166](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md#L7-L166)
- [Ubuntu常用命令大全.md:3-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L3-L1067)
- [Docker常用命令讲解.md:7-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L7-L425)
- [使用IDEA中的SSH连接远程Linux系统服务器.md:1-28](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md#L1-L28)
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

## 架构总览
下图展示了从安装到日常运维的关键流程与工具链：

```mermaid
graph TB
subgraph "安装阶段"
R1["RHEL ISO镜像下载"] --> R2["VM虚拟机创建与UEFI配置"]
R2 --> R3["安装介质挂载与启动"]
R3 --> R4["安装源选择与软件选择"]
R4 --> R5["网络与主机名配置"]
R5 --> R6["root密码与用户创建"]
R6 --> R7["磁盘分区与安装目的地"]
R7 --> R8["开始安装与重启"]
end
subgraph "系统配置"
U1["Ubuntu apt命令"] --> U2["服务管理与网络配置"]
U2 --> U3["用户与权限管理"]
U3 --> U4["文件系统与磁盘监控"]
end
subgraph "运维工具"
D1["Docker镜像与容器管理"] --> D2["日志与状态监控"]
I1["IDEA SSH终端"] --> I2["远程命令执行"]
S1["Shell自动化脚本"] --> S2["批量任务与安全防护"]
end
R8 --> U1
U4 --> D1
D2 --> I1
I2 --> S1
```

图表来源
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md:37-166](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md#L37-L166)
- [Ubuntu常用命令大全.md:68-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L68-L1067)
- [Docker常用命令讲解.md:7-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L7-L425)
- [使用IDEA中的SSH连接远程Linux系统服务器.md:1-28](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md#L1-L28)
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

## 详细组件分析

### RHEL 9.0安装与系统配置
- 下载与镜像：建议从可信渠道下载RHEL镜像，确保后续安装与激活流程顺畅。
- 虚拟机与固件：创建虚拟机，选择UEFI固件类型，确保镜像与固件匹配。
- 网络与主机名：配置网络适配器为桥接或主机模式，确保可访问安装源与互联网。
- 软件选择与安装：选择带GUI的服务器，便于后续图形化管理与开发环境搭建。
- 磁盘分区：合理规划根分区、swap与数据分区，支持自定义挂载点与容量。
- 安装后配置：设置root密码、创建普通用户、配置网络与主机名、完成安装并重启。

```mermaid
sequenceDiagram
participant VM as "虚拟机"
participant ISO as "RHEL ISO"
participant Installer as "安装器"
participant Sys as "系统"
VM->>ISO : 加载镜像并启动
ISO-->>Installer : 启动安装界面
Installer->>Installer : 选择安装源/软件选择/网络与主机名
Installer->>Sys : 创建root密码/用户
Installer->>Sys : 配置磁盘分区与安装目的地
Installer->>Sys : 开始安装并重启
Sys-->>Sys : 安装后配置完成
```

图表来源
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md:37-166](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md#L37-L166)

章节来源
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md:3-192](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md#L3-L192)

### Ubuntu常用命令与系统管理
- 文件/目录管理：ls、cd、mkdir、rmdir、rm、mv、find等。
- 系统信息：uname、cat /etc/issue、lshw、lscpu、free、df -h等。
- 用户与组：useradd、groupadd、passwd、usermod、userdel等。
- 服务管理：service、/etc/init.d/、update-rc.d等。
- 打包/解压：tar、gzip、bzip2等。
- apt软件包管理：apt-cache、apt-get、build-dep、clean、autoclean、autoremove等。
- 网络配置：/etc/network/interfaces、dhclient、ifconfig、route、iptables等。
- 进程与内存：ps、top、kill、lsof等。
- 数据库：MySQL数据目录、mysqldump、mysqladmin等。

```mermaid
flowchart TD
Start(["开始"]) --> List["查看系统信息<br/>uname / lshw / df -h"]
List --> Users["用户与组管理<br/>useradd / groupadd / passwd"]
Users --> Services["服务管理<br/>service / init.d / update-rc.d"]
Services --> Packages["软件包管理<br/>apt-cache / apt-get"]
Packages --> Network["网络配置<br/>interfaces / dhclient / route"]
Network --> Processes["进程与内存监控<br/>ps / top / kill"]
Processes --> DB["数据库操作<br/>mysqldump / mysqladmin"]
DB --> End(["结束"])
```

图表来源
- [Ubuntu常用命令大全.md:3-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L3-L1067)

章节来源
- [Ubuntu常用命令大全.md:3-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L3-L1067)

### Docker容器化管理
- 镜像与容器：查看镜像、搜索镜像、拉取镜像、删除镜像、inspect元信息。
- 容器生命周期：run（交互/守护）、ps（运行/全部）、start/stop/restart/kill、rm（删除）、logs（日志）。
- 数据卷与端口：-v挂载、-p映射、exec进入容器、cp拷贝文件。
- 常用命令：systemctl管理Docker服务、docker info/version/help等。

```mermaid
classDiagram
class DockerCLI {
+images()
+search(term)
+pull(image)
+rmi(image)
+inspect(object)
+run(options,image)
+ps(options)
+start/stop/restart/kill(id)
+rm(id)
+exec(id,cmd)
+logs(id)
}
class Systemd {
+start/stop/restart(name)
+status(name)
+enable(name)
}
DockerCLI --> Systemd : "systemctl管理服务"
```

图表来源
- [Docker常用命令讲解.md:7-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L7-L425)

章节来源
- [Docker常用命令讲解.md:7-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L7-L425)

### IDE远程运维（IDEA SSH）
- 在IDEA中配置SSH连接，设置用户名与密码，选择默认打开连接，通过Terminal面板执行Linux命令，提升开发与运维效率。

```mermaid
sequenceDiagram
participant Dev as "开发者"
participant IDEA as "IDEA"
participant SSH as "SSH配置"
participant Term as "SSH终端"
participant Linux as "Linux服务器"
Dev->>IDEA : 打开Settings
IDEA->>SSH : 创建Linux服务器连接
Dev->>IDEA : 选择Tools -> Start SSH Session
IDEA->>Term : 打开默认连接
Term->>Linux : 执行命令
Linux-->>Term : 返回结果
Term-->>Dev : 显示输出
```

图表来源
- [使用IDEA中的SSH连接远程Linux系统服务器.md:1-28](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md#L1-L28)

章节来源
- [使用IDEA中的SSH连接远程Linux系统服务器.md:1-28](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md#L1-L28)

### Shell自动化脚本
- 文件一致性校验、定时清空日志与统计大小、网卡流量统计、Nginx 502监控、批量改名、端口扫描、iptables封禁、用户密码管理等。

```mermaid
flowchart TD
A["脚本入口"] --> B{"任务类型"}
B --> |文件一致性| C["生成MD5并对比"]
B --> |定时清空| D["按小时清空日志/统计大小"]
B --> |流量统计| E["sar采集并格式化输出"]
B --> |Nginx监控| F["tail + grep + 重启服务"]
B --> |批量改名| G["for循环 + rename/mv"]
B --> |端口扫描| H["/dev/tcp探测"]
B --> |iptables封禁| I["统计异常IP并封禁"]
B --> |批量改密| J["expect + passwd --stdin"]
C --> K["输出结果/记录日志"]
D --> K
E --> K
F --> K
G --> K
H --> K
I --> K
J --> K
```

图表来源
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

章节来源
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

## 依赖分析
- 安装与配置依赖：RHEL安装依赖虚拟机平台（VMware等）、UEFI固件、ISO镜像与网络可达性；Ubuntu依赖apt源与网络配置。
- 运维工具依赖：Docker依赖systemd服务；IDEA依赖SSH配置；Shell脚本依赖系统命令（awk/sed/grep/sar/expect等）。
- 脚本与工具的耦合：Shell脚本与Docker命令、IDEA终端命令相互配合，形成“脚本—容器—远程终端”的协同运维链路。

```mermaid
graph LR
R["RHEL安装"] --> U["Ubuntu命令"]
U --> D["Docker命令"]
U --> S["Shell脚本"]
D --> I["IDEA SSH终端"]
S --> I
S --> D
```

图表来源
- [Linux rhel 9.0下载及安装过程（全网最详细攻略）.md:37-166](file://操作系统/rhel/Linux rhel 9.0下载及安装过程（全网最详细攻略）.md#L37-L166)
- [Ubuntu常用命令大全.md:68-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L68-L1067)
- [Docker常用命令讲解.md:7-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L7-L425)
- [使用IDEA中的SSH连接远程Linux系统服务器.md:1-28](file://工具笔记/idea/使用IDEA中的SSH连接远程Linux系统服务器.md#L1-L28)
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

章节来源
- [Ubuntu常用命令大全.md:68-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L68-L1067)
- [Docker常用命令讲解.md:7-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L7-L425)
- [18个工作中常用Shell脚本.md:1-757](file://其他语言笔记/shell/18个工作中常用Shell脚本.md#L1-L757)

## 性能考量
- 系统监控：定期使用df -h、free -m、top、sar等命令观察磁盘、内存与CPU使用趋势，及时发现异常。
- 网络与I/O：通过sar、iftop、iostat等工具监控带宽与磁盘I/O，识别瓶颈。
- 容器资源：使用docker stats、inspect查看容器资源占用，必要时调整镜像与数据卷策略。
- 日志轮转：通过定时脚本清空日志或按大小切割，避免磁盘被占满。
- 端口与连接：iptables封禁异常IP，减少无效连接对系统资源的消耗。

## 故障排查指南
- 脚本执行报错：在Linux下运行bash脚本出现“/usr/bin/env bash\r: 没有那个文件或目录”等错误，通常因文件格式问题导致，使用vim设置文件格式为unix并保存即可解决。
- 安装源与网络：Ubuntu apt源失效或网络不通时，更新源列表并执行apt-get update/upgrade；RHEL安装源与网络配置需确保镜像与固件匹配。
- 服务启停：使用service或/etc/init.d控制服务；Docker服务使用systemctl管理；容器日志使用docker logs查看。
- 进程与内存：使用ps、top、kill、lsof定位异常进程；通过free、df -h检查内存与磁盘使用。

章节来源
- [Linux环境下的问题收录.md:1-14](file://操作系统/ubuntu/Linux环境下的问题收录.md#L1-L14)
- [Ubuntu常用命令大全.md:68-1067](file://操作系统/ubuntu/Ubuntu常用命令大全.md#L68-L1067)
- [Docker常用命令讲解.md:25-425](file://工具笔记/docker/docker入门到实践/Docker常用命令讲解.md#L25-L425)

## 结论
本指南通过RHEL与Ubuntu两大发行版的安装与日常管理，结合Docker容器化、IDEA远程运维与Shell自动化脚本，构建了从安装到运维的完整知识体系。建议在生产环境中遵循最小权限原则、定期备份、完善监控与告警，并通过脚本与容器化提升运维效率与稳定性。

## 附录
- 实用命令速查：Ubuntu常用命令、Docker命令、IDEA SSH配置、Shell脚本示例均可在对应文件中查阅。
- 安装与配置最佳实践：RHEL安装时优先选择UEFI固件、合理规划磁盘分区；Ubuntu安装后及时更新源与软件包，配置网络与防火墙。