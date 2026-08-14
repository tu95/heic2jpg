# HEIC 转 JPG —— macOS 原生右键服务

在 Finder 中**右键任意 HEIC/HEICS 文件 → 快速操作 → HEIC转JPG**，一键在
同目录生成同名 `.jpg`（原文件保留）。

100% 原生实现，不依赖 Automator、不依赖任何第三方软件：

| 组件 | 说明 |
|---|---|
| 右键服务注册 | macOS 系统级 **NSServices** 机制（就是"快速操作"背后的机制） |
| HEIC 解码 / JPG 编码 | 苹果自家 **ImageIO** 框架 —— 系统预览、QuickLook 显示 HEIC 用的就是它 |
| 按需启动 | 右键点服务时才被系统拉起，**处理完自动退出，无后台常驻进程** |
| 元数据 | EXIF / 拍摄信息 / **方向**（iPhone 竖拍照片不会转歪）一并保留 |

## 安装

```bash
./install.sh
```

- 编译 → 安装到 `~/Applications/HEIC2JPG.app` → 注册服务。
- **没有后台常驻**：系统平时没有任何多余进程，右键点"HEIC转JPG"时才启动，
  转换完自动退出（首次调用约 1 秒延迟，属正常）。
- 装完后：Finder 右键 HEIC → 快速操作 → **HEIC转JPG**。
- 如果右键菜单没立刻出现：注销重登一次（或重启 Finder）。
- 首次使用若提示允许访问"桌面/文稿/下载"等文件夹，这是 macOS 的 TCC
  安全机制，点允许即可（之后不再提示）。
- 转换完成会有系统通知（首次会询问是否允许通知，拒绝也不影响转换）。

## 卸载

```bash
./install.sh uninstall
```

## 自定义

改完下面两处后重新 `./install.sh` 即可：

- **输出格式 / 质量**：`Sources/Converter.swift` 中 `quality`（0–1，默认 0.9）。
  要输出 PNG 等格式，把 `UTType.jpeg` 换成 `UTType.png`（PNG 不需要 quality）。
- **在哪些 App 里显示**：`Sources/Info.plist` 的 `NSServices` 里删掉
  `NSRequiredContext` 就不再限定 Finder。

## 验证测试

```bash
./tests/make-sample.sh                                    # 生成测试 HEIC
build/HEIC2JPG.app/Contents/MacOS/HEIC2JPG --cli tests/out/sample.heic   # 命令行转换
```

`--cli` 模式可单独做批量转换：`HEIC2JPG --cli a.heic b.heic`。

## 备注

- macOS 15 (Sequoia) 及以上系统本身也自带"转换图像"快速操作
  （右键 → 快速操作 → 转换图像），同样基于 ImageIO；本服务的优势是
  免去每次选择格式、默认高质量 JPG，且更老的系统也能用。
- 仅对 HEIC/HEICS 文件显示菜单项（`NSSendFileTypes`），PNG/JPG 不会被误触发。
