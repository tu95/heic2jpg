# HEIC 转 JPG —— macOS 原生右键服务

[![macOS](https://img.shields.io/badge/macOS-11.0%2B-333333?logo=apple&logoColor=white)]()
[![Swift](https://img.shields.io/badge/Swift-6.2-F05138?logo=swift&logoColor=white)]()
[![Dependencies](https://img.shields.io/badge/Dependencies-none-brightgreen)]()
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Finder 中**右键任意 HEIC/HEICS 文件 → 快速操作 → HEIC转JPG**，一键在同目录
生成同名 `.jpg`，原文件保留。

```
┌──────────────────────────────────┐
│ 打开方式                          │
│ 快速操作                          │
│    ▸ 压缩                         │
│    ▸ HEIC转JPG        ← 点这个   │
│ 服务                              │
│ ...                              │
└──────────────────────────────────┘
```

纯原生实现：**Swift + 苹果自家 ImageIO**（系统预览 HEIC 用的同一个框架）。
无 Automator、无第三方依赖、**无后台常驻进程**。

## 特性

| | |
|---|---|
| 🖱️ | 右键即用：Finder → 快速操作 → **HEIC转JPG** |
| 🍎 | 原生 HEIC 解码：ImageIO，兼容 iPhone 拍摄的 HEIC / HEICS（实况照片） |
| 📷 | 保留 EXIF / 拍摄信息 / **方向元数据**，竖拍照片不会转歪 |
| ⚡ | 按需启动、处理完自动退出，系统里**零常驻进程** |
| 💻 | 附带 CLI 批量转换模式 |
| 📦 | 单二进制，无任何第三方依赖 |

## 环境要求

- macOS 11.0+（已在 macOS 26 实测）
- 源码安装需要 [Xcode Command Line Tools](https://developer.apple.com/download/all/)（`xcode-select --install`）
- Apple Silicon / Intel 均可

## 快速开始

### 方式一：交给 AI（推荐，零手动操作）

复制下面整段指令，粘贴给**在本文件夹打开的 AI 助手**（Claude Code / Cursor /
任意 Agent），AI 会自己完成编译、安装、验证：

```text
你正在 heic2jpg 项目文件夹里。任务：把这个 macOS 原生右键服务（Finder 右键
HEIC → 快速操作 → HEIC转JPG）安装到本机。
1. xcode-select -p 检查工具链（swiftc 可用）；
2. 运行 ./build.sh 编译；
3. 运行 ./install.sh 安装注册（若写 ~/Applications 被沙箱拦截，申请所需权限并说明原因）；
4. 运行 ./tests/make-sample.sh 生成样例，再用
   "$HOME/Applications/HEIC2JPG.app/Contents/MacOS/HEIC2JPG" --cli tests/out/sample.heic
   验证生成 tests/out/sample.jpg；
5. pgrep -fl HEIC2JPG 应为空（确认无常驻进程）。
完成后告诉我：右键 HEIC → 快速操作 → HEIC转JPG。卸载指令：./install.sh uninstall。
操作细节见 AGENT.md。
```

> AI 会自动读取仓库里的 [`AGENT.md`](AGENT.md)，里面包含安装 / 卸载 / 改配置的完整操作步骤。

### 方式二：一条命令（需要 git + Xcode 命令行工具）

```bash
curl -fsSL https://raw.githubusercontent.com/tu95/heic2jpg/main/install-remote.sh | bash
```

### 方式三：手动安装

```bash
git clone https://github.com/tu95/heic2jpg.git && cd heic2jpg
./install.sh
```

## 日常使用

| 操作 | 方法 |
|---|---|
| 转换单个 | Finder 右键 HEIC → 快速操作 → **HEIC转JPG** |
| 批量转换 | 多选 HEIC 文件，右键一次全转 |
| 命令行批量 | `~/Applications/HEIC2JPG.app/Contents/MacOS/HEIC2JPG --cli a.heic b.heic` |
| 输出位置 | 与源文件同目录、同名 `.jpg`，**原文件保留** |
| 完成提示 | 系统通知（首次会询问通知权限，拒绝不影响转换） |

## 工作原理

```
Finder 右键选择「HEIC转JPG」
        │
        ▼
系统按需拉起 HEIC2JPG.app（NSServices 注册的右键服务）
        │
        ▼
ImageIO 解码 HEIC → 编码 JPEG（保留 EXIF / 方向元数据）
        │
        ▼
同目录写出同名 .jpg → 系统通知 → 1.5s 后自动退出（无常驻）
```

- **注册**：`Info.plist` 的 `NSServices` 声明右键菜单项，仅对 `.heic` / `.heics` 文件显示
- **转换**：`Sources/Converter.swift` 用 ImageIO 完成，质量默认 90%
- **生命周期**：不常驻、不注册登录项，用完即退

## 自定义

改完下列文件后重新 `./install.sh`：

| 想改什么 | 改哪里 |
|---|---|
| 输出质量（0–1） | `Sources/Converter.swift` → `quality`（默认 0.9） |
| 输出 PNG | `Sources/Converter.swift` → `UTType.jpeg` 换成 `UTType.png`（PNG 无质量参数） |
| 菜单显示范围 | `Sources/Info.plist` → `NSServices` 的 `NSRequiredContext`（当前限定 Finder；删除该项则不限定） |

## 常见问题

- **右键菜单没出现？** 注销重登一次（服务菜单有系统缓存）。
- **首次弹"允许访问桌面/文稿/下载"？** macOS TCC 安全机制，点允许即可，之后不再弹。
- **没有转换完成通知？** 首次使用会询问通知权限，拒绝也不影响转换。
- **第一次调用有点慢？** 正常，系统按需拉起 App，约 1 秒。
- **和系统自带的"转换图像"有什么区别？** macOS 15+ 自带"转换图像"快速操作，
  每次要多点几步选格式；本服务默认高质量 JPG、一步到位，且 macOS 11+ 都能用。

## 卸载

```bash
./install.sh uninstall
```

## 开发与测试

```bash
./tests/make-sample.sh                                          # 生成测试 HEIC
~/Applications/HEIC2JPG.app/Contents/MacOS/HEIC2JPG --cli tests/out/sample.heic
```

`tests/` 下还包含方向元数据保留、服务投递模拟等测试工具。

## 目录结构

```
heic2jpg/
├── Sources/            # Swift 源码 + Info.plist
│   ├── Converter.swift # 核心：ImageIO HEIC → JPEG
│   ├── ServiceProvider.swift  # NSServices 服务提供者
│   ├── AppDelegate.swift      # 按需生命周期（用完即退）
│   ├── Notifier.swift         # 完成通知
│   └── main.swift             # CLI 模式 / 服务模式入口
├── build.sh            # 编译脚本（swiftc）
├── install.sh          # 安装 / 卸载（注册到系统右键菜单）
├── install-remote.sh   # 远程一键安装（curl | bash）
├── tests/              # 测试与测试工具
├── AGENT.md            # AI 操作指南
└── LICENSE             # MIT
```

## License

[MIT](LICENSE) © [tu95](https://github.com/tu95)
