import Foundation
import SwiftData
import SwiftUI

@Observable
final class TimerViewModel {
    var status: TimerStatus = .idle
    var remainingSeconds: Int = 25 * 60
    var durationMinutes: Int = 25
    var endsAt: Date?
    var restRemainingSeconds: Int = 5 * 60
    var restEndsAt: Date?
    var selectedDirectionId: UUID?
    var activeSessionId: UUID?
    var activeTaskId: UUID?
    var restoredPendingReview = false
    private var timer: Timer?
    private static let snapshotKey = "loopdo.timer-session.v1"

    enum TimerStatus: String {
        case idle, running, paused, elapsed, rest
    }

    private struct Snapshot: Codable {
        let statusRaw: String
        let remainingSeconds: Int
        let durationMinutes: Int
        let endsAt: Date?
        let restRemainingSeconds: Int
        let restEndsAt: Date?
        let selectedDirectionId: UUID?
        let activeSessionId: UUID?
        let activeTaskId: UUID?
    }

    init() {
        restore()
        let restoredStatus = status
        syncWithClock(playFeedback: false)
        if status != .idle && status != .rest && activeSessionId == nil {
            activeSessionId = UUID()
            persist()
        }
        restoredPendingReview = status == .elapsed && restoredStatus != .idle
    }

    func start(direction: Direction?) {
        if status == .elapsed { return }
        if status == .idle {
            activeSessionId = UUID()
        }
        selectedDirectionId = direction?.id
        let now = Date()
        status = .running
        endsAt = now.addingTimeInterval(TimeInterval(remainingSeconds))
        persist()
        startTicking()
        if let dirName = direction?.name {
            NotificationService.schedulePomodoroEnd(directionName: dirName, minutes: durationMinutes, endsAt: endsAt!)
        }
    }

    func pause() {
        syncWithClock()
        status = .paused
        endsAt = nil
        stopTicking()
        persist()
        NotificationService.cancelPomodoroNotifications()
    }

    func reset(minutes: Int) {
        durationMinutes = minutes
        remainingSeconds = minutes * 60
        status = .idle
        endsAt = nil
        activeSessionId = nil
        activeTaskId = nil
        restoredPendingReview = false
        stopTicking()
        persist()
        NotificationService.cancelPomodoroNotifications()
    }

    func startRest() {
        status = .rest
        restRemainingSeconds = 5 * 60
        restEndsAt = Date().addingTimeInterval(TimeInterval(restRemainingSeconds))
        persist()
        startTicking()
    }

    func skipRest() {
        status = .idle
        restEndsAt = nil
        stopTicking()
        reset(minutes: durationMinutes)
    }

    func syncWithClock(playFeedback: Bool = true) {
        if status == .running, let endsAt {
            let remaining = Int(ceil(endsAt.timeIntervalSince(Date())))
            if remaining <= 0 {
                remainingSeconds = 0
                status = .elapsed
                if playFeedback {
                    NotificationService.playChime()
                }
                self.endsAt = nil
                stopTicking()
                persist()
            } else {
                remainingSeconds = remaining
            }
        } else if status == .rest, let restEndsAt {
            let remaining = Int(ceil(restEndsAt.timeIntervalSince(Date())))
            if remaining <= 0 {
                restRemainingSeconds = 0
                status = .idle
                self.restEndsAt = nil
                stopTicking()
                reset(minutes: durationMinutes)
                if playFeedback {
                    NotificationService.playChime()
                }
            } else {
                restRemainingSeconds = remaining
            }
        }
    }

    func progress() -> Double {
        let total = durationMinutes * 60
        guard total > 0 else { return 0 }
        let elapsed = total - remainingSeconds
        return min(max(Double(elapsed) / Double(total), 0), 1)
    }

    func formattedTime() -> String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    func startButtonTitle() -> String {
        switch status {
        case .running: "暂停"
        case .paused: "继续"
        case .elapsed: "复盘"
        case .rest: "跳过休息"
        case .idle: "开始"
        }
    }

    var actualElapsedMinutes: Int {
        if status == .elapsed {
            return durationMinutes
        }
        let elapsedSeconds = max(durationMinutes * 60 - remainingSeconds, 0)
        return max(Int(ceil(Double(elapsedSeconds) / 60)), 1)
    }

    static func clearPersistedSession() {
        UserDefaults.standard.removeObject(forKey: snapshotKey)
    }

    #if DEBUG
    func seedElapsedSession(directionId: UUID) {
        status = .elapsed
        remainingSeconds = 0
        durationMinutes = 25
        endsAt = nil
        selectedDirectionId = directionId
        activeSessionId = UUID()
        restoredPendingReview = true
        persist()
    }
    #endif

    private func startTicking() {
        stopTicking()
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.syncWithClock()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func stopTicking() {
        timer?.invalidate()
        timer = nil
    }

    private func persist() {
        let snapshot = Snapshot(
            statusRaw: status.rawValue,
            remainingSeconds: remainingSeconds,
            durationMinutes: durationMinutes,
            endsAt: endsAt,
            restRemainingSeconds: restRemainingSeconds,
            restEndsAt: restEndsAt,
            selectedDirectionId: selectedDirectionId,
            activeSessionId: activeSessionId,
            activeTaskId: activeTaskId
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: Self.snapshotKey)
        }
    }

    private func restore() {
        guard
            let data = UserDefaults.standard.data(forKey: Self.snapshotKey),
            let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return }

        status = TimerStatus(rawValue: snapshot.statusRaw) ?? .idle
        remainingSeconds = snapshot.remainingSeconds
        durationMinutes = snapshot.durationMinutes
        endsAt = snapshot.endsAt
        restRemainingSeconds = snapshot.restRemainingSeconds
        restEndsAt = snapshot.restEndsAt
        selectedDirectionId = snapshot.selectedDirectionId
        activeSessionId = snapshot.activeSessionId
        activeTaskId = snapshot.activeTaskId

        if status == .running {
            startTicking()
        } else if status == .rest {
            startTicking()
        }
    }
}
