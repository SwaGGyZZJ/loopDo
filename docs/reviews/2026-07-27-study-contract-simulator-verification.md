# 共学契约 Simulator 验收记录

日期：2026-07-27  
设备：iPhone 17 Simulator，iOS 26.5  
构建：LoopDo Debug，iOS 17+

## 构建结果

执行：

```bash
xcodebuild -project LoopDo.xcodeproj \
  -scheme LoopDo \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'id=96E4B2B4-7E51-4304-98D4-1191181E2C9E' \
  -derivedDataPath /tmp/LoopDoContractDerivedData build
```

结果：`BUILD SUCCEEDED`。

现存警告来自原有工程配置和 Timer Preview，不由共学契约功能引入：

- Traditional headermap
- Timer Preview 中未标记 `@Previewable` 的 `@State`

## 原生界面验证

- 契约列表：入口、同机体验版标识、进行中与历史分组正常
- 创建表单：双方、承诺、方向、目标分钟、中文截止日期、验收标准、成功与未完成约定、安全确认正常渲染
- 待确认详情：双方条款、确认状态、签署主操作、非法律合同边界正常
- 已兑现详情：成果说明、验收说明和闭环状态正常
- 详情页隐藏底部 Tab Bar，取消、分享、成果、验收和免责说明均可完整滚动显示
- 深色模式：文本、表单卡片和主操作对比度可读
- 无障碍大字号：表单保持可滚动，标题、按钮和字段无横向截断

## 状态机与持久化验证

Debug 验收入口调用与真实按钮相同的领域方法，依次执行：

`awaitingPartner → active → submitted → succeeded → fulfilled`

验证内容：

- 对方确认时间和方向投入基线
- 成果说明与提交时间
- 验收说明与结果时间
- 兑现时间与最终状态
- 关闭 App 后不带流程参数重新启动，契约仍出现在“历史契约”且状态为“已兑现”

结论：本机一对一非金钱契约 Alpha 的核心状态闭环和 SwiftData 持久化通过。

## 覆盖的显示条件

- 浅色模式，标准字号
- 深色模式
- Accessibility Large 动态字体
- 中文日期本地化

## 已知边界

- 当前是同机体验版，不提供独立身份、好友邀请、远程同步或推送
- Debug 启动入口和演示数据只在 `DEBUG` 编译条件下存在
- 正式好友版仍需满足产品计划中的身份隔离、条款修订、到期规则、争议出口和双阶段兑现发布门槛
