import WidgetKit
import SwiftUI

struct LifeGlassEntry: TimelineEntry {
    let date: Date
    let tasks: [LifeTask]
    let water: Int
    var completed: Int { tasks.filter(\.isDone).count }
}

struct LifeGlassProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeGlassEntry {
        LifeGlassEntry(date: .now, tasks: LifeTask.samples, water: 3)
    }
    func getSnapshot(in context: Context, completion: @escaping (LifeGlassEntry) -> Void) {
        completion(makeEntry())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeGlassEntry>) -> Void) {
        let entry = makeEntry()
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(900))))
    }
    private func makeEntry() -> LifeGlassEntry {
        LifeGlassEntry(date: .now, tasks: LifeGlassStore.tasks, water: LifeGlassStore.water)
    }
}

struct LifeGlassWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LifeGlassEntry
    private let mint = Color(red: 0.63, green: 0.91, blue: 0.83)

    var body: some View {
        Group {
            switch family {
            case .systemSmall: small
            case .systemMedium: medium
            default: large
            }
        }
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Color(red: 0.04, green: 0.10, blue: 0.13), Color(red: 0.09, green: 0.13, blue: 0.19)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(alignment: .topTrailing) {
                    Circle().fill(mint.opacity(0.20)).frame(width: 120).blur(radius: 42).offset(x: 25, y: -35)
                }
        }
        .widgetURL(URL(string: "lifeglass://dashboard"))
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 8) {
            brand
            Spacer()
            Text(entry.date, format: .dateTime.hour().minute()).font(.system(size: 34, weight: .light, design: .rounded)).foregroundStyle(.white)
            Text(entry.date, format: .dateTime.weekday(.wide).month(.abbreviated).day()).font(.caption).foregroundStyle(.white.opacity(0.62))
            Spacer()
            HStack {
                Label("\(entry.water)/8", systemImage: "drop.fill").foregroundStyle(mint)
                Spacer()
                Text("\(entry.completed)/\(entry.tasks.count)").foregroundStyle(.white.opacity(0.75))
            }.font(.caption2.weight(.semibold))
        }.padding(4)
    }

    private var medium: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 9) {
                brand
                Spacer()
                Text(entry.date, format: .dateTime.hour().minute()).font(.system(size: 38, weight: .light, design: .rounded)).foregroundStyle(.white)
                Text(entry.date, format: .dateTime.weekday(.wide).month(.abbreviated).day()).font(.caption).foregroundStyle(.white.opacity(0.6))
            }
            Spacer(minLength: 4)
            VStack(alignment: .leading, spacing: 12) {
                stat("WATER", value: "\(entry.water)/8", icon: "drop.fill")
                stat("TASKS", value: "\(entry.completed)/\(entry.tasks.count)", icon: "checkmark.circle.fill")
                ProgressView(value: Double(entry.water), total: 8).tint(mint)
            }.frame(maxWidth: 118)
        }.padding(4)
    }

    private var large: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                brand
                Spacer()
                Text(entry.date, format: .dateTime.month(.abbreviated).day()).font(.caption.weight(.medium)).foregroundStyle(.white.opacity(0.55))
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(entry.date, format: .dateTime.hour().minute()).font(.system(size: 42, weight: .light, design: .rounded))
                Text("YOUR DAILY FLOW").font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(mint)
            }.foregroundStyle(.white)
            HStack(spacing: 12) {
                stat("WATER", value: "\(entry.water)/8", icon: "drop.fill")
                stat("COMPLETED", value: "\(entry.completed)/\(entry.tasks.count)", icon: "checkmark.circle.fill")
            }
            Rectangle().fill(.white.opacity(0.12)).frame(height: 1)
            Text("TODAY’S RHYTHM").font(.system(size: 9, weight: .bold)).tracking(1.5).foregroundStyle(.white.opacity(0.5))
            ForEach(entry.tasks.prefix(3)) { task in
                HStack(spacing: 9) {
                    Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle").foregroundStyle(task.isDone ? mint : .white.opacity(0.35))
                    Text(task.title).font(.system(size: 12, weight: .medium)).foregroundStyle(.white.opacity(task.isDone ? 0.5 : 0.92)).strikethrough(task.isDone)
                    Spacer()
                }
            }
            Spacer(minLength: 0)
            ProgressView(value: Double(entry.water), total: 8).tint(mint)
        }.padding(4)
    }

    private var brand: some View {
        HStack(spacing: 6) {
            Image(systemName: "circle.hexagongrid.fill").foregroundStyle(mint)
            Text("LIFEGLASS").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(.white.opacity(0.9))
        }
    }

    private func stat(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon).foregroundStyle(mint)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 8, weight: .bold)).tracking(1.2).foregroundStyle(.white.opacity(0.48))
                Text(value).font(.system(size: 17, weight: .semibold, design: .rounded)).foregroundStyle(.white)
            }
        }
    }
}

@main
struct LifeGlassWidget: Widget {
    let kind = "LifeGlassWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeGlassProvider()) { entry in
            LifeGlassWidgetView(entry: entry)
        }
        .configurationDisplayName("LifeGlass")
        .description("Your day at a glance — time, tasks and hydration.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
