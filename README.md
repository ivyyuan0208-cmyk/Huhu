# 呼呼 · Huhu

A small, local-first alcohol-free day tracker for iPhone, built with SwiftUI and WidgetKit.

一只住在 iPhone 桌面上的毛绒小猪。点开小屋，记下今天有没有喝酒。想喝酒时，可以让呼呼陪你坐 90 秒。

![呼呼小屋的日间和夜间概念图](Huhu.png)

## 使用

- 选「没喝酒」或「喝了酒」。点日期可补记，选错可以修改或撤销。未记录的日期留空。
- 每个标记为没喝酒的日期计一次。喝酒不会抹去过去的清醒日。
- 在主屏幕添加小号「呼呼的小屋」。小组件显示累计清醒天数，点它打开 App。白天与夜间场景按本地 07:00 和 19:00 切换，实际刷新时间由系统安排。
- 90 秒陪伴是可随时结束的计时器，不会自动打卡。呼呼不评估戒断风险，不能替代医疗帮助。

## 开发与运行

原型版本 0.1，面向 iOS 17+。记录逻辑通过 Swift 命令行测试，iOS 构建、签名和小组件交互尚待验证。

1. 在安装了 Xcode 15 或更新版本的 Mac 上打开 `Huhu.xcodeproj`。无第三方依赖。
2. 在项目级 Build Settings 中将 `HUHU_ID` 改为唯一的反向域名，例如 `com.example.myhuhu`，不要以 .widget 结尾。两个 target 会据此生成 Bundle ID。
3. 真机运行时，为 Huhu 和 HuhuWidget 选择同一开发团队，并为两者启用相同的 App Group（例如 `group.com.example.myhuhu`）。签名须支持 App Groups。
4. 选 Huhu scheme 和 iPhone 模拟器或已签名设备，运行。首次打开后再添加桌面组件。

在仓库根目录运行独立测试（只需要 Swift 和 Foundation）：

```sh
swiftc Shared/Journal.swift Tests/main.swift -o /tmp/huhu-tests && /tmp/huhu-tests
```

## 隐私与贡献

记录写入 App 与组件共享容器中的 journal.json。没有登录、分析 SDK 或联网服务。设备备份可能包含这些数据。请勿将个人记录、签名文件或带个人信息的截图提交到 GitHub。

欢迎用虚构日期和数据报告问题。提交改动前请运行记录测试，并说明是否在 iOS 上验证过。小屋概念图由 AI 生成。

[MIT License](LICENSE)
