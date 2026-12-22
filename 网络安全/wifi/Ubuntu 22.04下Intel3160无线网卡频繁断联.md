# Ubuntu 22.04 下 Intel 3160 无线网卡频繁断连、NetworkManager 崩溃无法启动排查全记录

把老旧笔记本（如微星 MSI GE60 系列）升级到 **Ubuntu 22.04** 桌面版之后，你可能会撞上一个相当头疼的问题：**Wi-Fi 开机时能正常连接，但运行几天后、或系统休眠唤醒之后，网络会毫无征兆地彻底断开，甚至在右上角的网络图标里直接消失。**

本文记录了该问题的成因、永久修复方案，以及在配置过程中因一次误输入导致 `NetworkManager` 服务崩溃的完整排查与恢复过程。

> 适用环境：Ubuntu 22.04 LTS，网络由 NetworkManager 托管，网卡为 Intel Wireless 3160。

---

## 一、问题成因分析

先用 `lspci` 确认无线网卡型号：

```bash
lspci | grep -i net
```

输出：

```bash
05:00.0 Network controller: Intel Corporation Wireless 3160 (rev 83)
```

**Intel Wireless 3160** 这款网卡在新版 Linux 内核（包括 Ubuntu 22.04 自带的内核）下存在一个著名的兼容性老毛病：

1. **系统级省电策略冲突**：Ubuntu 默认的电源管理会在系统空闲时挂起网卡，一旦进入深度省电状态就再也唤不醒。
2. **驱动/固件崩溃**：网卡使用的 `iwlwifi` 驱动在长时间运行或高负载场景下会触发固件 Bug，导致设备挂起。

虽然重启电脑或执行 `systemctl restart NetworkManager` 都能临时恢复，但要想根治，必须**同时修改系统与驱动的电源管理配置**。

---

## 二、永久修复：关闭 Wi-Fi 省电模式

我们需要从 **系统网络管理** 和 **内核驱动** 两个层面彻底关掉省电。

### 1. 关闭 Ubuntu 系统级 Wi-Fi 省电

编辑 NetworkManager 的无线省电配置文件：

```bash
sudo nano /etc/NetworkManager/conf.d/default-wifi-powersave-on.conf
```

把默认值 `wifi.powersave = 3`（启用省电）改为 **`2`**（彻底关闭省电），并确保文件内容严格如下：

```ini
[connection]
wifi.powersave=2
```

> 提示：按 `Ctrl + O` 保存，`Enter` 确认，再按 `Ctrl + X` 退出。

### 2. 优化 Intel 网卡内核参数

创建或编辑 `iwlwifi` 驱动的配置文件，在内核层面禁用硬件省电：

```bash
sudo nano /etc/modprobe.d/iwlwifi.conf
```

在文件末尾追加以下两行核心参数：

```ini
options iwlwifi power_save=0
options iwlwifi d0i3_disable=1
```

> 说明：`power_save=0` 彻底关闭硬件省电；`d0i3_disable=1` 阻止网卡进入低功耗挂起状态（D0i3）。

---

## 三、踩坑实录：NetworkManager 启动失败排查

改完配置，尝试重启网络服务时却报错了：

```bash
root@dlb-GE60-2PG:~# systemctl restart NetworkManager
Job for NetworkManager.service failed because the control process exited with error code.
```

接着查看服务日志：

```bash
journalctl -xeu NetworkManager.service
```

日志显示，服务因短时间内反复重启，已被 systemd 判定为熔断（`Start request repeated too quickly`）。

### 定位错误根源

用 NetworkManager 自带的配置语法检查命令排查：

```bash
root@dlb-GE60-2PG:~# NetworkManager --print-config
读取配置失败：/etc/NetworkManager/conf.d/default-wifi-powersave-on.conf: 键文件包含不是键-值对、组或注释的行“i[connection]”
```

**原因**：在终端里改文件时，误触（或输入法切换）把 Vim/Nano 的插入模式快捷键 **`i`** 顺手敲进了配置文件第一行，于是 `[connection]` 变成了 `i[connection]`。这一处非法格式，直接让整个网络管理服务瘫痪。

### 正确的修复与恢复步骤

1. **修正文件**：重新打开 `/etc/NetworkManager/conf.d/default-wifi-powersave-on.conf`，把第一行的 `i[connection]` 改回 `[connection]`。

2. **验证语法**：再次执行 `NetworkManager --print-config`，确认不再报错并能正常输出配置。

3. **重置并启动服务**：由于此前失败次数过多，需要先清零失败计数再启动：

   ```bash
   systemctl reset-failed NetworkManager.service
   systemctl start NetworkManager.service
   ```

4. **确认状态**：执行 `systemctl status NetworkManager.service`，看到绿色的 `active (running)`，网络服务即已彻底恢复。

---

## 四、进阶技巧：不重启电脑的「盲操」复位命令

万一将来 Wi-Fi 又偶发断开，在省电模式已经关闭的前提下，大概率是驱动死锁。此时**不必重启整机**，直接用 `root` 权限执行下面这组「组合拳」，即可完成网卡硬件的「热插拔」重载：

```bash
# 1. 强行卸载 Intel 无线网卡内核驱动模块
modprobe -r iwlmvm
modprobe -r iwlwifi

# 2. 重新加载驱动（强制重新初始化无线网卡硬件）
modprobe iwlwifi
modprobe iwlmvm

# 3. 重启网络管理服务
systemctl restart NetworkManager
```

这组命令能在数秒内强制复位无线网卡，网络连接随即恢复。

---

*本文首发于博客园，记录一次 Linux 运维中的粗心踩坑与 Intel 网卡配置调优，希望能帮到遇到同样问题的小伙伴。*

---

补充两点可选建议（未写入正文，按需采纳）：

- 卸载/加载顺序保持 `iwlmvm` → `iwlwifi` 与依赖关系一致，正文里的顺序是对的，读者若改成相反顺序会失败，可在命令旁再加一句说明。
- 若希望读者快速判断是否生效，可加一行验证命令，如 `iwconfig 2>/dev/null | grep -i power` 或 `cat /sys/module/iwlwifi/parameters/power_save`，看是否输出 `0`。