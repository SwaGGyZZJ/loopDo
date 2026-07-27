import Foundation
import SwiftData

@Model
final class AppSettings {
    var id: UUID
    var dailyAffirmationDate: String?
    var dailyAffirmationText: String?
    var totalPoints: Int
    var lastEncouragementDate: String?

    init(id: UUID = UUID(), dailyAffirmationDate: String? = nil, dailyAffirmationText: String? = nil, totalPoints: Int = 0, lastEncouragementDate: String? = nil) {
        self.id = id
        self.dailyAffirmationDate = dailyAffirmationDate
        self.dailyAffirmationText = dailyAffirmationText
        self.totalPoints = totalPoints
        self.lastEncouragementDate = lastEncouragementDate
    }

    static func current(in context: ModelContext) -> AppSettings {
        let descriptor = FetchDescriptor<AppSettings>()
        let results = (try? context.fetch(descriptor)) ?? []
        if let existing = results.first { return existing }
        let settings = AppSettings()
        context.insert(settings)
        try? context.save()
        return settings
    }
}
