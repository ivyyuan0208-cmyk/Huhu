import SwiftUI
import WidgetKit

@main struct HuhuApp: App {
    var body: some Scene { WindowGroup { Home() } }
}

struct Home: View {
    @Environment(\.scenePhase) private var phase
    @State private var journal = Journal()
    @State private var date = Date()
    @State private var until: Date?
    @State private var failed = false
    @State private var showError = false
    @State private var currentDay = Journal.key(Date())

    private func load() {
        guard let file = Journal.file, let saved = try? Journal.read(file) else {
            failed = true
            return
        }
        journal = saved
        failed = false
        if currentDay != Journal.key(Date()) {
            date = Date()
            currentDay = Journal.key(date)
        }
    }

    private func record(_ value: Entry?) {
        guard !failed, let file = Journal.file else { return }
        var next = journal
        next.set(value, on: date)
        do {
            try next.save(file)
            journal = next
            WidgetCenter.shared.reloadAllTimelines()
        } catch { showError = true }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text("呼呼的小屋").font(.title.bold())
                TimelineView(.everyMinute) { t in Room(time: t.date) }
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 290).clipShape(RoundedRectangle(cornerRadius: 48))
                if failed {
                    Text("无法读取记录，请检查共享容器配置。")
                    Button("重新读取", action: load)
                } else {
                    Text("累计清醒 \(journal.total) 天").font(.title2.bold())
                    DatePicker("记录日期", selection: $date, in: ...Date(), displayedComponents: .date)
                    let status = journal.days[Journal.key(date)]
                    HStack {
                        Button(status == .dry ? "✓ 没喝酒" : "没喝酒") { record(.dry) }
                        Button(status == .drank ? "✓ 喝了酒" : "喝了酒") { record(.drank) }
                    }.buttonStyle(.bordered).controlSize(.large)
                    Button(status == nil ? "尚未记录" : "撤销这天的记录") { record(nil) }
                        .disabled(status == nil).font(.footnote)
                }
                Divider()
                if let end = until {
                    TimelineView(.periodic(from: .now, by: 1)) { tick in
                        let seconds = max(0, Int(ceil(end.timeIntervalSince(tick.date))))
                        Text(seconds > 0 ? "陪你坐一会儿 · \(seconds) 秒" : "现在感觉怎么样？")
                            .monospacedDigit()
                    }
                    Button("结束陪伴") { until = nil }
                } else {
                    Button("想喝酒了，陪我 90 秒") { until = Date().addingTimeInterval(90) }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                }
                Text("如有明显戒断症状或身体不适，请及时就医。")
                    .font(.caption).foregroundStyle(.secondary)
            }.frame(maxWidth: 440).padding(22).frame(maxWidth: .infinity)
        }
        .background(Color(red: 1, green: 0.96, blue: 0.90))
        .preferredColorScheme(.light)
        .tint(Color(red: 0.52, green: 0.23, blue: 0.17))
        .environment(\.locale, Locale(identifier: "zh_CN"))
        .onAppear(perform: load)
        .onChange(of: phase) { if phase == .active { load() } }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in load() }
        .alert("无法保存，请稍后再试", isPresented: $showError) { Button("好") {} }
    }
}
