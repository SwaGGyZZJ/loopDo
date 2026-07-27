import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var text: String
    var x: Double
    var y: Double
    var rotate: Double
    var journal: JournalEntry?

    init(id: UUID = UUID(), text: String, x: Double = 0, y: Double = 0, rotate: Double = 0) {
        self.id = id
        self.text = text
        self.x = x
        self.y = y
        self.rotate = rotate
    }
}

@Model
final class JournalEntry {
    var id: UUID
    var dateKey: String
    var mood: String?
    var verseBook: Int
    var verseChapter: Int
    var verseNumber: Int
    var verseText: String
    var strokeData: Data
    @Relationship(deleteRule: .cascade) var notes: [Note]
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), dateKey: String, mood: String? = nil, verseBook: Int = 0, verseChapter: Int = 0, verseNumber: Int = 0, verseText: String = "", strokeData: Data = Data(), notes: [Note] = [], createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.dateKey = dateKey
        self.mood = mood
        self.verseBook = verseBook
        self.verseChapter = verseChapter
        self.verseNumber = verseNumber
        self.verseText = verseText
        self.strokeData = strokeData
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
