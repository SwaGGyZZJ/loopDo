import Foundation
import SwiftData

@Model
final class Interruption {
    var id: UUID
    var text: String
    var direction: Direction?
    var createdAt: Date

    init(id: UUID = UUID(), text: String, direction: Direction? = nil, createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.direction = direction
        self.createdAt = createdAt
    }
}
