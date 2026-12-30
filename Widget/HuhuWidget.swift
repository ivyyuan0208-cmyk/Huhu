import WidgetKit
import SwiftUI

struct Snapshot: TimelineEntry {
    let date: Date
    let count: Int?
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Snapshot { Snapshot(date: .now, count: 7) }
    func getSnapshot(in context: Context, completion: @escaping (Snapshot) -> Void) {
        completion(Snapshot(date: .now, count: total))
    }
    var total: Int? { Journal.file.flatMap { try? Journal.read($0).total } }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Snapshot>) -> Void) {
        let now = Date()
        let next = [7, 19].compactMap {
            Calendar.current.nextDate(after: now, matching: DateComponents(hour: $0), matchingPolicy: .nextTime)
        }.min() ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [Snapshot(date: now, count: total)], policy: .after(next)))
    }
}

@main struct HuhuWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Huhu", provider: Provider()) { entry in
            VStack {
                Spacer()
                Text(entry.count.map { "清醒 \($0) 天" } ?? "打开呼呼")
                    .font(.caption.bold()).foregroundStyle(.white)
                    .padding(7).background(.black.opacity(0.58), in: Capsule())
            }.padding(10).containerBackground(for: .widget) { Room(time: entry.date) }
        }
        .configurationDisplayName("呼呼的小屋")
        .description("轻点小猪，打开呼呼记录今天。")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}
