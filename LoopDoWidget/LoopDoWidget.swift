import WidgetKit
import SwiftUI

struct WidgetEntry: TimelineEntry {
    let date: Date
    let text: String
    let label: String
}

struct WidgetTimelineProvider: TimelineProvider {
    let userDefaultsKey: String
    let defaultText: String
    let label: String

    func placeholder(in context: Context) -> WidgetEntry {
        WidgetEntry(date: Date(), text: defaultText, label: label)
    }

    func getSnapshot(in context: Context, completion: @escaping (WidgetEntry) -> Void) {
        completion(getEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetEntry>) -> Void) {
        let entry = getEntry()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func getEntry() -> WidgetEntry {
        let defaults = UserDefaults(suiteName: "group.com.loopdo") ?? UserDefaults.standard
        let text = defaults.string(forKey: userDefaultsKey) ?? defaultText
        return WidgetEntry(date: Date(), text: text, label: label)
    }
}

struct LockScreenWidgetView: View {
    let entry: WidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryInline:
            Text(entry.text)
        case .accessoryCircular:
            VStack(spacing: 2) {
                Image(systemName: "sun.max")
                    .font(.system(size: 16))
                Text(entry.label.replacingOccurrences(of: "LoopDo ", with: ""))
                    .font(.system(size: 9))
            }
        default:
            VStack(alignment: .center, spacing: 4) {
                Text(entry.text)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(4)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                Text(entry.label)
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct AffirmationWidget: Widget {
    let kind: String = "LoopDoAffirmationWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WidgetTimelineProvider(userDefaultsKey: "dailyAffirmation", defaultText: "每一分钟投入都在靠近精通", label: "LoopDo 肯定语")) { entry in
            if #available(iOS 17.0, *) {
                LockScreenWidgetView(entry: entry)
                    .containerBackground(.clear, for: .widget)
            } else {
                LockScreenWidgetView(entry: entry)
            }
        }
        .configurationDisplayName("LoopDo 肯定语")
        .description("每日肯定语显示在锁屏上")
        .supportedFamilies([.accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

struct QuoteWidget: Widget {
    let kind: String = "LoopDoQuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WidgetTimelineProvider(userDefaultsKey: "dailyQuote", defaultText: "专注于过程，而非结果", label: "LoopDo 箴言")) { entry in
            if #available(iOS 17.0, *) {
                LockScreenWidgetView(entry: entry)
                    .containerBackground(.clear, for: .widget)
            } else {
                LockScreenWidgetView(entry: entry)
            }
        }
        .configurationDisplayName("LoopDo 箴言")
        .description("每日名人名言显示在锁屏上")
        .supportedFamilies([.accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

@main
struct LoopDoWidgetBundle: WidgetBundle {
    var body: some Widget {
        AffirmationWidget()
        QuoteWidget()
    }
}
