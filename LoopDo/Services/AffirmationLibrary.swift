import Foundation

struct Affirmation {
    let text: String
    let directions: [String]
    let moods: [String]
}

struct AffirmationLibrary {
    static let affirmations: [Affirmation] = [
        Affirmation(text: "每一分钟投入都在靠近精通", directions: ["all"], moods: ["all"]),
        Affirmation(text: "我正在成为想成为的人", directions: ["all"], moods: ["all"]),
        Affirmation(text: "专注此刻，未来自会到来", directions: ["all"], moods: ["anxious", "low"]),
        Affirmation(text: "我的努力正在积累成不可忽视的力量", directions: ["all"], moods: ["grateful", "calm"]),
        Affirmation(text: "今天的选择塑造明天的我", directions: ["all"], moods: ["all"]),
        Affirmation(text: "每一次练习都让我更接近一万小时", directions: ["all"], moods: ["grateful"]),
        Affirmation(text: "我信任过程，即使结果尚未可见", directions: ["all"], moods: ["anxious", "low"]),
        Affirmation(text: "坚持比天赋更可靠", directions: ["all"], moods: ["calm"]),
        Affirmation(text: "我允许自己慢，但不允许自己停", directions: ["all"], moods: ["low"]),
        Affirmation(text: "今天的专注是明天自由的基石", directions: ["all"], moods: ["all"]),
        Affirmation(text: "我不与他人比较，只与昨天的自己比较", directions: ["all"], moods: ["anxious"]),
        Affirmation(text: "积累的力量远比想象中大", directions: ["all"], moods: ["grateful", "calm"]),
        Affirmation(text: "我正在为自己创造更好的未来", directions: ["all"], moods: ["all"]),
        Affirmation(text: "每一小时都是对未来的投资", directions: ["all"], moods: ["all"]),
        Affirmation(text: "低能量的一天也是前进的一天", directions: ["all"], moods: ["low"]),
        Affirmation(text: "我有能力实现我的目标", directions: ["all"], moods: ["grateful", "calm"]),
        Affirmation(text: "恐惧出现时，说明我在成长", directions: ["all"], moods: ["anxious"]),
        Affirmation(text: "专注是我给世界最好的礼物", directions: ["all"], moods: ["all"]),
        Affirmation(text: "我感恩今天能投入时间在重要的事上", directions: ["all"], moods: ["grateful"]),
        Affirmation(text: "休息也是投资的一部分", directions: ["all"], moods: ["low"]),
        Affirmation(text: "我相信一万小时的力量", directions: ["all"], moods: ["all"]),
        Affirmation(text: "今天的坚持会成为明天的习惯", directions: ["all"], moods: ["calm"]),
        Affirmation(text: "我不需要完美，只需要持续", directions: ["all"], moods: ["anxious", "low"]),
        Affirmation(text: "每一行代码、每一页书、每一滴汗都在算数", directions: ["all"], moods: ["grateful"]),
        Affirmation(text: "我正在用时间铸造不可替代的自己", directions: ["all"], moods: ["all"]),
    ]

    static func getDaily(direction: String?, mood: String?, dateKey: String, shuffleSeed: Int = 0) -> String {
        let pool = affirmations.filter { aff in
            let dirMatch = aff.directions.contains("all") || (direction.map { aff.directions.contains($0) } ?? false)
            let moodMatch = aff.moods.contains("all") || (mood.map { aff.moods.contains($0) } ?? false)
            return dirMatch && moodMatch
        }
        let candidates = pool.isEmpty ? affirmations.filter { $0.directions.contains("all") && $0.moods.contains("all") } : pool
        let seed = abs(dateKey.hashValue + shuffleSeed)
        return candidates[seed % candidates.count].text
    }
}
