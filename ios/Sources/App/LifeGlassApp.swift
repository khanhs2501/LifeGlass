import SwiftUI

@main
struct LifeGlassApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .preferredColorScheme(.dark)
        }
    }
}

struct DashboardView: View {
    @State private var tasks = LifeGlassStore.tasks
    @State private var water = LifeGlassStore.water

    private let ink = Color(red: 0.76, green: 0.91, blue: 0.88)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.07, blue: 0.10), Color(red: 0.08, green: 0.12, blue: 0.18), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            Circle().fill(Color.cyan.opacity(0.16)).frame(width: 260).blur(radius: 80).offset(x: 130, y: -330)
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).uppercased())
                                .font(.caption.weight(.semibold)).tracking(2).foregroundStyle(ink.opacity(0.65))
                            Text("Your day,\nin balance.")
                                .font(.system(size: 38, weight: .semibold, design: .rounded)).foregroundStyle(.white)
                        }
                        Spacer()
                        Image(systemName: "circle.hexagongrid.fill")
                            .font(.system(size: 30)).foregroundStyle(ink)
                            .padding(16).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                    }
                    HStack(spacing: 12) {
                        metricCard(title: "WATER", value: "\(water)/8", detail: "glasses today", symbol: "drop.fill", progress: Double(water)/8)
                        metricCard(title: "FOCUS", value: "\(LifeGlassStore.focusMinutes)m", detail: "deep work", symbol: "sparkles", progress: min(Double(LifeGlassStore.focusMinutes)/120, 1))
                    }
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Text("Today’s rhythm").font(.title3.weight(.semibold))
                            Spacer()
                            Text("\(tasks.filter(\.isDone).count)/\(tasks.count) DONE").font(.caption2.weight(.bold)).tracking(1).foregroundStyle(ink)
                        }
                        ForEach(tasks) { task in
                            Button {
                                if let index = tasks.firstIndex(of: task) {
                                    tasks[index].isDone.toggle()
                                    LifeGlassStore.tasks = tasks
                                }
                            } label: {
                                HStack(spacing: 13) {
                                    Image(systemName: task.symbol).frame(width: 36, height: 36).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(ink)
                                    Text(task.title).foregroundStyle(.white).strikethrough(task.isDone)
                                    Spacer()
                                    Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle").foregroundStyle(task.isDone ? ink : .white.opacity(0.35))
                                }
                            }.buttonStyle(.plain)
                        }
                    }
                    .padding(20).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26))
                    VStack(alignment: .leading, spacing: 14) {
                        Text("A little better, every day.").font(.headline)
                        Text("Small steps create a life that feels like yours.").font(.subheadline).foregroundStyle(.white.opacity(0.58))
                        HStack {
                            Button {
                                water = min(water + 1, 8)
                                LifeGlassStore.water = water
                            } label: {
                                Label("Log water", systemImage: "plus").font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity).padding(15).background(ink, in: Capsule()).foregroundStyle(Color.black)
                            }
                            Button {
                                water = max(water - 1, 0)
                                LifeGlassStore.water = water
                            } label: {
                                Image(systemName: "minus").padding(15).background(.white.opacity(0.10), in: Circle()).foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(20).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26))
                }.padding(22)
            }
        }
        .onAppear { tasks = LifeGlassStore.tasks; water = LifeGlassStore.water }
    }

    private func metricCard(title: String, value: String, detail: String, symbol: String, progress: Double) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: symbol).foregroundStyle(ink)
                Spacer()
                Text(title).font(.caption2.weight(.bold)).tracking(1.5).foregroundStyle(.white.opacity(0.55))
            }
            Text(value).font(.system(size: 30, weight: .semibold, design: .rounded)).foregroundStyle(.white)
            Text(detail).font(.caption).foregroundStyle(.white.opacity(0.55))
            ProgressView(value: progress).tint(ink)
        }
        .padding(17).frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 23))
    }
}
