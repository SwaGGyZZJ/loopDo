import SwiftUI

enum AppFont {
    static func title(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size)
    }
    static let h1 = title(30)
    static let h2 = title(24)
    static let h3 = title(20)
    static let body = Font.system(size: 18)
    static let caption = Font.system(size: 15)
    static let micro = Font.system(size: 13)
}
