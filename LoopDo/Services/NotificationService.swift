import Foundation
import UserNotifications
import AudioToolbox
import UIKit
import AVFoundation

struct NotificationService {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func schedulePomodoroEnd(directionName: String, minutes: Int, endsAt: Date) {
        let content = UNMutableNotificationContent()
        content.title = "番茄钟到点了"
        content.body = "\(directionName) \(minutes)分钟完成了，来复盘吧"
        content.sound = .default

        let interval = max(endsAt.timeIntervalSince(Date()) + 1, 1)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: "pomodoro-end-\(UUID().uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancelPomodoroNotifications() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests.map(\.identifier).filter { $0.hasPrefix("pomodoro-end-") }
            if !ids.isEmpty {
                center.removePendingNotificationRequests(withIdentifiers: ids)
            }
        }
    }

    static func scheduleStudyContractDeadline(
        contractId: UUID,
        title: String,
        partnerName: String,
        deadline: Date
    ) {
        requestPermission()
        cancelStudyContractNotifications(contractId: contractId)
        let center = UNUserNotificationCenter.current()
        let reminders: [(suffix: String, date: Date, body: String)] = [
            ("day-before", deadline.addingTimeInterval(-24 * 60 * 60), "「\(title)」明天到期，记得整理成果并让 \(partnerName) 验收。"),
            ("deadline", deadline, "「\(title)」已到期，提交成果或共同确认下一步。")
        ]

        for reminder in reminders where reminder.date > Date() {
            let content = UNMutableNotificationContent()
            content.title = "共学契约提醒"
            content.body = reminder.body
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: max(reminder.date.timeIntervalSinceNow, 1),
                repeats: false
            )
            center.add(
                UNNotificationRequest(
                    identifier: "study-contract-\(contractId.uuidString)-\(reminder.suffix)",
                    content: content,
                    trigger: trigger
                )
            )
        }
    }

    static func scheduleStudyContractFulfillmentReminder(
        contractId: UUID,
        title: String,
        obligation: String
    ) {
        let content = UNMutableNotificationContent()
        content.title = "别忘了把承诺走完"
        content.body = "「\(title)」待兑现：\(obligation)"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 24 * 60 * 60, repeats: false)
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(
                identifier: "study-contract-\(contractId.uuidString)-fulfillment",
                content: content,
                trigger: trigger
            )
        )
    }

    static func cancelStudyContractNotifications(contractId: UUID) {
        let prefix = "study-contract-\(contractId.uuidString)-"
        let center = UNUserNotificationCenter.current()
        let identifiers = ["day-before", "deadline", "fulfillment"].map { prefix + $0 }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        center.removeDeliveredNotifications(withIdentifiers: identifiers)
    }

    static func playChime() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, options: [.duckOthers])
            try session.setActive(true)
            
            let player = AVAudioPlayerNode()
            let engine = AVAudioEngine()
            engine.attach(player)
            let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            
            try engine.start()
            
            let sampleRate = 44100.0
            let duration = 0.3
            let frequency = 800.0
            let frameCount = AVAudioFrameCount(sampleRate * duration)
            let buffer = AVAudioPCMBuffer(pcmFormat: format!, frameCapacity: frameCount)!
            buffer.frameLength = frameCount
            let channels = Int(buffer.format.channelCount)
            for ch in 0..<channels {
                for i in 0..<Int(frameCount) {
                    let t = Double(i) / sampleRate
                    let envelope = 1.0 - t / duration
                    buffer.floatChannelData?[ch][i] = Float(sin(2.0 * .pi * frequency * t) * envelope * 0.3)
                }
            }
            player.scheduleBuffer(buffer, at: nil, options: [.interrupts]) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    engine.stop()
                    try? session.setActive(false, options: .notifyOthersOnDeactivation)
                }
            }
            player.play()
        } catch {
            AudioServicesPlaySystemSound(1306)
        }
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
