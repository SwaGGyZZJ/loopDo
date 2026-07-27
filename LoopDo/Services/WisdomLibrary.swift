import Foundation

struct Quote {
    let text: String
    let author: String
    let bio: String
    let moods: [String]
}

struct WisdomLibrary {
    static let quotes: [Quote] = [
        Quote(text: "专注于过程，而非结果", author: "比尔·沃尔什", bio: "NFL 教练，以体系化训练著称", moods: ["grateful", "calm"]),
        Quote(text: "你不必每天都很棒，只要比昨天好一点", author: "詹姆斯·克利尔", bio: "《原子习惯》作者", moods: ["low", "anxious"]),
        Quote(text: "一万小时定律不是忍耐，是热爱", author: "马尔科姆·格拉德威尔", bio: "《异类》作者", moods: ["grateful", "calm"]),
        Quote(text: "成功是日复一日小小努力的总和", author: "罗伯特·科利尔", bio: "自助文学作家", moods: ["all"]),
        Quote(text: "不要等待灵感，去工作", author: "斯蒂芬·金", bio: "作家，以纪律性写作著称", moods: ["anxious", "low"]),
        Quote(text: "种一棵树最好的时间是十年前，其次是现在", author: "中国谚语", bio: "", moods: ["all"]),
        Quote(text: "平静的心是力量的源泉", author: "老子", bio: "道家创始人", moods: ["calm"]),
        Quote(text: "你所抵抗的，会持续存在", author: "卡尔·荣格", bio: "心理学家", moods: ["anxious"]),
        Quote(text: "感恩是记忆中最美好的花朵", author: "亨利·沃德·比彻", bio: "牧师、演说家", moods: ["grateful"]),
        Quote(text: "低谷是上升的起点", author: "佚名", bio: "", moods: ["low"]),
        Quote(text: "专注是稀缺的能力", author: "卡尔·纽波特", bio: "《深度工作》作者", moods: ["grateful", "calm"]),
        Quote(text: "不积跬步无以至千里", author: "荀子", bio: "儒家思想家", moods: ["all"]),
        Quote(text: "耐心是苦涩的，但果实是甜的", author: "卢梭", bio: "哲学家", moods: ["low", "anxious"]),
        Quote(text: "每一步都算数", author: "禅宗谚语", bio: "", moods: ["all"]),
        Quote(text: "恐惧说明你在成长", author: "佚名", bio: "", moods: ["anxious"]),
        Quote(text: "今天的选择决定明天的你", author: "佚名", bio: "", moods: ["all"]),
        Quote(text: "休息不是放弃，是为了走更远", author: "佚名", bio: "", moods: ["low"]),
        Quote(text: "微小的进步胜过完美的计划", author: "佚名", bio: "", moods: ["all"]),
        Quote(text: "知道自己为什么而活，就能忍受任何一种生活", author: "尼采", bio: "哲学家", moods: ["low", "anxious"]),
        Quote(text: "习惯是自我建设的铁路", author: "威廉·詹姆斯", bio: "心理学家", moods: ["calm", "grateful"]),
    ]

    static func getQuote(mood: String?) -> Quote {
        let m = mood ?? "all"
        let matched = quotes.filter { $0.moods.contains(m) }
        if !matched.isEmpty { return matched.randomElement()! }
        return quotes.filter { $0.moods.contains("all") }.randomElement() ?? quotes[0]
    }
}
