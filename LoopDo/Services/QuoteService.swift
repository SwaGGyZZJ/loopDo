import Foundation

struct ZenQuote {
    let text: String
    let author: String
}

actor QuoteService {
    static let shared = QuoteService()

    func fetchRandomZenQuote() async throws -> ZenQuote {
        let url = URL(string: "https://zenquotes.io/api/random")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let arr = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
        guard let first = arr.first else { throw NSError(domain: "QuoteService", code: 1) }
        return ZenQuote(
            text: first["q"] as? String ?? "",
            author: first["a"] as? String ?? ""
        )
    }

    func getQuote(mood: String?) async -> (text: String, author: String, bio: String, isZenQuote: Bool) {
        if Bool.random() {
            do {
                let zen = try await fetchRandomZenQuote()
                return (zen.text, zen.author, "", true)
            } catch {
                let q = WisdomLibrary.getQuote(mood: mood)
                return (q.text, q.author, q.bio, false)
            }
        } else {
            let q = WisdomLibrary.getQuote(mood: mood)
            return (q.text, q.author, q.bio, false)
        }
    }
}
