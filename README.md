<div align="center">

# PowerMonitor

**A Bash GPU & CPU job monitor for Linux servers — color-coded, filterable, with watch mode**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/Shell-Bash-green.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Linux-blue.svg)](https://github.com/LiHang-CV/PowerMonitor)

</div>

---

<p align="center">
  <a href="#english">English</a> &nbsp;|&nbsp;
  <a href="#中文">中文</a> &nbsp;|&nbsp;
  <a href="#changelog">Changelog</a>
</p>

---

<a id="english"></a>

## English

### What is myjob?

`myjob` is a single Bash function that renders a color-coded, two-panel dashboard of your running jobs on a Linux GPU server:

- **Top panel** — GPU processes from `nvidia-smi`, showing GPU index, temperature, power, utilisation, VRAM usage, and command
- **Bottom panel** — CPU processes from `ps`, ranked by CPU%, showing virtual/resident memory, state, and command

It is designed for researchers who share a multi-GPU server and want to know at a glance what is running and who owns it.

### Features

- Color-coded rows: your jobs in **yellow/cyan**, other users' jobs dimmed, abnormal processes in **red**
- Abnormal detection: GPU temperature ≥ 80 °C, zombie processes (`Z` state), CPU usage ≥ 2000%
- Watch mode (`-w`) for auto-refresh every second
- Filter by command name (`-c`), GPU index (`-i`), or show all users (`-a`)
- Clipboard-friendly kill command printed for any flagged abnormal processes

### Requirements

- Bash ≥ 4.0
- `nvidia-smi` (NVIDIA driver)
- `ps`, `ss` (standard Linux utilities)

### Installation

1. **Clone or download the script**

   ```bash
   git clone https://github.com/LiHang-CV/PowerMonitor.git
   ```

2. **Place it on your server**

   ```bash
   mkdir -p ~/.script
   cp myjob/myjob.sh ~/.script/myjob.sh
   ```

3. **Set your username** — edit the top of `~/.script/myjob.sh`:

   ```bash
   USER_NAME="your_username_here"
   ```

4. **Source it in `~/.bashrc`**

   ```bash
   echo 'source ~/.script/myjob.sh' >> ~/.bashrc
   source ~/.bashrc
   ```

### Usage

```bash
myjob                   # Show your GPU + CPU tasks
myjob -w                # Watch mode (refresh every 1 s)
myjob -a                # Show all users' tasks
myjob -c python         # Filter by command name
myjob -i 0              # Filter by GPU index
myjob <username>        # Show a specific user's tasks
myjob -w -a -c python   # Combine flags freely
```

| Flag | Long form | Description |
|------|-----------|-------------|
| `-w` | `--watch` | Auto-refresh every second |
| `-a` | `--all` | Show all users (default: your user only) |
| `-c <cmd>` | `--cmd <cmd>` | Filter by command substring |
| `-i <idx>` | `--id <idx>` | Filter by GPU index |
| `<user>` | — | Show a specific user's tasks |

### Configuration

Edit the top of `myjob.sh`:

```bash
USER_NAME="your_username"   # Username to monitor by default
```

---

<a id="中文"></a>

## 中文

### 这是什么？

`myjob` 是一个单 Bash 函数，在 Linux GPU 服务器上渲染一个双面板彩色任务面板：

- **上面板** — 来自 `nvidia-smi` 的 GPU 进程，显示 GPU 编号、温度、功耗、利用率、显存用量及命令
- **下面板** — 来自 `ps` 的 CPU 进程，按 CPU% 排序，显示虚拟/常驻内存、状态及命令

专为多人共享 GPU 服务器的研究人员设计，一眼看清正在运行什么、谁在跑。

### 功能特性

- 彩色行：你的任务用**黄色/青色**高亮，其他用户任务置灰，异常进程用**红色**标出
- 异常检测：GPU 温度 ≥ 80 °C、僵尸进程（`Z` 状态）、CPU 占用 ≥ 2000%
- Watch 模式（`-w`）每秒自动刷新
- 按命令名（`-c`）、GPU 编号（`-i`）过滤，或显示所有用户（`-a`）
- 对于检测到的异常进程，自动打印可直接复制执行的 `kill -9` 命令

### 环境要求

- Bash ≥ 4.0
- `nvidia-smi`（NVIDIA 驱动）
- `ps`、`ss`（Linux 标准工具）

### 安装步骤

1. **克隆或下载脚本**

   ```bash
   git clone https://github.com/LiHang-CV/PowerMonitor.git
   ```

2. **上传到服务器**

   ```bash
   mkdir -p ~/.script
   cp myjob/myjob.sh ~/.script/myjob.sh
   ```

3. **设置你的用户名** — 编辑 `~/.script/myjob.sh` 顶部：

   ```bash
   USER_NAME="your_username_here"
   ```

4. **在 `~/.bashrc` 中 source**

   ```bash
   echo 'source ~/.script/myjob.sh' >> ~/.bashrc
   source ~/.bashrc
   ```

### 使用方法

```bash
myjob                   # 查看你的 GPU + CPU 任务
myjob -w                # Watch 模式（每秒刷新）
myjob -a                # 显示所有用户的任务
myjob -c python         # 按命令名过滤
myjob -i 0              # 按 GPU 编号过滤
myjob <username>        # 查看指定用户的任务
myjob -w -a -c python   # 自由组合参数
```

| 参数 | 完整形式 | 说明 |
|------|----------|------|
| `-w` | `--watch` | 每秒自动刷新 |
| `-a` | `--all` | 显示所有用户（默认仅显示当前用户）|
| `-c <cmd>` | `--cmd <cmd>` | 按命令名子串过滤 |
| `-i <idx>` | `--id <idx>` | 按 GPU 编号过滤 |
| `<user>` | — | 查看指定用户的任务 |

### 配置

编辑 `myjob.sh` 顶部：

```bash
USER_NAME="your_username"   # 默认监控的用户名
```

---

<a id="changelog"></a>

## Changelog

### v1.0.0 — 2026-03-27

- Initial public release
- Dual-panel dashboard: GPU tasks (nvidia-smi) + CPU tasks (ps)
- Color-coded rows with user-based highlighting and anomaly detection
- Watch mode (`-w`) for 1-second auto-refresh
- Filtering by command (`-c`), GPU index (`-i`), and show-all (`-a`)
- Abnormal process detection: GPU temp ≥ 80 °C, zombie state, CPU ≥ 2000%
- Auto-printed `kill -9` command for flagged processes
