# Windows系统管理

<cite>
**本文引用的文件**
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md)
- [VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md)
- [在VMware上装完苹果系统后不能全屏怎么办.md](file://操作系统/win/在VMware上装完苹果系统后不能全屏怎么办.md)
- [Windows7安装NetFramework4.8操作指南.md](file://操作系统/win/Windows7安装NetFramework4.8操作指南.md)
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md)
- [windows查看nginx是否启动及常用命令.md](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md)
</cite>

## 目录
1. [引言](#引言)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)

## 引言
本指南面向Windows系统管理员与开发者，围绕Windows系统的安装、配置与日常运维，提供可操作的实践建议。内容覆盖：
- Windows虚拟机安装与配置：VMware Workstation使用、虚拟机网络与显示问题处理、磁盘管理等
- Windows系统关键安全功能Device Guard与Credential Guard的兼容性问题与解决方案
- Windows系统性能优化、安全设置与远程桌面配置
- 开发环境中的实际应用：远程桌面控制、系统集成等

## 项目结构
本仓库中与Windows系统管理相关的内容主要分布在“操作系统/win”和“其他语言笔记/window”等目录。本文将围绕以下主题组织内容：
- VMware虚拟机与Windows系统兼容性问题
- Windows系统安装与配置（含.NET Framework）
- 远程桌面与系统集成
- 常用服务与命令行工具

```mermaid
graph TB
A["Windows系统管理指南"] --> B["虚拟机与兼容性"]
A --> C["系统安装与配置"]
A --> D["远程桌面与集成"]
A --> E["性能与安全"]
B --> B1["VMware Workstation与Device Guard/Credential Guard"]
B --> B2["黑苹果安装与显示问题"]
C --> C1[".NET Framework 4.8在Windows 7上的安装"]
D --> D1["ToDesk远程桌面在Ubuntu上的配置"]
E --> E1["Nginx服务管理与进程检查"]
```

## 核心组件
- 虚拟机与Windows兼容性：VMware Workstation与Windows安全功能（Device Guard、Credential Guard）的冲突处理
- 黑苹果虚拟机：在VMware中安装MacOS Mojave的准备、解锁与配置要点
- 系统安装与配置：Windows 7升级到.NET Framework 4.8的前置补丁要求与安装流程
- 远程桌面与系统集成：在Linux环境中使用ToDesk进行远程控制的配置与问题修复
- 服务与命令行：Nginx服务的启动、停止、重启、重载与进程检查

章节来源
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md:1-49](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md#L1-L49)
- [VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md:1-135](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md#L1-L135)
- [在VMware上装完苹果系统后不能全屏怎么办.md:1-93](file://操作系统/win/在VMware上装完苹果系统后不能全屏怎么办.md#L1-L93)
- [Windows7安装NetFramework4.8操作指南.md:1-66](file://操作系统/win/Windows7安装NetFramework4.8操作指南.md#L1-L66)
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md:1-123](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md#L1-L123)
- [windows查看nginx是否启动及常用命令.md:1-47](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md#L1-L47)

## 架构总览
下图展示了Windows系统管理的关键流程与组件交互，包括虚拟机安装、安全功能兼容性处理、远程桌面配置与服务管理。

```mermaid
graph TB
subgraph "虚拟机与系统"
VM["VMware Workstation"]
WIN["Windows主机"]
MAC["黑苹果虚拟机(MacOS)"]
end
subgraph "安全与兼容性"
DG["Device Guard"]
CG["Credential Guard"]
HV["Hyper-V"]
end
subgraph "远程桌面与集成"
TDS["ToDesk客户端(Linux)"]
REM["远程Windows系统"]
end
subgraph "服务与工具"
NGINX["Nginx服务"]
CMD["命令行工具"]
end
VM --> WIN
WIN --> DG
WIN --> CG
WIN --> HV
VM --> MAC
TDS --> REM
CMD --> NGINX
```

图表来源
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md:8-47](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md#L8-L47)
- [VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md:51-135](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md#L51-L135)
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md:1-123](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md#L1-L123)
- [windows查看nginx是否启动及常用命令.md:3-31](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md#L3-L31)

## 详细组件分析

### 组件A：VMware Workstation与Windows安全功能兼容性
- 冲突原因：Device Guard、Credential Guard与Workstation不兼容；Windows Hyper-V也会导致冲突
- 解决方案：通过组策略禁用基于虚拟化的安全设置；禁用HV主机服务；关闭Windows Hyper-V功能；使用命令行关闭hypervisor启动
- 适用场景：在Windows主机上运行VMware Workstation并安装需要虚拟化支持的操作系统（如黑苹果）

```mermaid
flowchart TD
Start(["开始"]) --> Check["检查冲突原因<br/>Device Guard/Credential Guard/Hyper-V"]
Check --> DisableBHV["禁用基于虚拟化的安全设置"]
Check --> StopSvc["停止HV主机服务"]
Check --> DisableWHV["关闭Windows Hyper-V功能"]
Check --> CmdOff["命令行关闭hypervisor启动"]
DisableBHV --> Reboot["重启系统"]
StopSvc --> Reboot
DisableWHV --> CmdOff
CmdOff --> Reboot
Reboot --> End(["完成"])
```

图表来源
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md:8-47](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md#L8-L47)

章节来源
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md:1-49](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md#L1-L49)

### 组件B：黑苹果虚拟机安装与显示问题
- 安装准备：解锁VMware以支持MacOS镜像；准备ISO/CDF镜像与必要工具
- 安装流程：解锁VMware、新建虚拟机、选择镜像、添加smc.version参数、分区与安装
- 显示问题：无法全屏时，使用darwin.iso引导安装VMware Tools或通过命令行修改启动参数

```mermaid
sequenceDiagram
participant U as "用户"
participant V as "VMware Workstation"
participant W as "Windows主机"
participant M as "黑苹果虚拟机"
U->>W : 准备解锁工具与镜像
W->>V : 运行解锁脚本
U->>V : 新建虚拟机并导入镜像
V->>M : 启动安装
M->>U : 进入语言选择与安装界面
U->>M : 使用磁盘工具分区
M->>U : 安装完成并进入系统
U->>M : 若无法全屏，使用darwin.iso引导安装VMware Tools
M-->>U : 显示恢复正常
```

图表来源
- [VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md:51-135](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md#L51-L135)
- [在VMware上装完苹果系统后不能全屏怎么办.md:9-84](file://操作系统/win/在VMware上装完苹果系统后不能全屏怎么办.md#L9-L84)

章节来源
- [VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md:1-135](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md#L1-L135)
- [在VMware上装完苹果系统后不能全屏怎么办.md:1-93](file://操作系统/win/在VMware上装完苹果系统后不能全屏怎么办.md#L1-L93)

### 组件C：Windows 7安装.NET Framework 4.8
- 前置要求：必须先安装Windows 7 SP1补丁；随后安装服务堆栈更新与便利性更新汇总
- 安装顺序：先安装SP1补丁，再安装服务堆栈更新与便利性更新，最后安装.NET Framework 4.8
- 常见问题：系统版本不受支持、证书链问题、特定客户端无法启动等

```mermaid
flowchart TD
S(["开始"]) --> SP1["安装Windows 7 SP1补丁"]
SP1 --> SSU["安装服务堆栈更新与便利性更新汇总"]
SSU --> NET48["安装.NET Framework 4.8"]
NET48 --> Verify["验证安装结果"]
Verify --> Fix1{"问题：不受支持？"}
Verify --> Fix2{"问题：证书链错误？"}
Verify --> Fix3{"问题：客户端无法启动？"}
Fix1 --> SP1
Fix2 --> SSU
Fix3 --> Verify
```

图表来源
- [Windows7安装NetFramework4.8操作指南.md:7-66](file://操作系统/win/Windows7安装NetFramework4.8操作指南.md#L7-L66)

章节来源
- [Windows7安装NetFramework4.8操作指南.md:1-66](file://操作系统/win/Windows7安装NetFramework4.8操作指南.md#L1-L66)

### 组件D：远程桌面与系统集成（ToDesk）
- 安装与问题：Ubuntu环境下ToDesk高版本可能出现界面无显示，建议使用低版本；安装后仍需配置窗口系统
- 窗口系统：ToDesk仅支持X11协议，需将GDM配置从Wayland切换到X11
- 验证与配置：重启系统后验证窗口系统切换；查看配置文件中的设备ID与密码字段

```mermaid
flowchart TD
A1["安装ToDesk低版本"] --> A2["修改GDM配置关闭Wayland启用X11"]
A2 --> A3["重启系统验证"]
A3 --> A4["查看配置文件与密码"]
```

图表来源
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md:10-87](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md#L10-L87)

章节来源
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md:1-123](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md#L1-L123)

### 组件E：服务与命令行工具（Nginx）
- 常用命令：启动、快速停止、正常停止、重启、重新加载配置、查看进程、查看版本
- 进程检查：通过任务列表过滤nginx进程，确认服务状态

```mermaid
flowchart TD
N1["启动Nginx"] --> N2["停止/退出/重启/重载"]
N2 --> N3["查看进程是否存在"]
N3 --> N4["查看版本信息"]
```

图表来源
- [windows查看nginx是否启动及常用命令.md:3-45](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md#L3-L45)

章节来源
- [windows查看nginx是否启动及常用命令.md:1-47](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md#L1-L47)

## 依赖分析
- 组件耦合关系
  - VMware Workstation与Windows安全功能存在直接冲突，需通过组策略与服务管理解除
  - 黑苹果虚拟机安装依赖VMware解锁工具与镜像资源
  - ToDesk远程桌面依赖窗口系统协议（X11/Wayland）配置
  - Nginx服务管理依赖命令行工具与进程检查

```mermaid
graph LR
DG["Device Guard"] --> VM["VMware Workstation"]
CG["Credential Guard"] --> VM
HV["Hyper-V"] --> VM
UN["VMware解锁工具"] --> VM
VM --> MAC["黑苹果虚拟机"]
GDM["GDM配置"] --> TDS["ToDesk"]
CMD["命令行工具"] --> NGINX["Nginx服务"]
```

图表来源
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md:8-47](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md#L8-L47)
- [VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md:51-78](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md#L51-L78)
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md:65-87](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md#L65-L87)
- [windows查看nginx是否启动及常用命令.md:33-45](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md#L33-L45)

## 性能考虑
- 虚拟机性能：合理分配CPU与内存资源，启用必要的虚拟化功能；避免与Windows安全功能冲突
- 显示性能：在黑苹果虚拟机中安装VMware Tools，确保分辨率与刷新率设置正确
- 服务性能：定期检查Nginx进程状态，确保服务稳定运行；在高负载场景下优化配置与资源

## 故障排除指南
- VMware与Windows安全功能冲突
  - 禁用基于虚拟化的安全设置、停止HV主机服务、关闭Hyper-V、使用命令行关闭hypervisor启动
- 黑苹果虚拟机无法全屏
  - 使用darwin.iso引导安装VMware Tools；或通过命令行修改启动参数
- Windows 7安装.NET Framework 4.8失败
  - 确保已安装SP1补丁与服务堆栈更新；处理证书链问题；调整客户端兼容性设置
- Ubuntu ToDesk远程桌面无界面
  - 使用低版本ToDesk；将GDM从Wayland切换到X11；重启系统验证
- Nginx服务异常
  - 使用命令行停止/退出/重启/重载；通过任务列表检查进程；查看版本信息

章节来源
- [VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md:8-47](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md#L8-L47)
- [在VMware上装完苹果系统后不能全屏怎么办.md:9-84](file://操作系统/win/在VMware上装完苹果系统后不能全屏怎么办.md#L9-L84)
- [Windows7安装NetFramework4.8操作指南.md:44-66](file://操作系统/win/Windows7安装NetFramework4.8操作指南.md#L44-L66)
- [Ubuntu22安装ToDesk解决远程桌面控制问题.md:10-87](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md#L10-L87)
- [windows查看nginx是否启动及常用命令.md:3-45](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md#L3-L45)

## 结论
本指南围绕Windows系统管理的关键环节，提供了从虚拟机安装与兼容性处理、系统安装与配置、远程桌面与集成到服务管理的实用建议。遵循本文的流程与最佳实践，可有效提升Windows系统的稳定性与可用性，并为开发与运维场景提供可靠支撑。

## 附录
- 相关文件索引
  - VMware Workstation与Device Guard/Credential Guard兼容性：[VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md](file://操作系统/win/VMware Workstation 与 Device_Credential Guard 不兼容.在禁用 Device_Credenti.md)
  - 黑苹果虚拟机安装与显示问题：[VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md](file://操作系统/win/VMware虚拟机安装黑苹果MacOS Mojave系统详细教程.md)、[在VMware上装完苹果系统后不能全屏怎么办.md](file://操作系统/win/在VMware上装完苹果系统后不能全屏怎么办.md)
  - Windows 7安装.NET Framework 4.8：[Windows7安装NetFramework4.8操作指南.md](file://操作系统/win/Windows7安装NetFramework4.8操作指南.md)
  - Ubuntu ToDesk远程桌面：[Ubuntu22安装ToDesk解决远程桌面控制问题.md](file://操作系统/ubuntu/Ubuntu22安装ToDesk解决远程桌面控制问题.md)
  - Nginx服务管理：[windows查看nginx是否启动及常用命令.md](file://其他语言笔记/window/windows查看nginx是否启动及常用命令.md)