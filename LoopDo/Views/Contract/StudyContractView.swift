import SwiftUI
import SwiftData
import PhotosUI

struct StudyContractListView: View {
    @Query(sort: \StudyContract.createdAt, order: .reverse) private var contracts: [StudyContract]
    @State private var showCreate = false
    @State private var showDebugDetail = false

    private var openContracts: [StudyContract] {
        contracts.filter { ![.fulfilled, .cancelled].contains($0.status) }
    }

    private var closedContracts: [StudyContract] {
        contracts.filter { [.fulfilled, .cancelled].contains($0.status) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Study pact")
                        .font(AppFont.micro)
                        .foregroundStyle(Color.muted)
                        .textCase(.uppercase)
                    Text("共学契约")
                        .font(AppFont.h2)
                        .foregroundStyle(Color.ink)
                    Text("把目标、验收和现实兑现写清楚，让承诺有人见证。")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Label("同机体验版", systemImage: "iphone.gen2")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.accent)
                }

                if contracts.isEmpty {
                    emptyState
                } else {
                    contractSection(title: "进行中的契约", contracts: openContracts)
                    if !closedContracts.isEmpty {
                        contractSection(title: "历史契约", contracts: closedContracts)
                    }
                }
            }
            .padding(AppSpacing.l)
        }
        .background(Color.paper)
        .navigationTitle("")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreate = true
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("创建共学契约")
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateStudyContractSheet()
        }
        .navigationDestination(isPresented: $showDebugDetail) {
            if let contract = contracts.first {
                StudyContractDetailView(contract: contract)
            }
        }
        .onAppear {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-openStudyContractCreate") ||
                ProcessInfo.processInfo.environment["LOOPDO_OPEN_STUDY_CONTRACT_CREATE"] == "1" {
                showCreate = true
            }
            if ProcessInfo.processInfo.environment["LOOPDO_OPEN_STUDY_CONTRACT_DETAIL"] == "1" {
                showDebugDetail = true
            }
            #endif
        }
    }

    private var emptyState: some View {
        VStack(spacing: AppSpacing.m) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 42))
                .foregroundStyle(Color.accent)
                .accessibilityHidden(true)
            Text("一起认真完成一件事")
                .font(AppFont.h3)
                .foregroundStyle(Color.ink)
            Text("你们共同设置目标、期限、奖励与未完成约定。第一版采用本机共同确认，不涉及现金。")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                showCreate = true
            } label: {
                Text("创建第一份契约")
                    .font(AppFont.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.ink)
                    .foregroundStyle(Color.paper)
                    .cornerRadius(10)
            }
            .accessibilityHint("创建一份需要朋友共同确认的非金钱承诺")
        }
        .padding(AppSpacing.l)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private func contractSection(title: String, contracts: [StudyContract]) -> some View {
        if !contracts.isEmpty {
            VStack(alignment: .leading, spacing: AppSpacing.s) {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.ink)

                ForEach(contracts) { contract in
                    NavigationLink {
                        StudyContractDetailView(contract: contract)
                    } label: {
                        StudyContractRow(contract: contract)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct StudyContractRow: View {
    let contract: StudyContract

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(contract.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.ink)
                        .lineLimit(2)
                    Text("\(contract.ownerName) × \(contract.partnerName)")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.muted)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.muted)
                    .accessibilityHidden(true)
            }

            ContractStatusLabel(contract: contract)
            Label(contract.nextActionText, systemImage: "arrow.right.circle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.accent)

            if [.active, .submitted].contains(contract.status) {
                ProgressView(value: contract.progress)
                    .tint(Color.accent)
                HStack {
                    Text("已投入 \(contract.investedMinutes)/\(contract.targetMinutes) 分钟")
                    Spacer()
                    Text(contract.deadline, style: .relative)
                }
                .font(.system(size: 14))
                .foregroundStyle(Color.muted)
            }
        }
        .padding(AppSpacing.m)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}

struct ContractStatusLabel: View {
    let contract: StudyContract

    var body: some View {
        Label(statusText, systemImage: statusIcon)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(statusColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(statusColor.opacity(0.1))
            .clipShape(Capsule())
    }

    private var statusText: String {
        contract.isOverdue ? "已到期 · 等待提交" : contract.status.title
    }

    private var statusIcon: String {
        switch contract.status {
        case .awaitingPartner: "signature"
        case .active: contract.isOverdue ? "clock.badge.exclamationmark" : "clock"
        case .submitted: "doc.text.magnifyingglass"
        case .succeeded: "checkmark.seal"
        case .failed: "arrow.uturn.left.circle"
        case .disputed: "exclamationmark.bubble"
        case .fulfilled: "checkmark.circle.fill"
        case .cancelled: "xmark.circle"
        }
    }

    private var statusColor: Color {
        switch contract.status {
        case .succeeded, .fulfilled: Color.green
        case .failed, .disputed, .cancelled: Color.accent
        default: Color.ink
        }
    }
}

struct StudyContractDetailView: View {
    @Environment(\.modelContext) private var context
    let contract: StudyContract
    @State private var showAcceptConfirmation = false
    @State private var showCancelConfirmation = false
    @State private var showDeclineConfirmation = false
    @State private var showFailureConfirmation = false
    @State private var showDeliveryConfirmation = false
    @State private var showReceiptConfirmation = false
    @State private var showSubmission = false
    @State private var showReview = false
    @State private var showChangeRequest = false
    @State private var showRevision = false
    @State private var showExtension = false
    @State private var saveError = false

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.l) {
                    VStack(alignment: .leading, spacing: AppSpacing.s) {
                        ContractStatusLabel(contract: contract)
                        Text(contract.title)
                            .font(AppFont.h2)
                            .foregroundStyle(Color.ink)
                        Text("\(contract.ownerName) 与 \(contract.partnerName)")
                            .font(AppFont.caption)
                            .foregroundStyle(Color.muted)
                        Label("条款 v\(contract.contractVersion) · \(contract.displayedTermsFingerprint)", systemImage: "checkmark.shield")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.muted)
                        Label("同机体验版 · 双方在同一台设备确认", systemImage: "iphone.gen2")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.accent)
                    }

                    Label(contract.nextActionText, systemImage: "arrow.right.circle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.accent)
                        .padding(AppSpacing.m)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.accentBg)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    if [.active, .submitted].contains(contract.status) {
                        progressCard
                    }

                    termsCard

                    if contract.extensionRequestedAt != nil {
                        extensionCard
                    }

                    if !contract.submissionNote.isEmpty {
                        evidenceCard
                    }

                    if !contract.reviewNote.isEmpty {
                        textCard(title: "验收说明", text: contract.reviewNote, icon: "checkmark.bubble")
                    }

                    if let title = contract.obligationTitle, let text = contract.obligationText {
                        obligationCard(title: title, text: text)
                    }

                    actionArea

                    ShareLink(item: contract.shareText) {
                        Label("分享契约条款", systemImage: "square.and.arrow.up")
                            .font(AppFont.caption)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(Color.accent)
                    }

                    Text("分享内容只包含契约条款，不包含提交证据。证据默认仅保存在本机。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)

                    Text("LoopDo 记录双方自愿承诺和确认过程，不提供法律合同、现金托管或现实争议仲裁。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .id("contract-detail-bottom")
                }
                .padding(AppSpacing.l)
            }
            .onAppear {
                #if DEBUG
                if ProcessInfo.processInfo.environment["LOOPDO_SCROLL_STUDY_CONTRACT_BOTTOM"] == "1" {
                    Task {
                        try? await Task.sleep(nanoseconds: 400_000_000)
                        proxy.scrollTo("contract-detail-bottom", anchor: .bottom)
                    }
                }
                #endif
            }
        }
        .background(Color.paper)
        .navigationTitle("")
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showSubmission) {
            ContractSubmissionSheet(contract: contract)
        }
        .sheet(isPresented: $showReview) {
            ContractReviewSheet(contract: contract)
        }
        .sheet(isPresented: $showChangeRequest) {
            ContractChangeRequestSheet(contract: contract)
        }
        .sheet(isPresented: $showRevision) {
            ContractRevisionSheet(contract: contract)
        }
        .sheet(isPresented: $showExtension) {
            ContractExtensionSheet(contract: contract)
        }
        .alert("\(contract.partnerName) 确认签署？", isPresented: $showAcceptConfirmation) {
            Button("暂不确认", role: .cancel) {}
            Button("确认并开始") { acceptContract() }
        } message: {
            Text("你将确认条款 v\(contract.contractVersion)（\(contract.displayedTermsFingerprint)）。确认后不可单方修改。")
        }
        .alert("拒绝这份契约？", isPresented: $showDeclineConfirmation) {
            Button("继续阅读", role: .cancel) {}
            Button("拒绝契约", role: .destructive) {
                contract.decline()
                if save() {
                    ProductAnalytics.track("contract_declined", contractId: contract.id)
                }
            }
        } message: {
            Text("拒绝后契约会进入历史记录，不会开始计时或发送提醒。")
        }
        .alert("取消这份契约？", isPresented: $showCancelConfirmation) {
            Button("保留", role: .cancel) {}
            Button("取消契约", role: .destructive) {
                contract.cancel()
                if save() {
                    NotificationService.cancelStudyContractNotifications(contractId: contract.id)
                    ProductAnalytics.track("contract_cancelled", contractId: contract.id)
                }
            }
        } message: {
            Text("本机 MVP 会保留取消记录。")
        }
        .alert("主动认定未完成？", isPresented: $showFailureConfirmation) {
            Button("继续努力", role: .cancel) {}
            Button("认定未完成", role: .destructive) {
                contract.admitFailure()
                if save() {
                    scheduleResolutionEffects(for: .failed)
                }
            }
        } message: {
            Text("确认后将进入“兑现未完成约定”阶段。双方仍可自愿协商退出或重新约定。")
        }
        .alert("确认已经兑现？", isPresented: $showDeliveryConfirmation) {
            Button("还没有", role: .cancel) {}
            Button("标记已兑现") {
                contract.markObligationDelivered()
                if save() {
                    ProductAnalytics.track("contract_fulfillment_marked", contractId: contract.id)
                }
            }
        } message: {
            Text("这一步由义务方操作，之后仍需受益方确认已收到，契约才会闭环。")
        }
        .alert("确认已经收到？", isPresented: $showReceiptConfirmation) {
            Button("尚未收到", role: .cancel) {}
            Button("确认收到") {
                contract.confirmFulfillment()
                if save() {
                    NotificationService.cancelStudyContractNotifications(contractId: contract.id)
                    ProductAnalytics.track("contract_fulfilled", contractId: contract.id)
                }
            }
        } message: {
            Text("这一步由受益方操作。确认后契约将进入已兑现历史。")
        }
        .alert("暂时无法保存", isPresented: $saveError) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("本次操作尚未生效，原契约状态仍保留，请稍后重试。")
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            HStack {
                Text("契约投入")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.ink)
                Spacer()
                Text("\(Int(contract.progress * 100))%")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.accent)
            }
            ProgressView(value: contract.progress)
                .tint(Color.accent)
            Text("\(contract.direction?.name ?? "未关联方向") · \(contract.investedMinutes)/\(contract.targetMinutes) 分钟")
                .font(AppFont.caption)
                .foregroundStyle(Color.muted)
            Text("投入分钟是过程证据，是否完成仍以双方写下的验收标准为准。")
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
                .fixedSize(horizontal: false, vertical: true)
            Label {
                Text("截止 \(contract.deadline.loopDoDateTimeText)")
            } icon: {
                Image(systemName: contract.isOverdue ? "clock.badge.exclamationmark" : "calendar")
            }
            .font(AppFont.caption)
            .foregroundStyle(contract.isOverdue ? Color.accent : Color.muted)
        }
        .padding(AppSpacing.m)
        .background(Color.accentBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var termsCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            Text("双方确认的条款")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)
            termRow(title: "\(contract.ownerName) 承诺", text: contract.commitment, icon: "target")
            termRow(title: "完成标准", text: contract.successCriteria, icon: "checklist.checked")
            termRow(title: "完成后", text: "\(contract.partnerName)：\(contract.successReward)", icon: "gift")
            termRow(title: "未完成", text: "\(contract.ownerName)：\(contract.failureCommitment)", icon: "arrow.uturn.left")

            Divider()

            HStack {
                Label("\(contract.ownerName) 已确认", systemImage: "checkmark.seal.fill")
                Spacer()
                if contract.acceptedAt != nil {
                    Label("\(contract.partnerName) 已确认", systemImage: "checkmark.seal.fill")
                } else {
                    Label("\(contract.partnerName) 待确认", systemImage: "signature")
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(contract.acceptedAt != nil ? Color.green : Color.muted)

            if let acceptedAt = contract.acceptedAt {
                Text("双方确认于 \(acceptedAt.loopDoDateTimeText) · 条款 v\(contract.contractVersion)")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            } else if contract.partnerResponse == .changeRequested {
                Label("\(contract.partnerName) 建议修改：\(contract.partnerResponseNote)", systemImage: "text.bubble")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.accent)
            }
        }
        .padding(AppSpacing.m)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var extensionCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Label("延期记录", systemImage: "calendar.badge.clock")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)
            if let originalDeadline = contract.extensionOriginalDeadline {
                Text("原截止 \(originalDeadline.loopDoDateTimeText)")
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }
            if let proposedDeadline = contract.extensionProposedDeadline {
                Text("申请延至 \(proposedDeadline.loopDoDateTimeText)")
                    .font(AppFont.body)
                    .foregroundStyle(Color.ink)
            }
            if !contract.extensionReason.isEmpty {
                Text(contract.extensionReason)
                    .font(AppFont.caption)
                    .foregroundStyle(Color.muted)
            }
            if let acceptedAt = contract.extensionAcceptedAt {
                Label("双方已于 \(acceptedAt.loopDoDateTimeText) 同意", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Color.green)
            } else if let declinedAt = contract.extensionDeclinedAt {
                Label("\(contract.partnerName) 于 \(declinedAt.loopDoDateTimeText) 未同意", systemImage: "xmark.circle")
                    .foregroundStyle(Color.accent)
            } else {
                Label("等待 \(contract.partnerName) 回应，原截止时间仍有效", systemImage: "hourglass")
                    .foregroundStyle(Color.accent)
            }
        }
        .font(.system(size: 13, weight: .semibold))
        .padding(AppSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func termRow(title: String, text: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: AppSpacing.s) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundStyle(Color.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.muted)
                Text(text)
                    .font(AppFont.body)
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func textCard(title: String, text: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Label(title, systemImage: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)
            Text(text)
                .font(AppFont.body)
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.m)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var evidenceCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Label("成果证据 · \(contract.submissionEvidenceTypeRaw)", systemImage: "doc.text")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)
            if contract.submissionEvidenceTypeRaw == "链接",
               let url = URL(string: contract.submissionNote),
               ["http", "https"].contains(url.scheme?.lowercased() ?? "") {
                Link(contract.submissionNote, destination: url)
                    .font(AppFont.body)
            } else {
                Text(contract.submissionNote)
                    .font(AppFont.body)
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let data = contract.evidenceImageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .accessibilityLabel("提交的图片证据")
            }
            Label("仅本机可见，不随条款分享", systemImage: "lock.fill")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.muted)
        }
        .padding(AppSpacing.m)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func obligationCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Label(title, systemImage: "hand.raised.fingers.spread")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)
            Text(text)
                .font(AppFont.h3)
                .foregroundStyle(Color.accent)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private var actionArea: some View {
        switch contract.status {
        case .awaitingPartner:
            if contract.partnerResponse == .changeRequested {
                primaryButton("\(contract.ownerName) 修改并发出 v\(contract.contractVersion + 1)", icon: "pencil.line") {
                    showRevision = true
                }
                secondaryButton("双方同意取消契约", role: .destructive) {
                    showCancelConfirmation = true
                }
            } else {
                primaryButton("\(contract.partnerName) 确认 v\(contract.contractVersion)", icon: "signature") {
                    showAcceptConfirmation = true
                }
                secondaryButton("\(contract.partnerName) 建议修改") {
                    showChangeRequest = true
                }
                secondaryButton("\(contract.partnerName) 拒绝契约", role: .destructive) {
                    showDeclineConfirmation = true
                }
            }
        case .active:
            if contract.hasPendingExtension {
                primaryButton("\(contract.partnerName) 同意延期", icon: "calendar.badge.checkmark") {
                    acceptExtension()
                }
                secondaryButton("\(contract.partnerName) 不同意延期", role: .destructive) {
                    contract.declineExtension()
                    if save() {
                        ProductAnalytics.track("contract_extension_declined", contractId: contract.id)
                    }
                }
            } else {
                primaryButton("\(contract.ownerName) 提交成果", icon: "paperplane") {
                    showSubmission = true
                }
                if contract.extensionRequestedAt == nil {
                    secondaryButton("\(contract.ownerName) 申请延期") {
                        showExtension = true
                    }
                }
                secondaryButton("\(contract.ownerName) 主动认定未完成", role: .destructive) {
                    showFailureConfirmation = true
                }
            }
            ShareLink(item: "提醒：\(contract.ownerName) 与 \(contract.partnerName) 的共学契约「\(contract.title)」将在 \(contract.deadline.loopDoDateTimeText) 截止。一起轻轻提醒，不施压。") {
                Label("给伙伴发个轻提醒", systemImage: "bell.badge")
                    .font(AppFont.caption)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            secondaryButton("双方同意取消契约", role: .destructive) {
                showCancelConfirmation = true
            }
        case .submitted:
            primaryButton("\(contract.partnerName) 开始验收", icon: "doc.text.magnifyingglass") {
                showReview = true
            }
            ShareLink(item: "提醒：共学契约「\(contract.title)」已有成果等待 \(contract.partnerName) 验收。请按共同标准查看，不只看投入分钟。") {
                Label("提醒伙伴验收", systemImage: "bell.badge")
                    .font(AppFont.caption)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        case .succeeded, .failed:
            if contract.fulfillmentMarkedAt == nil {
                primaryButton("\(obligationPartyName) 标记已兑现", icon: "shippingbox.and.arrow.backward") {
                    showDeliveryConfirmation = true
                }
            } else {
                textCard(
                    title: "\(obligationPartyName) 已标记兑现",
                    text: "\(contract.fulfillmentMarkedAt?.loopDoDateTimeText ?? "等待确认") · 仍需 \(beneficiaryName) 确认收到",
                    icon: "clock.badge.checkmark"
                )
                primaryButton("\(beneficiaryName) 确认已收到", icon: "checkmark.circle") {
                    showReceiptConfirmation = true
                }
            }
        case .disputed:
            textCard(title: "请双方线下协商", text: "LoopDo 不替双方裁决。协商一致后，可以重新验收或共同取消。", icon: "person.2.wave.2")
            primaryButton("协商后重新验收", icon: "arrow.triangle.2.circlepath") {
                showReview = true
            }
            secondaryButton("双方同意取消契约", role: .destructive) {
                showCancelConfirmation = true
            }
        case .fulfilled:
            textCard(
                title: "这份契约已经闭环",
                text: contract.fulfilledAt?.loopDoDateTimeText ?? "双方已确认兑现",
                icon: "checkmark.seal.fill"
            )
        case .cancelled:
            EmptyView()
        }
    }

    private var obligationPartyName: String {
        contract.status == .succeeded ? contract.partnerName : contract.ownerName
    }

    private var beneficiaryName: String {
        contract.status == .succeeded ? contract.ownerName : contract.partnerName
    }

    private func primaryButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(AppFont.body)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.ink)
                .foregroundStyle(Color.paper)
                .cornerRadius(10)
        }
    }

    private func secondaryButton(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            Text(title)
                .font(AppFont.caption)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
    }

    private func acceptContract() {
        contract.accept()
        if save() {
            NotificationService.scheduleStudyContractDeadline(
                contractId: contract.id,
                title: contract.title,
                partnerName: contract.partnerName,
                deadline: contract.deadline
            )
            ProductAnalytics.track("contract_accepted", contractId: contract.id)
        }
    }

    private func acceptExtension() {
        contract.acceptExtension()
        if save() {
            NotificationService.cancelStudyContractNotifications(contractId: contract.id)
            NotificationService.scheduleStudyContractDeadline(
                contractId: contract.id,
                title: contract.title,
                partnerName: contract.partnerName,
                deadline: contract.deadline
            )
            ProductAnalytics.track("contract_extension_accepted", contractId: contract.id)
        }
    }

    @discardableResult
    private func save() -> Bool {
        do {
            try context.save()
            return true
        } catch {
            context.rollback()
            saveError = true
            return false
        }
    }

    private func scheduleResolutionEffects(for result: StudyContractStatus) {
        NotificationService.cancelStudyContractNotifications(contractId: contract.id)
        NotificationService.scheduleStudyContractFulfillmentReminder(
            contractId: contract.id,
            title: contract.title,
            obligation: result == .succeeded ? contract.successReward : contract.failureCommitment
        )
        ProductAnalytics.track("contract_reviewed", contractId: contract.id)
    }
}

private struct ContractChangeRequestSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let contract: StudyContract
    @State private var note = ""
    @State private var saveError = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("请具体说明希望修改的目标、标准、期限或约定", text: $note, axis: .vertical)
                        .lineLimit(4...8)
                } header: {
                    Text("\(contract.partnerName) 的修改建议")
                } footer: {
                    Text("提交后不会直接改动条款。\(contract.ownerName) 修改并发出新版本后，仍需 \(contract.partnerName) 重新确认。")
                }
            }
            .navigationTitle("建议修改")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("提交建议") {
                        contract.requestChanges(note: note.trimmed.prefixString(500))
                        do {
                            try context.save()
                            ProductAnalytics.track("contract_changes_requested", contractId: contract.id)
                            dismiss()
                        } catch {
                            context.rollback()
                            saveError = true
                        }
                    }
                    .disabled(note.trimmed.isEmpty)
                    .fontWeight(.semibold)
                }
            }
            .alert("暂时无法保存建议", isPresented: $saveError) {
                Button("返回修改", role: .cancel) {}
            } message: {
                Text("修改建议尚未生效，请稍后重试。")
            }
        }
    }
}

private struct ContractRevisionSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let contract: StudyContract
    @State private var commitment: String
    @State private var successCriteria: String
    @State private var successReward: String
    @State private var failureCommitment: String
    @State private var deadline: Date
    @State private var targetMinutes: Int
    @State private var saveError = false

    init(contract: StudyContract) {
        self.contract = contract
        _commitment = State(initialValue: contract.commitment)
        _successCriteria = State(initialValue: contract.successCriteria)
        _successReward = State(initialValue: contract.successReward)
        _failureCommitment = State(initialValue: contract.failureCommitment)
        _deadline = State(initialValue: max(contract.deadline, Date().addingTimeInterval(3600)))
        _targetMinutes = State(initialValue: contract.targetMinutes)
    }

    private var canSave: Bool {
        !commitment.trimmed.isEmpty &&
        !successCriteria.trimmed.isEmpty &&
        !successReward.trimmed.isEmpty &&
        !failureCommitment.trimmed.isEmpty &&
        deadline > Date()
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("伙伴建议") {
                    Text(contract.partnerResponseNote)
                        .font(AppFont.body)
                }
                Section("修订为 v\(contract.contractVersion + 1)") {
                    revisionField("承诺", text: $commitment)
                    revisionField("完成标准", text: $successCriteria)
                    revisionField("完成后的约定", text: $successReward)
                    revisionField("未完成时的约定", text: $failureCommitment)
                    Stepper("目标投入 \(targetMinutes) 分钟", value: $targetMinutes, in: 25...10000, step: 25)
                    DatePicker("截止时间", selection: $deadline, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                }
                Section {
                    Text("保存会生成新的条款指纹，并清除旧版本的待确认状态。旧版本未被对方确认，不会开始执行。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                }
            }
            .navigationTitle("修改契约")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("发出新版本") { saveRevision() }
                        .disabled(!canSave)
                        .fontWeight(.semibold)
                }
            }
            .alert("暂时无法保存新版本", isPresented: $saveError) {
                Button("返回修改", role: .cancel) {}
            } message: {
                Text("条款仍保留在修改前的版本，请稍后重试。")
            }
        }
    }

    private func revisionField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.muted)
            TextField(label, text: text, axis: .vertical)
                .lineLimit(2...6)
        }
    }

    private func saveRevision() {
        guard canSave else { return }
        contract.revise(
            commitment: commitment.trimmed.prefixString(500),
            successCriteria: successCriteria.trimmed.prefixString(500),
            successReward: successReward.trimmed.prefixString(500),
            failureCommitment: failureCommitment.trimmed.prefixString(500),
            deadline: deadline,
            targetMinutes: targetMinutes
        )
        do {
            try context.save()
            ProductAnalytics.track("contract_revised", contractId: contract.id)
            dismiss()
        } catch {
            context.rollback()
            saveError = true
        }
    }
}

private struct ContractExtensionSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let contract: StudyContract
    @State private var proposedDeadline: Date
    @State private var reason = ""
    @State private var saveError = false

    init(contract: StudyContract) {
        self.contract = contract
        let base = max(contract.deadline, Date())
        _proposedDeadline = State(initialValue: Calendar.current.date(byAdding: .day, value: 1, to: base) ?? base.addingTimeInterval(86400))
    }

    private var canSave: Bool {
        proposedDeadline > contract.deadline && !reason.trimmed.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("当前截止", value: contract.deadline.loopDoDateTimeText)
                    DatePicker("申请延至", selection: $proposedDeadline, in: contract.deadline..., displayedComponents: [.date, .hourAndMinute])
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                    VStack(alignment: .leading, spacing: 6) {
                        Text("延期原因")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.muted)
                        TextField("说明发生了什么，以及新的完成计划", text: $reason, axis: .vertical)
                            .lineLimit(3...6)
                    }
                } header: {
                    Text("\(contract.ownerName) 申请延期")
                } footer: {
                    Text("在 \(contract.partnerName) 同意前，原截止时间继续有效。延期不会改变承诺、验收标准和成功或未完成约定。")
                }
            }
            .navigationTitle("申请延期")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("提交申请") { saveExtension() }
                        .disabled(!canSave)
                        .fontWeight(.semibold)
                }
            }
            .alert("暂时无法保存延期申请", isPresented: $saveError) {
                Button("返回修改", role: .cancel) {}
            } message: {
                Text("延期申请尚未生效，原截止时间仍有效。")
            }
        }
    }

    private func saveExtension() {
        guard canSave else { return }
        contract.requestExtension(
            to: proposedDeadline,
            reason: reason.trimmed.prefixString(500)
        )
        do {
            try context.save()
            ProductAnalytics.track("contract_extension_requested", contractId: contract.id)
            dismiss()
        } catch {
            context.rollback()
            saveError = true
        }
    }
}

private enum ContractTemplate: String, CaseIterable, Identifiable {
    case custom = "自定义"
    case exam = "备考"
    case fitness = "健身"
    case delivery = "工作交付"
    case sleep = "早睡"

    var id: String { rawValue }

    var draft: (title: String, commitment: String, criteria: String, reward: String, fallback: String, minutes: Int, days: Int)? {
        switch self {
        case .custom:
            nil
        case .exam:
            ("七天备考冲刺", "按计划完成复习与练习", "提交学习清单、错题总结，并达到约定投入分钟", "陪我吃一顿喜欢的饭", "陪你完成一次你选的学习任务", 350, 7)
        case .fitness:
            ("两周运动契约", "完成约定次数的安全运动", "提交运动清单，共完成 6 次且每次不少于 30 分钟", "陪我去一次想去的公园", "陪你完成一次轻量运动", 180, 14)
        case .delivery:
            ("工作交付冲刺", "按范围完成可验收的工作成果", "提交可查看的交付物链接，并完成约定的验收项", "请我喝一杯喜欢的饮品", "帮你处理一次约定的小任务", 300, 7)
        case .sleep:
            ("七天早睡实验", "在约定时间前停止工作并准备睡眠", "七天中至少五天完成睡前打卡，不上传卧室或隐私照片", "陪我安排一次轻松活动", "陪你完成一次你选的健康习惯", 125, 7)
        }
    }
}

struct CreateStudyContractSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Direction.priority) private var directions: [Direction]
    @State private var title = ""
    @State private var ownerName = "我"
    @State private var partnerName = ""
    @State private var commitment = ""
    @State private var successCriteria = ""
    @State private var successReward = ""
    @State private var failureCommitment = ""
    @State private var deadline = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var targetMinutes = 250
    @State private var selectedDirectionId: UUID?
    @State private var safetyConfirmed = false
    @State private var selectedTemplate: ContractTemplate = .custom
    @State private var showPreview = false
    @State private var saveError = false

    private var canSave: Bool {
        !title.trimmed.isEmpty &&
        !ownerName.trimmed.isEmpty &&
        !partnerName.trimmed.isEmpty &&
        !commitment.trimmed.isEmpty &&
        !successCriteria.trimmed.isEmpty &&
        !successReward.trimmed.isEmpty &&
        !failureCommitment.trimmed.isEmpty &&
        selectedDirectionId != nil &&
        deadline > Date() &&
        safetyConfirmed
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("快速模板") {
                    Picker("契约类型", selection: $selectedTemplate) {
                        ForEach(ContractTemplate.allCases) { template in
                            Text(template.rawValue).tag(template)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section {
                    labeledField("契约名称", placeholder: "如：七天英语共学", text: $title)
                    labeledField("发起人称呼", placeholder: "如：我", text: $ownerName)
                    labeledField("伙伴称呼", placeholder: "如：小林", text: $partnerName)
                } header: {
                    Text("双方")
                } footer: {
                    Text("第一版需要双方在同一台设备上阅读并确认。")
                }

                Section("A 的承诺") {
                    labeledField("要完成什么", placeholder: "写下清晰、可执行的承诺", text: $commitment, multiline: true)
                    Picker("关联方向", selection: $selectedDirectionId) {
                        Text("请选择").tag(nil as UUID?)
                        ForEach(directions) { direction in
                            Text(direction.name).tag(direction.id as UUID?)
                        }
                    }
                    Stepper("目标投入 \(targetMinutes) 分钟", value: $targetMinutes, in: 25...10000, step: 25)
                    DatePicker("截止时间", selection: $deadline, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                }

                Section {
                    labeledField("如何证明已经完成", placeholder: "写成双方都能客观判断的结果", text: $successCriteria, multiline: true)
                } header: {
                    Text("共同验收标准")
                } footer: {
                    Text("写成双方都能客观判断的结果，例如“提交课程完成页并累计专注 250 分钟”。")
                }

                Section("成功与未完成") {
                    labeledField(
                        "完成后的约定",
                        placeholder: "\(partnerName.trimmed.isEmpty ? "B" : partnerName) 自愿为 \(ownerName) 做什么",
                        text: $successReward,
                        multiline: true
                    )
                    labeledField(
                        "未完成时的约定",
                        placeholder: "\(ownerName) 自愿为 \(partnerName.trimmed.isEmpty ? "B" : partnerName) 做什么",
                        text: $failureCommitment,
                        multiline: true
                    )
                }

                Section {
                    Toggle("我确认不包含现金、危险、违法、羞辱或隐私侵害事项", isOn: $safetyConfirmed)
                } header: {
                    Text("安全边界")
                } footer: {
                    Text("约定应当轻量、可兑现且强度对等。任何一方感到不适时，都可以提出协商或自愿退出。这不是具有法律效力的电子合同。")
                }
            }
            .navigationTitle("创建共学契约")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("预览条款") { showPreview = true }
                        .disabled(!canSave)
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                selectedDirectionId = directions.first?.id
                ProductAnalytics.track("contract_create_started")
            }
            .onChange(of: selectedTemplate) { _, template in
                apply(template)
            }
            .sheet(isPresented: $showPreview) {
                ContractDraftPreviewSheet(
                    title: title.trimmed,
                    ownerName: ownerName.trimmed,
                    partnerName: partnerName.trimmed,
                    commitment: commitment.trimmed,
                    successCriteria: successCriteria.trimmed,
                    successReward: successReward.trimmed,
                    failureCommitment: failureCommitment.trimmed,
                    deadline: deadline,
                    targetMinutes: targetMinutes,
                    onConfirm: saveContract
                )
            }
            .alert("暂时无法创建", isPresented: $saveError) {
                Button("返回修改", role: .cancel) {}
            } message: {
                Text("契约还没有保存，请检查本机存储空间后重试。")
            }
        }
    }

    @ViewBuilder
    private func labeledField(
        _ label: String,
        placeholder: String,
        text: Binding<String>,
        multiline: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.muted)
            TextField(placeholder, text: text, axis: multiline ? .vertical : .horizontal)
                .lineLimit(multiline ? 2...5 : 1...1)
        }
    }

    private func apply(_ template: ContractTemplate) {
        guard let draft = template.draft else { return }
        if title.trimmed.isEmpty { title = draft.title }
        if commitment.trimmed.isEmpty { commitment = draft.commitment }
        if successCriteria.trimmed.isEmpty { successCriteria = draft.criteria }
        if successReward.trimmed.isEmpty { successReward = draft.reward }
        if failureCommitment.trimmed.isEmpty { failureCommitment = draft.fallback }
        if title == draft.title || commitment == draft.commitment {
            targetMinutes = draft.minutes
            deadline = Calendar.current.date(byAdding: .day, value: draft.days, to: Date()) ?? deadline
        }
    }

    private func saveContract() {
        guard canSave else { return }
        let contract = StudyContract(
            title: title.trimmed.prefixString(60),
            ownerName: ownerName.trimmed.prefixString(30),
            partnerName: partnerName.trimmed.prefixString(30),
            commitment: commitment.trimmed.prefixString(500),
            successCriteria: successCriteria.trimmed.prefixString(500),
            successReward: successReward.trimmed.prefixString(500),
            failureCommitment: failureCommitment.trimmed.prefixString(500),
            deadline: deadline,
            targetMinutes: targetMinutes,
            direction: directions.first { $0.id == selectedDirectionId }
        )
        context.insert(contract)
        do {
            try context.save()
            ProductAnalytics.track("contract_created", contractId: contract.id)
            dismiss()
        } catch {
            context.rollback()
            saveError = true
        }
    }
}

private struct ContractDraftPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let ownerName: String
    let partnerName: String
    let commitment: String
    let successCriteria: String
    let successReward: String
    let failureCommitment: String
    let deadline: Date
    let targetMinutes: Int
    let onConfirm: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.m) {
                    Text(title)
                        .font(AppFont.h2)
                        .foregroundStyle(Color.ink)
                    Text("\(ownerName) 与 \(partnerName) 请一起核对，确认后条款不可单方修改。")
                        .font(AppFont.caption)
                        .foregroundStyle(Color.muted)
                    previewRow("承诺", commitment)
                    previewRow("验收标准", successCriteria)
                    previewRow("完成后的约定", "\(partnerName)：\(successReward)")
                    previewRow("未完成时的约定", "\(ownerName)：\(failureCommitment)")
                    previewRow("期限与投入", "\(deadline.loopDoDateTimeText) · \(targetMinutes) 分钟过程证据")
                    Text("投入分钟不自动代表完成，最终以双方写下的验收标准为准。双方可在安全、自愿的前提下协商退出。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        dismiss()
                        onConfirm()
                    } label: {
                        Text("我已确认，交给对方")
                            .font(AppFont.body)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.ink)
                            .foregroundStyle(Color.paper)
                            .cornerRadius(10)
                    }
                }
                .padding(AppSpacing.l)
            }
            .background(Color.paper)
            .navigationTitle("共同确认条款")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回修改") { dismiss() }
                }
            }
        }
    }

    private func previewRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.muted)
            Text(value)
                .font(AppFont.body)
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.card)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ContractSubmissionSheet: View {
    private enum EvidenceType: String, CaseIterable, Identifiable {
        case note = "说明"
        case link = "链接"
        case checklist = "清单"
        case image = "图片"

        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let contract: StudyContract
    @State private var note = ""
    @State private var evidenceType: EvidenceType = .note
    @State private var photoItem: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var saveError = false
    @State private var imageError = false

    private var validLink: Bool {
        guard evidenceType == .link, let url = URL(string: note.trimmed) else { return evidenceType != .link }
        return ["http", "https"].contains(url.scheme?.lowercased() ?? "")
    }

    private var canSubmit: Bool {
        if evidenceType == .image {
            return imageData != nil && !note.trimmed.isEmpty
        }
        return !note.trimmed.isEmpty && validLink
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("证据类型", selection: $evidenceType) {
                        ForEach(EvidenceType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(inputLabel)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.muted)
                        TextField(inputPlaceholder, text: $note, axis: .vertical)
                            .lineLimit(3...8)
                            .keyboardType(evidenceType == .link ? .URL : .default)
                            .textInputAutocapitalization(evidenceType == .link ? .never : .sentences)
                            .autocorrectionDisabled(evidenceType == .link)
                    }

                    if evidenceType == .image {
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label(imageData == nil ? "选择一张图片" : "更换图片", systemImage: "photo")
                        }
                        if let data = imageData, let image = UIImage(data: data) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .accessibilityLabel("待提交的图片证据")
                        }
                    }

                    Label("证据仅保存在本机，不会随条款分享", systemImage: "lock.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.muted)
                } header: {
                    Text("\(contract.ownerName) 提交成果")
                } footer: {
                    Text("默认私密，分享契约条款时不会附带证据。请避免身份证、住址、账号密码等敏感信息。")
                }

                Section("系统记录") {
                    LabeledContent("关联方向", value: contract.direction?.name ?? "未关联")
                    LabeledContent("过程投入", value: "\(contract.investedMinutes) 分钟")
                    LabeledContent("目标投入", value: "\(contract.targetMinutes) 分钟")
                    Text("分钟只证明投入过程，伙伴仍会按共同验收标准判断是否完成。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                }
            }
            .navigationTitle("提交成果")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("提交给 \(contract.partnerName)") {
                        contract.submissionEvidenceTypeRaw = evidenceType.rawValue
                        contract.evidenceImageData = imageData
                        contract.evidenceIsPrivate = true
                        contract.submit(note: note.trimmed.prefixString(500))
                        do {
                            try context.save()
                            ProductAnalytics.track("contract_submitted", contractId: contract.id)
                            dismiss()
                        } catch {
                            context.rollback()
                            saveError = true
                        }
                    }
                    .disabled(!canSubmit)
                    .fontWeight(.semibold)
                }
            }
            .onChange(of: photoItem) { _, item in
                Task {
                    guard let data = try? await item?.loadTransferable(type: Data.self),
                          let compressed = compressedEvidenceData(data) else {
                        imageData = nil
                        imageError = item != nil
                        return
                    }
                    imageData = compressed
                    imageError = false
                }
            }
            .alert("图片无法使用", isPresented: $imageError) {
                Button("重新选择", role: .cancel) {}
            } message: {
                Text("请选择常见图片格式。LoopDo 会把图片缩放压缩后再保存在本机。")
            }
            .alert("暂时无法提交", isPresented: $saveError) {
                Button("返回修改", role: .cancel) {}
            } message: {
                Text("成果尚未保存，请检查本机存储空间后重试。")
            }
        }
    }

    private var inputLabel: String {
        switch evidenceType {
        case .note: "成果说明"
        case .link: "成果链接"
        case .checklist: "完成清单"
        case .image: "图片说明"
        }
    }

    private var inputPlaceholder: String {
        switch evidenceType {
        case .note: "说明完成了什么，以及伙伴应如何验收"
        case .link: "https://..."
        case .checklist: "每行写一项已完成内容"
        case .image: "说明图片证明了什么，避免敏感信息"
        }
    }

    private func compressedEvidenceData(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let maxDimension: CGFloat = 1600
        let longest = max(image.size.width, image.size.height)
        let scale = min(maxDimension / max(longest, 1), 1)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let result = resized.jpegData(compressionQuality: 0.72), result.count <= 2_000_000 else { return nil }
        return result
    }
}

struct ContractReviewSheet: View {
    enum Decision: String, CaseIterable {
        case success = "确认完成"
        case failure = "判定未完成"
        case dispute = "存在争议"
    }

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let contract: StudyContract
    @State private var decision: Decision = .success
    @State private var note = ""
    @State private var saveError = false

    private var canSave: Bool {
        decision == .success || !note.trimmed.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("成果") {
                    if contract.submissionEvidenceTypeRaw == "链接",
                       let url = URL(string: contract.submissionNote),
                       ["http", "https"].contains(url.scheme?.lowercased() ?? "") {
                        Link(contract.submissionNote, destination: url)
                    } else {
                        Text(contract.submissionNote)
                            .font(AppFont.body)
                    }
                    if let data = contract.evidenceImageData, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .accessibilityLabel("待验收的图片证据")
                    }
                    LabeledContent("证据类型", value: contract.submissionEvidenceTypeRaw)
                    LabeledContent("过程投入", value: "\(contract.investedMinutes)/\(contract.targetMinutes) 分钟")
                    LabeledContent("提交时间", value: contract.submittedAt?.loopDoDateTimeText ?? "—")
                    Text("投入分钟是过程证据，验收结论应以双方写下的标准为准。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                }

                Section("验收结果") {
                    Picker("结果", selection: $decision) {
                        ForEach(Decision.allCases, id: \.self) { value in
                            Text(value.rawValue).tag(value)
                        }
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("验收说明")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.muted)
                        TextField("写下通过、未完成或争议的依据", text: $note, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
            }
            .navigationTitle("\(contract.partnerName) 验收")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("确认结果") { saveReview() }
                        .disabled(!canSave)
                        .fontWeight(.semibold)
                }
            }
            .alert("暂时无法保存验收", isPresented: $saveError) {
                Button("返回修改", role: .cancel) {}
            } message: {
                Text("验收结果尚未生效，请检查本机存储空间后重试。")
            }
        }
    }

    private func saveReview() {
        let result: StudyContractStatus
        switch decision {
        case .success: result = .succeeded
        case .failure: result = .failed
        case .dispute: result = .disputed
        }
        contract.resolve(as: result, note: note.trimmed.prefixString(500))
        do {
            try context.save()
            NotificationService.cancelStudyContractNotifications(contractId: contract.id)
            if result == .succeeded || result == .failed {
                NotificationService.scheduleStudyContractFulfillmentReminder(
                    contractId: contract.id,
                    title: contract.title,
                    obligation: result == .succeeded ? contract.successReward : contract.failureCommitment
                )
            }
            ProductAnalytics.track(result == .disputed ? "contract_disputed" : "contract_reviewed", contractId: contract.id)
            dismiss()
        } catch {
            context.rollback()
            saveError = true
        }
    }
}

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func prefixString(_ count: Int) -> String {
        String(prefix(count))
    }
}
