import Foundation
import SwiftData
import CryptoKit

enum StudyContractPartnerResponse: String {
    case pending
    case accepted
    case declined
    case changeRequested
}

enum StudyContractStatus: String, CaseIterable {
    case awaitingPartner
    case active
    case submitted
    case succeeded
    case failed
    case disputed
    case fulfilled
    case cancelled

    var title: String {
        switch self {
        case .awaitingPartner: "待对方确认"
        case .active: "进行中"
        case .submitted: "待对方验收"
        case .succeeded: "已完成 · 待兑现奖励"
        case .failed: "未完成 · 待兑现约定"
        case .disputed: "存在争议"
        case .fulfilled: "已兑现"
        case .cancelled: "已取消"
        }
    }
}

@Model
final class StudyContract {
    var id: UUID
    var title: String
    var ownerName: String
    var partnerName: String
    var commitment: String
    var successCriteria: String
    var successReward: String
    var failureCommitment: String
    var deadline: Date
    var targetMinutes: Int
    var baselineMinutes: Int
    var statusRaw: String
    var submissionNote: String
    var submissionEvidenceTypeRaw: String = "说明"
    @Attribute(.externalStorage) var evidenceImageData: Data?
    var evidenceIsPrivate: Bool = true
    var reviewNote: String
    var createdAt: Date
    var acceptedAt: Date?
    var submittedAt: Date?
    var resolvedAt: Date?
    var fulfilledAt: Date?
    var contractVersion: Int = 1
    var termsFingerprint: String = ""
    var partnerResponseRaw: String = StudyContractPartnerResponse.pending.rawValue
    var partnerResponseNote: String = ""
    var respondedAt: Date?
    var extensionRequestedAt: Date?
    var extensionOriginalDeadline: Date?
    var extensionProposedDeadline: Date?
    var extensionReason: String = ""
    var extensionAcceptedAt: Date?
    var extensionDeclinedAt: Date?
    var fulfillmentMarkedAt: Date?
    var fulfillmentConfirmedAt: Date?
    var direction: Direction?

    init(
        id: UUID = UUID(),
        title: String,
        ownerName: String,
        partnerName: String,
        commitment: String,
        successCriteria: String,
        successReward: String,
        failureCommitment: String,
        deadline: Date,
        targetMinutes: Int,
        direction: Direction? = nil
    ) {
        self.id = id
        self.title = title
        self.ownerName = ownerName
        self.partnerName = partnerName
        self.commitment = commitment
        self.successCriteria = successCriteria
        self.successReward = successReward
        self.failureCommitment = failureCommitment
        self.deadline = deadline
        self.targetMinutes = targetMinutes
        self.baselineMinutes = direction?.totalMinutes ?? 0
        self.statusRaw = StudyContractStatus.awaitingPartner.rawValue
        self.submissionNote = ""
        self.submissionEvidenceTypeRaw = "说明"
        self.evidenceImageData = nil
        self.evidenceIsPrivate = true
        self.reviewNote = ""
        self.createdAt = Date()
        self.contractVersion = 1
        self.partnerResponseRaw = StudyContractPartnerResponse.pending.rawValue
        self.partnerResponseNote = ""
        self.direction = direction
        self.termsFingerprint = calculatedTermsFingerprint
    }

    var status: StudyContractStatus {
        get { StudyContractStatus(rawValue: statusRaw) ?? .awaitingPartner }
        set { statusRaw = newValue.rawValue }
    }

    var partnerResponse: StudyContractPartnerResponse {
        get { StudyContractPartnerResponse(rawValue: partnerResponseRaw) ?? .pending }
        set { partnerResponseRaw = newValue.rawValue }
    }

    var calculatedTermsFingerprint: String {
        let payload = [
            title,
            ownerName,
            partnerName,
            commitment,
            successCriteria,
            successReward,
            failureCommitment,
            String(Int(deadline.timeIntervalSince1970)),
            String(targetMinutes),
            direction?.id.uuidString ?? ""
        ].joined(separator: "\u{1f}")
        let digest = SHA256.hash(data: Data(payload.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    var displayedTermsFingerprint: String {
        String((termsFingerprint.isEmpty ? calculatedTermsFingerprint : termsFingerprint).prefix(10)).uppercased()
    }

    var hasPendingExtension: Bool {
        extensionRequestedAt != nil &&
        extensionProposedDeadline != nil &&
        extensionAcceptedAt == nil &&
        extensionDeclinedAt == nil
    }

    var investedMinutes: Int {
        max((direction?.totalMinutes ?? baselineMinutes) - baselineMinutes, 0)
    }

    var progress: Double {
        guard targetMinutes > 0 else { return 0 }
        return min(Double(investedMinutes) / Double(targetMinutes), 1)
    }

    var isOverdue: Bool {
        deadline < Date() && status == .active
    }

    var nextActionText: String {
        switch status {
        case .awaitingPartner:
            partnerResponse == .changeRequested ? "轮到 \(ownerName) 根据建议修改并发出新版本" : "请把手机交给 \(partnerName) 阅读并回应"
        case .active:
            hasPendingExtension ? "轮到 \(partnerName) 回应延期申请" : (isOverdue ? "已到期，轮到 \(ownerName) 提交或认定未完成" : "轮到 \(ownerName) 执行并提交成果")
        case .submitted: "请把手机交给 \(partnerName) 验收"
        case .succeeded:
            fulfillmentMarkedAt == nil ? "\(partnerName) 需要兑现完成奖励" : "轮到 \(ownerName) 确认已收到奖励"
        case .failed:
            fulfillmentMarkedAt == nil ? "\(ownerName) 需要兑现未完成约定" : "轮到 \(partnerName) 确认已收到约定"
        case .disputed: "双方线下协商新的确认结果"
        case .fulfilled: "已闭环，可以一起复盘"
        case .cancelled: "契约已取消"
        }
    }

    var obligationTitle: String? {
        switch status {
        case .succeeded:
            "\(partnerName) 为 \(ownerName) 兑现"
        case .failed:
            "\(ownerName) 为 \(partnerName) 兑现"
        default:
            nil
        }
    }

    var obligationText: String? {
        switch status {
        case .succeeded: successReward
        case .failed: failureCommitment
        default: nil
        }
    }

    var shareText: String {
        """
        LoopDo 共学契约：\(title)
        条款版本：v\(contractVersion)（\(displayedTermsFingerprint)）
        \(ownerName) 承诺：\(commitment)
        完成标准：\(successCriteria)
        截止：\(deadline.loopDoDateTimeText)
        完成奖励：\(successReward)
        未完成约定：\(failureCommitment)
        这是一份双方自愿确认的非金钱承诺，不是法律合同。
        """
    }

    func accept(at date: Date = Date()) {
        baselineMinutes = direction?.totalMinutes ?? 0
        termsFingerprint = calculatedTermsFingerprint
        partnerResponse = .accepted
        respondedAt = date
        acceptedAt = date
        status = .active
    }

    func cancel(at date: Date = Date()) {
        status = .cancelled
        resolvedAt = date
    }

    func decline(note: String = "", at date: Date = Date()) {
        partnerResponse = .declined
        partnerResponseNote = note
        respondedAt = date
        cancel(at: date)
    }

    func requestChanges(note: String, at date: Date = Date()) {
        guard status == .awaitingPartner else { return }
        partnerResponse = .changeRequested
        partnerResponseNote = note
        respondedAt = date
    }

    func revise(
        commitment: String,
        successCriteria: String,
        successReward: String,
        failureCommitment: String,
        deadline: Date,
        targetMinutes: Int
    ) {
        guard status == .awaitingPartner, partnerResponse == .changeRequested else { return }
        self.commitment = commitment
        self.successCriteria = successCriteria
        self.successReward = successReward
        self.failureCommitment = failureCommitment
        self.deadline = deadline
        self.targetMinutes = targetMinutes
        contractVersion += 1
        termsFingerprint = calculatedTermsFingerprint
        partnerResponse = .pending
        partnerResponseNote = ""
        respondedAt = nil
        acceptedAt = nil
    }

    func requestExtension(to proposedDeadline: Date, reason: String, at date: Date = Date()) {
        guard status == .active, extensionRequestedAt == nil, proposedDeadline > deadline else { return }
        extensionRequestedAt = date
        extensionOriginalDeadline = deadline
        extensionProposedDeadline = proposedDeadline
        extensionReason = reason
        extensionAcceptedAt = nil
        extensionDeclinedAt = nil
    }

    func acceptExtension(at date: Date = Date()) {
        guard hasPendingExtension, let proposedDeadline = extensionProposedDeadline else { return }
        deadline = proposedDeadline
        extensionAcceptedAt = date
    }

    func declineExtension(at date: Date = Date()) {
        guard hasPendingExtension else { return }
        extensionDeclinedAt = date
    }

    func submit(note: String, at date: Date = Date()) {
        submissionNote = note
        submittedAt = date
        status = .submitted
    }

    func resolve(as result: StudyContractStatus, note: String, at date: Date = Date()) {
        guard [.succeeded, .failed, .disputed].contains(result) else { return }
        reviewNote = note
        resolvedAt = date
        status = result
    }

    func admitFailure(at date: Date = Date()) {
        resolve(as: .failed, note: "\(ownerName) 主动认定未完成", at: date)
    }

    func markObligationDelivered(at date: Date = Date()) {
        guard [.succeeded, .failed].contains(status), fulfillmentMarkedAt == nil else { return }
        fulfillmentMarkedAt = date
    }

    func confirmFulfillment(at date: Date = Date()) {
        guard [.succeeded, .failed].contains(status), fulfillmentMarkedAt != nil else { return }
        status = .fulfilled
        fulfilledAt = date
        fulfillmentConfirmedAt = date
    }
}

private struct ProductAnalyticsEvent: Codable {
    let name: String
    let contractId: UUID?
    let createdAt: Date
}

enum ProductAnalytics {
    private static let key = "loopdo.product-events.v1"

    static func track(_ name: String, contractId: UUID? = nil) {
        let defaults = UserDefaults.standard
        let decoder = JSONDecoder()
        let encoder = JSONEncoder()
        var events: [ProductAnalyticsEvent] = []
        if let data = defaults.data(forKey: key),
           let decoded = try? decoder.decode([ProductAnalyticsEvent].self, from: data) {
            events = decoded
        }
        events.append(ProductAnalyticsEvent(name: name, contractId: contractId, createdAt: Date()))
        events = Array(events.suffix(500))
        if let data = try? encoder.encode(events) {
            defaults.set(data, forKey: key)
        }
    }
}

extension Date {
    var loopDoDateTimeText: String {
        formatted(
            .dateTime
                .locale(Locale(identifier: "zh_CN"))
                .year()
                .month()
                .day()
                .hour()
                .minute()
        )
    }
}

#if DEBUG
enum StudyContractDebugSeed {
    @MainActor
    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<StudyContract>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard !existing.contains(where: { $0.title == "七天英语共学" }) else { return }

        let directions = (try? context.fetch(FetchDescriptor<Direction>(sortBy: [SortDescriptor(\.priority)]))) ?? []
        guard let direction = directions.first else { return }

        let contract = StudyContract(
            title: "七天英语共学",
            ownerName: "我",
            partnerName: "小林",
            commitment: "七天内完成英语口语课程第一章，并整理一页复盘笔记。",
            successCriteria: "提交课程完成页和复盘笔记，关联方向累计专注至少 250 分钟。",
            successReward: "陪我去想去的展览，并请我喝一杯咖啡。",
            failureCommitment: "陪小林完成一次两小时的图书馆共学。",
            deadline: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
            targetMinutes: 250,
            direction: direction
        )
        context.insert(contract)
        try? context.save()
    }

    @MainActor
    static func runFullLifecycle(in context: ModelContext) {
        seedIfNeeded(in: context)
        let contracts = (try? context.fetch(FetchDescriptor<StudyContract>())) ?? []
        guard let contract = contracts.first(where: { $0.title == "七天英语共学" }) else { return }

        resetToAwaiting(contract)
        contract.accept()
        contract.submit(note: "已完成课程第一章，并整理了复盘笔记。")
        contract.resolve(as: .succeeded, note: "成果与约定标准一致。")
        contract.markObligationDelivered()
        contract.confirmFulfillment()
        try? context.save()
    }

    @MainActor
    static func resetToAwaiting(in context: ModelContext) {
        seedIfNeeded(in: context)
        let contracts = (try? context.fetch(FetchDescriptor<StudyContract>())) ?? []
        guard let contract = contracts.first(where: { $0.title == "七天英语共学" }) else { return }
        resetToAwaiting(contract)
        try? context.save()
    }

    private static func resetToAwaiting(_ contract: StudyContract) {
        contract.status = .awaitingPartner
        contract.submissionNote = ""
        contract.reviewNote = ""
        contract.acceptedAt = nil
        contract.submittedAt = nil
        contract.resolvedAt = nil
        contract.fulfilledAt = nil
        contract.fulfillmentMarkedAt = nil
        contract.fulfillmentConfirmedAt = nil
        contract.partnerResponse = .pending
        contract.partnerResponseNote = ""
        contract.respondedAt = nil
        contract.extensionRequestedAt = nil
        contract.extensionOriginalDeadline = nil
        contract.extensionProposedDeadline = nil
        contract.extensionReason = ""
        contract.extensionAcceptedAt = nil
        contract.extensionDeclinedAt = nil
    }
}
#endif
