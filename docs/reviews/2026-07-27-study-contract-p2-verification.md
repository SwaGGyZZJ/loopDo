# 共学契约 P2 验证记录

日期：2026-07-27

## 范围

- 伙伴接受、拒绝和建议修改
- 条款版本、SHA-256 短指纹与确认时间
- 发起人根据建议发出新版本
- 一次延期申请、原截止时间、同意或拒绝记录
- 义务方标记兑现与受益方确认收到的双阶段闭环
- 旧 SwiftData 数据迁移

## Xcode 构建

命令：

```bash
xcodebuild -project LoopDo.xcodeproj -scheme LoopDo -sdk iphonesimulator -configuration Debug -derivedDataPath /private/tmp/loopdo-p2-derived CODE_SIGNING_ALLOWED=NO build
```

结果：`BUILD SUCCEEDED`

已知非阻断警告：

- 既有 Timer Preview 的 `@State` 建议改为 `@Previewable`
- 既有 AppIcon 集包含未分配图片

## iPhone 17 模拟器体验

设备：iPhone 17，iOS 26.5。

实际操作通过：

1. 打开待确认的“七天英语共学”
2. 伙伴提交修改建议，详情切换为“轮到发起人修改”
3. 发起人打开预填充修订表单并发出 v2
4. 伙伴确认 v2，详情展示版本、短指纹和双方确认时间
5. 发起人申请延期，伙伴回应前原截止时间仍有效
6. 伙伴同意延期后截止时间更新，延期记录继续展示
7. 发起人主动认定未完成
8. 义务方标记已兑现后，契约仍未关闭，下一步明确指向受益方
9. 受益方确认收到后，契约进入 `fulfilled`

界面检查：

- iPhone 17 竖屏无横向滚动或底部遮挡
- 主状态保持一个主要动作
- 表单使用可见标签，关键操作目标不小于 44pt
- SF Symbols、现有颜色和字体系统保持一致
- destructive 操作保留确认提示
- 深色系统外观和 Accessibility Large 动态字体下，版本、下一步、条款与双方确认信息均可读且无横向截断

## 持久化与迁移

最终只读检查 SwiftData SQLite：

```text
title=七天英语共学
status=fulfilled
version=2
partnerResponse=accepted
fulfillmentMarkedAt=true
fulfillmentConfirmedAt=true
fulfilledAt=true
```

在保留既有契约数据的情况下重新安装并启动最终构建，数据库成功新增 `ZEXTENSIONORIGINALDEADLINE`，既有 v2 已兑现记录未丢失，应用未进入临时恢复存储。

## 结论

P2 本机远程化前置闭环通过。当前仍不是远程好友版；发布远程 MVP 前需要 CloudKit 独立身份、CKShare 邀请、远程通知、离线冲突合并与独立事件历史。
