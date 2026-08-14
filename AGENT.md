# AGENT 操作指南（AI 执行用）

本仓库：**macOS 原生右键服务** —— Finder 中右键 HEIC/HEICS 文件 →
快速操作 → **HEIC转JPG**，同目录生成同名 `.jpg`（原文件保留）。

## 技术要点

- Swift + 苹果自家 **ImageIO**（与系统预览同一框架），零第三方依赖
- **NSServices** 注册右键菜单；**按需启动、处理完自动退出**，无后台常驻进程
- 安装产物：`~/Applications/HEIC2JPG.app`；注册：LaunchServices（`lsregister -f`）
- macOS 26 无 Automator.app，但本项目不依赖它（纯编译 App）
- 附带 CLI 批量转换模式：`HEIC2JPG --cli a.heic b.heic`

## 常见任务

### 安装（默认目标）
1. `xcode-select -p` 与 `swiftc` 可用；不可用则请用户安装 Command Line Tools。
2. `./build.sh` 编译（模块缓存已指到 `build/.modcache`，无需系统临时目录）。
3. `./install.sh` 安装并注册（写 `~/Applications` 与 LaunchServices；
   若沙箱拦截，申请所需的最宽权限并说明原因）。
4. 验证：
   - `plutil -lint "$HOME/Applications/HEIC2JPG.app/Contents/Info.plist"`
   - `./tests/make-sample.sh` 造样例后执行
     `"$HOME/Applications/HEIC2JPG.app/Contents/MacOS/HEIC2JPG" --cli tests/out/sample.heic`，
     确认生成 `tests/out/sample.jpg`（`sips -g format` 输出 jpeg）。
   - `pgrep -fl HEIC2JPG` 应为空（**无常驻进程**）。
5. 向用户汇报：Finder 右键 HEIC → 快速操作 → **HEIC转JPG**；
   首次调用约 1 秒启动延迟属正常；转换完有系统通知。

### 卸载
- `./install.sh uninstall`（清理 App、LaunchServices 注册与旧版 LaunchAgent 残留）

### 修改行为（改完重新 `./install.sh`）
- **质量**：`Sources/Converter.swift` 的 `quality`（0–1，默认 0.9）
- **输出格式**：`Sources/Converter.swift` 中 `UTType.jpeg` 可换 `UTType.png`（PNG 无质量参数）
- **菜单显示范围**：`Sources/Info.plist` 的 `NSServices` 中 `NSRequiredContext`
  （当前限定 Finder；删除该项则不限定）

## 注意

- 首次使用可能弹 TCC"访问桌面/文稿/下载"权限框与通知权限框，属系统正常机制。
- 右键菜单未立刻出现时：`lsregister -f` 已由 install.sh 执行，
  必要时建议用户注销重登（服务菜单有系统缓存）。
