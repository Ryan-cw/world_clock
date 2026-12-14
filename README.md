# World Clock

轻量级原生 macOS 世界时应用，使用 SwiftUI、AppKit 和 Swift Package Manager 构建，不依赖第三方库。

## 当前能力

- 分钟、秒、毫秒三档显示精度；毫秒模式以可见窗口约 30 FPS 刷新。
- 全球主要城市目录，支持搜索、添加、删除和防重复添加。
- 以北京时间（`Asia/Shanghai`）作为主基准时区，城市卡片时差均相对北京时间计算。
- 主窗口提供昼夜时区带和三列城市卡片；城市顺序与紧凑悬浮窗口共用。
- 主窗口和悬浮列表都支持拖拽排序，并提供上移 / 下移备用操作。
- 悬浮列表使用原生标题栏和交通灯控件；窗口通过标题栏移动，城市行拖拽只负责排序，点击城市信息回到完整窗口。
- 城市卡片显示日夜状态、当地完整日期、UTC 偏移和日出 / 日落轨迹。
- 跟随系统、明亮、暗黑三档外观。
- 支持 12 / 24 小时制和分、秒、毫秒精度切换。
- 使用 `time.google.com` 的 NTP 样本校准应用内时间，不修改 macOS 系统时间。
- 城市顺序、精度和外观设置保存在本机 `UserDefaults`。
- 内置 World Clock 应用图标和可重复构建脚本。

## 运行要求

- macOS 14 或更高版本
- Swift 6.2 工具链
- `xcrun`（用于编译应用图标资源）

## 开发命令

```bash
swift test
./script/build_and_run.sh --verify
./script/build_and_run.sh
```

`--verify` 会构建 Release 前的应用包、编译图标资源并启动 `dist/WorldClock.app`，随后检查进程是否成功运行。

## 目录说明

```text
Sources/WorldClock/       SwiftUI 界面、AppKit 窗口控制器
Sources/WorldClockKit/    城市模型、持久化、格式化和 NTP 服务
Resources/                应用图标及资产目录
Tests/                    WorldClockKit 单元测试
script/                   构建、打包和运行脚本
docs/                     架构与验证文档
```

## 本地数据键

| 键 | 内容 |
| --- | --- |
| `WorldClock.cityIDs` | 已添加城市的有序 ID 数组 |
| `WorldClock.precision` | `minute` / `second` / `millisecond` |
| `WorldClock.appearance` | `system` / `light` / `dark` |
| `WorldClock.uses24Hour` | `true` / `false` |

已有版本中保存的 `local` 城市会迁移为北京时间；若同时保存了独立的 `beijing` 城市，会自动移除重复项。

## 边界说明

网络校时失败时继续使用系统时间或最近一次有效校准；毫秒是显示分辨率，不代表公网环境下的绝对毫秒精度。当前版本面向本机使用，尚未包含签名、公证、App Store 发布、菜单栏常驻或云同步。

## 归档与重建

源码归档不保留 `.build/`、`dist/`、`.codex/` 和 `.DS_Store` 等本机生成内容。需要运行时执行构建脚本即可重新生成应用包。项目 Git 远端为 [Ryan-cw/world_clock](https://github.com/Ryan-cw/world_clock)。
