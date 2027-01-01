# CodexTOC 版本与变更记录

按产品版本倒序排列，每版内部按提交顺序列出。时间采用原始提交的北京时间。开发标签于 2027-01-01 补录，表示目标版本的开发进度。原文件中的 VERSION 可能仍是上一版。合并按第一父提交比较。

[系统说明](README.md) · [版本规则](VERSIONING.md) · [全部标签](https://github.com/baduyifei/CodexTOC/tags)

## 文档快照 v0.2.3+docs.1

补齐逐提交版本目录、系统文档与分级规则，运行版本保持 0.2.3。快照标签定位该文档自身。

## 0.2.3 · 固定青色定位条

PATCH · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.2.3) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.2.3) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.2.3.zip)

- 青色标记固定在正文顶部下方 12 pt，统一为 4 × 38 pt。连续跳转期间保持显示，末次完成 1.6 秒后隐藏。滚动受限时不显示误导性标记。

### 提交明细

#### [v0.2.3-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.2.3-dev.1) · 固定青色定位条

[524d502](https://github.com/baduyifei/CodexTOC/commit/524d5023cbed307a6e4350a8573b62fdc1e9d268) · 2027-01-01 17:43:26 · 源码 VERSION 0.2.2

标记固定在正文顶部下方 12 pt，尺寸统一为 4 × 38 pt。连按期间取消旧隐藏计时，末次完成后延迟 1.6 秒隐藏，受限时避免误标。

涉及文件 `Sources/App.swift`、`Sources/Navigation.swift`、`Sources/Navigator.swift`、`Sources/Shortcuts.swift`、`Tests/Rules.swift`

#### [v0.2.3](https://github.com/baduyifei/CodexTOC/tree/v0.2.3) · 登记定位条修复版本

[80760b0](https://github.com/baduyifei/CodexTOC/commit/80760b0f052ac7d61532e69e42e066925c6c9364) · 2027-01-01 17:43:26 · 源码 VERSION 0.2.3

同步版本文件、README 和变更日志至 0.2.3。将指示条稳定性修复与上一版导航性能改动分开归档。

涉及文件 `CHANGELOG.md`、`README.md`、`VERSION`

## 0.2.2 · 连续导航与手势稳定性

PATCH · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.2.2) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.2.2) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.2.2.zip)

- 减少滚动结束时的重复位移、整页读取和标记闪烁。保留动态加载时的定位复核。

### 提交明细

#### [v0.2.2-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.2.2-dev.1) · 消除手势结束时的额外位移

[69368c1](https://github.com/baduyifei/CodexTOC/commit/69368c1cc27692aff94ecc98875c7119acc64843) · 2027-01-01 17:36:38 · 源码 VERSION 0.2.1

将结束事件的行、点和定点滚动量归零。测试不同方向与幅度，防止结束阶段再次携带上一笔位移。

涉及文件 `Sources/NativeKeys.swift`、`Tests/Native.swift`

#### [v0.2.2-dev.2](https://github.com/baduyifei/CodexTOC/tree/v0.2.2-dev.2) · 优化定位复核与连续按键

[e780bdc](https://github.com/baduyifei/CodexTOC/commit/e780bdc153b9626ab6e949bdfb7b7efb9dde5561) · 2027-01-01 17:36:38 · 源码 VERSION 0.2.1

单次请求优先直接复核目标几何位置，排队请求保留完整布局检查。减少定位条面板重复显示造成的闪动。

涉及文件 `Sources/App.swift`、`Sources/Navigator.swift`、`Sources/Shortcuts.swift`

#### [v0.2.2](https://github.com/baduyifei/CodexTOC/tree/v0.2.2) · 登记导航稳定性修复版本

[e0e1f95](https://github.com/baduyifei/CodexTOC/commit/e0e1f95602616362d37615b914685dc1732893cb) · 2027-01-01 17:36:38 · 源码 VERSION 0.2.2

更新至 0.2.2，同步说明结束手势、单次复核和队列处理变化。保留跨屏动态加载的回退路径。

涉及文件 `CHANGELOG.md`、`README.md`、`VERSION`

## 0.2.1 · 屏外提问直接定位

PATCH · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.2.1) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.2.1) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.2.1.zip)

- 已加载提问优先按实际距离滚动，减少居中后回弹及固定等待。到达滚动边界时停止重复校正。

### 提交明细

#### [v0.2.1-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.2.1-dev.1) · 减少先居中再回弹

[62a01d3](https://github.com/baduyifei/CodexTOC/commit/62a01d3b68bd33f379f2d210b188a9c49a41da9f) · 2027-01-01 17:28:31 · 源码 VERSION 0.2.0

从辅助功能标题字符边界估算屏外位置，优先按距离直接滚动。对已知目标轮询位移，减少额外的居中和固定等待。

涉及文件 `Sources/Navigation.swift`、`Sources/Navigator.swift`、`Sources/Transcript.swift`、`Tests/Rules.swift`

#### [v0.2.1](https://github.com/baduyifei/CodexTOC/tree/v0.2.1) · 登记直接定位优化版本

[86e282e](https://github.com/baduyifei/CodexTOC/commit/86e282e7ab00eabdd674940197fe1990bf5706a4) · 2027-01-01 17:28:31 · 源码 VERSION 0.2.1

将版本更新至 0.2.1，补充已加载提问的直接跳转路径，以及未加载内容仍需客户端导航的限制。

涉及文件 `CHANGELOG.md`、`README.md`、`VERSION`

## 0.2.0 · 提问顶部精准对齐

MINOR · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.2.0) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.2.0) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.2.0.zip)

- 新增上一条、下一条提问的顶部对齐。目标留白 12 pt，容差 ±2 pt。滚动后复核位置，区分对齐成功和滚动空间不足。

### 提交明细

#### [v0.2.0-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.2.0-dev.1) · 定义顶部对齐容差

[f0dd4b2](https://github.com/baduyifei/CodexTOC/commit/f0dd4b26e2f5b4fb932db3acb02372a1120e62b2) · 2027-01-01 17:21:53 · 源码 VERSION 0.1.3

将目标留白设为 12 pt，误差在 ±2 pt 内时停止校正。加入不同窗口起点和正负偏移的计算检查。

涉及文件 `Sources/Navigation.swift`、`Tests/Rules.swift`

#### [v0.2.0-dev.2](https://github.com/baduyifei/CodexTOC/tree/v0.2.0-dev.2) · 实现提问顶部精准对齐

[40cd934](https://github.com/baduyifei/CodexTOC/commit/40cd934043ea94dc493f12bc3924eab4ab4ad3a6) · 2027-01-01 17:21:53 · 源码 VERSION 0.1.3

识别可用的前置附件，发送像素滚动手势并重新测量。分别报告对齐成功与剩余滚动空间不足，避免错误确认。

涉及文件 `Sources/Navigator.swift`、`Sources/Shortcuts.swift`、`Sources/Transcript.swift`

#### [v0.2.0](https://github.com/baduyifei/CodexTOC/tree/v0.2.0) · 登记顶部对齐功能版本

[7ce7e43](https://github.com/baduyifei/CodexTOC/commit/7ce7e434df333467eda25888c4bd272a069ab643) · 2027-01-01 17:21:53 · 源码 VERSION 0.2.0

新增兼容的定位能力，次版本升至 0.2.0。同步说明滚动校正、附件起点和边界限制。

涉及文件 `CHANGELOG.md`、`README.md`、`VERSION`

## 0.1.3 · 灰度菜单栏图标

PATCH · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.1.3) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.1.3) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.1.3.zip)

- 菜单栏改为白色圆角底板，中间行纯黑，上下行灰色。保留彩色 App 图标。

### 提交明细

#### [v0.1.3-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.1.3-dev.1) · 加强灰度图标的视觉层级

[07e24dd](https://github.com/baduyifei/CodexTOC/commit/07e24dd23d0be4abfe934632e121a04345f99a3d) · 2027-01-01 11:25:13 · 源码 VERSION 0.1.2

为菜单图标加入白色圆角底板，以黑色突出中间提问，灰色呈现上下两行。彩色应用图标继续使用原配色。

涉及文件 `Sources/BrandGlyph.swift`

#### [v0.1.3](https://github.com/baduyifei/CodexTOC/tree/v0.1.3) · 登记灰度图标版本

[08c863e](https://github.com/baduyifei/CodexTOC/commit/08c863e6cb0c5b0fadea1bc96cd752a13bb2237b) · 2027-01-01 11:25:13 · 源码 VERSION 0.1.3

将版本文件更新至 0.1.3，记录菜单图标的三层明度设计，便于独立回溯此次外观调整。

涉及文件 `CHANGELOG.md`、`VERSION`

## 0.1.2 · 白色菜单栏图标

PATCH · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.1.2) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.1.2) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.1.2.zip)

- 菜单栏使用与 App 同源的纯白图形，状态显示在菜单及悬停提示中。

### 提交明细

#### [v0.1.2-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.1.2-dev.1) · 统一应用与菜单栏图形

[f7120a6](https://github.com/baduyifei/CodexTOC/commit/f7120a63d736dbc5554da50537553e55bba361b2) · 2027-01-01 06:55:36 · 源码 VERSION 0.1.1

抽取共享矢量路径。菜单栏使用白色前景，Finder 保留彩色底板，授权与暂停状态在菜单和提示中呈现。

涉及文件 `Scripts/Icon.swift`、`Scripts/build.sh`、`Sources/App.swift`、`Sources/BrandGlyph.swift`

#### [v0.1.2](https://github.com/baduyifei/CodexTOC/tree/v0.1.2) · 登记白色菜单栏图标版本

[2ff9fa0](https://github.com/baduyifei/CodexTOC/commit/2ff9fa057fbb8ebb9efda17524d28ccb136c65e1) · 2027-01-01 06:55:36 · 源码 VERSION 0.1.2

将版本文件更新至 0.1.2，记录图形复用与纯白菜单栏外观，保留原有四键行为。

涉及文件 `CHANGELOG.md`、`VERSION`

## 0.1.1 · 裁切回跳与中断状态

PATCH · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.1.1) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.1.1) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.1.1.zip)

- 修复回跳时提问被裁切、布局改变后标记错位和取消后菜单状态未更新。

### 提交明细

#### [v0.1.1-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.1.1-dev.1) · 清除中断后的定位状态

[9548c67](https://github.com/baduyifei/CodexTOC/commit/9548c67b5b1013b94597bc7864d5e8077d00933e) · 2027-01-01 06:47:06 · 源码 VERSION 0.1.0

在仍有任务时取消导航，及时将菜单状态更新为已中断，避免切换应用后持续显示正在定位。

涉及文件 `Sources/Shortcuts.swift`

#### [v0.1.1-dev.2](https://github.com/baduyifei/CodexTOC/tree/v0.1.1-dev.2) · 恢复被裁切的目标提问

[c619007](https://github.com/baduyifei/CodexTOC/commit/c6190077ad196ea31b4f27dbdc6f3042954979de) · 2027-01-01 06:47:06 · 源码 VERSION 0.1.0

优先找回窗口上沿被裁切的指定气泡。布局改变后重新读取坐标并校验可见性，减少错跳与标记偏移。

涉及文件 `Sources/Navigator.swift`

#### [v0.1.1-dev.3](https://github.com/baduyifei/CodexTOC/tree/v0.1.1-dev.3) · 登记首轮回归修复版本

[b209aa8](https://github.com/baduyifei/CodexTOC/commit/b209aa8bbf389aef2986c7fe9efdafa9e9c3e211) · 2027-01-01 06:47:06 · 源码 VERSION 0.1.1

将构建版本改为 0.1.1，记录回跳、标记与中断状态修复，使本地测试包可与首版区分。

涉及文件 `CHANGELOG.md`、`VERSION`

#### [v0.1.1-dev.4](https://github.com/baduyifei/CodexTOC/tree/v0.1.1-dev.4) · 更新技术预发布说明

[19a38dc](https://github.com/baduyifei/CodexTOC/commit/19a38dc3db92de251b41ae2334f1ee838c772fd2) · 2027-01-01 06:51:36 · 源码 VERSION 0.1.1

把变更日志中的本地测试状态调整为技术预发布，便于与后续合并和发布说明对应。运行逻辑保持原样。

涉及文件 `CHANGELOG.md`

#### [v0.1.1](https://github.com/baduyifei/CodexTOC/tree/v0.1.1) · 合并回跳与状态修复

[f33dfcc](https://github.com/baduyifei/CodexTOC/commit/f33dfcc736b9db0c183de6ea1216d1360dee5d49) · 2027-01-01 06:51:50 · 源码 VERSION 0.1.1

通过 PR #2 汇入裁切恢复和中断状态更新，保留分支记录。该合并提交对应已发布的第二个技术预发布版。

涉及文件 `CHANGELOG.md`、`Sources/Navigator.swift`、`Sources/Shortcuts.swift`、`VERSION`

## 0.1.0 · 原生四键提问导航

首版 · [产品标签](https://github.com/baduyifei/CodexTOC/tree/v0.1.0) · [预发布页](https://github.com/baduyifei/CodexTOC/releases/tag/v0.1.0) · [源码 ZIP](https://github.com/baduyifei/CodexTOC/archive/refs/tags/v0.1.0.zip)

- 新增 macOS 菜单栏程序，提供暂停、恢复、辅助功能设置和退出。
- 在前台 Codex 会话支持 Home、End、Page Up、Page Down。连续导航时用短暂的青色竖线指出目标。
- 支持有编号的内置导航栏和按轮分组的会话布局。处理虚拟滚动、重新挂载、收藏标签和分批加载历史。
- 使用进程级按键监听。切换应用、点击或滚轮操作会中断待执行的定位。
- 随附 Swift 源码、构建和打包脚本、规则和按键编码检查、按需运行的实测脚本及中英对照开发流程教程。
- 限制包括需要独立的辅助功能授权、依赖客户端当前 UI 结构、使用本机临时签名、无 Apple 公证。适用范围和实测层次见 Docs/验证记录.md。

### 提交明细

#### [v0.1.0-dev.1](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.1) · 定义验收范围与版本规则

[2f1c991](https://github.com/baduyifei/CodexTOC/commit/2f1c9911379697419db421b43c2b6806e5319f9a) · 2026-12-31 13:33:33 · 源码 VERSION 0.1.0

明确只在前台 Codex 内按用户提问导航。建立四个按键的验收要求、版本文件和构建产物排除规则，形成可追溯的初始基线。

涉及文件 `.gitignore`、`ACCEPTANCE.md`、`VERSION`、`VERSIONING.md`

#### [v0.1.0-dev.2](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.2) · 选择相邻提问并保护输入

[68ec2d4](https://github.com/baduyifei/CodexTOC/commit/68ec2d40c80f87217da976a4a06df07242318717) · 2026-12-31 13:36:20 · 源码 VERSION 0.1.0

将消息几何位置与键盘判断拆成可测试规则。覆盖首尾、滚动方向、修饰键和输入状态，减少把系统翻页误识别为提问跳转的风险。

涉及文件 `Scripts/test.sh`、`Sources/Navigation.swift`、`Tests/Rules.swift`

#### [v0.1.0-dev.3](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.3) · 读取当前会话的辅助功能结构

[957bcd3](https://github.com/baduyifei/CodexTOC/commit/957bcd35f3becfc61c08636237a1b95858b4d816) · 2026-12-31 13:38:07 · 源码 VERSION 0.1.0

限定目标进程、窗口和会话滚动区域，提取提问坐标。忽略脱离正常布局的末轮副本，避免把屏外最后一条误当成相邻消息。

涉及文件 `Sources/Transcript.swift`

#### [v0.1.0-dev.4](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.4) · 跨越虚拟滚动边界

[a6aec2f](https://github.com/baduyifei/CodexTOC/commit/a6aec2f68112eb81d8219b55885e2bd95144a830) · 2026-12-31 13:40:04 · 源码 VERSION 0.1.0

对未挂载的相邻内容逐段滚动并重新采样。记录已见元素和停滞状态，限制扫描次数，避免长会话中重复追踪同一屏。

涉及文件 `Sources/Navigator.swift`

#### [v0.1.0-dev.5](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.5) · 接入原生菜单栏与快捷键

[96adb19](https://github.com/baduyifei/CodexTOC/commit/96adb192622c7fdcc4a355507747f2bd719df1a6) · 2026-12-31 13:41:23 · 源码 VERSION 0.1.0

使用 AppKit 显示状态和暂停入口。按进程监听导航键，串行处理请求，在切换应用或用户主动操作时取消旧任务。

涉及文件 `Sources/App.swift`、`Sources/Shortcuts.swift`

#### [v0.1.0-dev.6](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.6) · 构建通用 macOS 应用

[a4b9cc3](https://github.com/baduyifei/CodexTOC/commit/a4b9cc34c5e2dba7907b3f80152e88129f6828da) · 2026-12-31 13:42:21 · 源码 VERSION 0.1.0

生成应用图标与 Info.plist，分别编译 Intel 和 Apple Silicon 可执行文件。合并架构并临时签名，让原型能够作为独立应用启动。

涉及文件 `Scripts/Icon.swift`、`Scripts/build.sh`

#### [v0.1.0-dev.7](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.7) · 加入双向实机会话探针

[4ae0717](https://github.com/baduyifei/CodexTOC/commit/4ae07171338e23d876739bc7f8404fff839b6b94) · 2026-12-31 13:44:04 · 源码 VERSION 0.1.0

提供显式启动的真实会话测试脚本。沿两个方向遍历提问并延迟检查是否仍可见，避免只验证按键已发出。

涉及文件 `Scripts/live.sh`、`Tests/Live.swift`

#### [v0.1.0-dev.8](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.8) · 接入客户端相邻消息快捷键

[4398e42](https://github.com/baduyifei/CodexTOC/commit/4398e42ac1b232975294f06a064ed569eac43008) · 2026-12-31 13:48:50 · 源码 VERSION 0.1.0

当目标没有挂载时请求 Codex 处理 Option 方向键，再读回位置。保留辅助功能回退路径，给自发按键加标识以防递归。

涉及文件 `Scripts/live.sh`、`Scripts/test.sh`、`Sources/NativeKeys.swift`、`Sources/Navigator.swift`、`Sources/Shortcuts.swift`、`Tests/Native.swift`

#### [v0.1.0-dev.9](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.9) · 建立可校验的打包流程

[90f7d77](https://github.com/baduyifei/CodexTOC/commit/90f7d7772f18b5541b5aa644d85308a51bad75c2) · 2026-12-31 13:51:41 · 源码 VERSION 0.1.0

在干净工作树执行检查和构建，核对版本及二进制架构，生成 ZIP 与 SHA-256。后续修正了架构检查参数顺序。

涉及文件 `Scripts/package.sh`

#### [v0.1.0-dev.10](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.10) · 编写中英双语流程教程

[65c98ae](https://github.com/baduyifei/CodexTOC/commit/65c98ae1738c382acb489b7b57bba462935b8706) · 2026-12-31 13:51:41 · 源码 VERSION 0.1.0

以项目实例串联源码、提交、分支、构建和发布。用本地 HTML 展示各阶段的产物及操作，便于结合实际历史学习。

涉及文件 `Docs/开发流程.html`

#### [v0.1.0-dev.11](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.11) · 修正架构验证命令

[0f9c575](https://github.com/baduyifei/CodexTOC/commit/0f9c575604440e44dd2e186724f2c11f62b8d188) · 2026-12-31 13:52:24 · 源码 VERSION 0.1.0

将 Mach-O 输入文件放到 lipo 验证选项之前，避免错误的参数顺序阻止通用包校验。

涉及文件 `Scripts/package.sh`

#### [v0.1.0-dev.12](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.12) · 支持按轮分组的聊天布局

[9ba34df](https://github.com/baduyifei/CodexTOC/commit/9ba34df67366b4491f2c0d2a5ddd90b655267aee) · 2026-12-31 13:54:41 · 源码 VERSION 0.1.0

同时识别分组会话和共享消息栈，按各自层级提取消息，让不同来源的会话共同使用导航逻辑。

涉及文件 `Sources/Transcript.swift`

#### [v0.1.0-dev.13](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.13) · 增加首条导航和提问指示条

[32b056b](https://github.com/baduyifei/CodexTOC/commit/32b056b6342e4f62d3fde236b89925ecb45ecb1d) · 2026-12-31 13:58:09 · 源码 VERSION 0.1.0

通过客户端首个导航标记定位开头，回传目标矩形并在气泡旁短暂显示青色竖线，便于辨认当前提问。

涉及文件 `Sources/App.swift`、`Sources/Navigator.swift`、`Sources/Shortcuts.swift`、`Sources/Transcript.swift`

#### [v0.1.0-dev.14](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.14) · 维护导航序号与收藏标签

[acd7986](https://github.com/baduyifei/CodexTOC/commit/acd798695edaa4f2d5aa85eb504ba7cd984cb8c5) · 2026-12-31 14:00:28 · 源码 VERSION 0.1.0

跨虚拟节点重新挂载保留目标次序。兼容带收藏后缀的标记文案并检查完整序号，降低相似编号误匹配。

涉及文件 `Sources/Navigation.swift`、`Sources/Navigator.swift`、`Sources/Transcript.swift`、`Tests/Rules.swift`

#### [v0.1.0-dev.15](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.15) · 修复分批加载时的 Home

[d116146](https://github.com/baduyifei/CodexTOC/commit/d116146e1feb9e1f97a5fc50266649d17d212ef3) · 2026-12-31 18:31:54 · 源码 VERSION 0.1.0

将焦点放回正文滚动区域，避免空输入框截获 Home。旧消息补载后有限重试，并在位置不再变化时停止。

涉及文件 `Sources/Navigator.swift`

#### [v0.1.0-dev.16](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.16) · 等待布局稳定后再显示标记

[039fe0a](https://github.com/baduyifei/CodexTOC/commit/039fe0a53d3a80f351d0ab12fad2ba3573a2773c) · 2026-12-31 18:35:47 · 源码 VERSION 0.1.0

增加连续稳定采样，防止页面在中间位置短暂停顿时过早读取目标坐标。

涉及文件 `Sources/Navigator.swift`

#### [v0.1.0-dev.17](https://github.com/baduyifei/CodexTOC/tree/v0.1.0-dev.17) · 补充首版安装与验证文档

[1929022](https://github.com/baduyifei/CodexTOC/commit/1929022ecaf3cdb089fa7b107a2190362619fe54) · 2027-01-01 06:36:05 · 源码 VERSION 0.1.0

记录授权、快捷键、构建方式和已知限制。区分已验证场景与仍需实测的内容，建立首版变更日志。

涉及文件 `CHANGELOG.md`、`Docs/验证记录.md`、`README.md`

#### [v0.1.0](https://github.com/baduyifei/CodexTOC/tree/v0.1.0) · 合并首版导航原型

[82fb93d](https://github.com/baduyifei/CodexTOC/commit/82fb93d8bdb2744d2be754328ca5db0a92b6d808) · 2027-01-01 06:36:33 · 源码 VERSION 0.1.0

通过 PR #1 合并菜单栏工具、客户端导航与打包链。保留双方父提交，形成首个技术预发布基线。

涉及文件 `CHANGELOG.md`、`Docs/开发流程.html`、`Docs/验证记录.md`、`README.md`、`Scripts/Icon.swift`、`Scripts/build.sh`、`Scripts/live.sh`、`Scripts/package.sh`、`Scripts/test.sh`、`Sources/App.swift`、`Sources/NativeKeys.swift`、`Sources/Navigation.swift`、`Sources/Navigator.swift`、`Sources/Shortcuts.swift`、`Sources/Transcript.swift`、`Tests/Live.swift`、`Tests/Native.swift`、`Tests/Rules.swift`
