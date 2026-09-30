# World Clock 架构说明

## 运行时关系

```text
WorldClockApp
├── ContentView
│   ├── ClockTimelineView → CityCardView
│   ├── AddCityView
│   └── SyncPopoverView
├── FloatingListWindowController
│   └── FloatingListView → FloatingCityRow
├── CityStore
└── NetworkTimeService
    └── NTPClient → time.google.com:123
```

`WorldClockApp` 创建共享的 `CityStore`、`NetworkTimeService` 和悬浮窗口控制器，并注入主窗口与悬浮列表。两个界面不各自维护城市副本，因此排序、删除和精度切换会同步生效。

## 模块职责

- `Models/City.swift`：城市定义、IANA 时区和内置城市目录。
- `Models/DisplaySettings.swift`：显示精度、外观模式和联网校时状态模型。
- `Stores/CityStore.swift`：城市列表、去重、排序和 `UserDefaults` 持久化。
- `Support/TimeFormatter.swift`：按城市时区生成时间、日期和时差文本。
- `Services/NTPClient.swift`：UDP NTP 请求、响应校验和样本计算。
- `Services/NetworkTimeService.swift`：启动、网络恢复、30 分钟周期校时，以及单调时钟锚点。
- `Views/ContentView.swift`：主窗口工具栏、卡片网格和精度刷新策略。
- `Views/FloatingListView.swift`：无标题栏悬浮列表、窗口拖动区、列表排序和回到主窗口。
- `App/WorldClockApp.swift`：应用场景、设置窗口和 `NSPanel` 生命周期。

## 刷新和校时

应用固定以 `Asia/Shanghai`（北京时间）作为主基准时区；`local` 城市 ID 仅用于保持旧版本持久化兼容，显示名称为“北京时间”。

- 分钟 / 秒模式使用 `TimelineView(.periodic)`。
- 毫秒模式使用约 30 FPS 的动画时间线；窗口隐藏时不再产生可见界面刷新。
- 校时服务最多连续采集 3 个样本，选取往返延迟最低的有效样本。
- 校准后保存日期与 `systemUptime` 锚点，用单调时钟推进，避免系统时间跳变影响显示连续性。

## 交互约束

- 主窗口卡片和悬浮列表都以 `CityStore` 的数组顺序为准。
- 拖拽城市行触发 `move(cityID:before:)`；上移 / 下移菜单是键盘和辅助操作备用路径。
- 悬浮窗口仅顶部窄区域调用 `performDrag(with:)`，防止拖动城市行时把整个窗口带走。
- 悬浮列表没有标题栏或边框；点击信息区域隐藏悬浮面板并打开已有主窗口。

## 持久化和安全边界

应用只写入本机 `UserDefaults`，不申请定位权限、不创建账户，也不提供云同步。NTP 只校准应用内时间，不修改系统时钟；网络不可用时回退到系统时间或最近一次有效锚点。
