import Foundation
import WidgetKit

enum LifeGlassStore {
    static let suite = UserDefaults(suiteName: "group.com.khanhs2501.LifeGlass")
    static let tasksKey = "tasks"
    static let waterKey = "water"
    static let focusKey = "focusMinutes"

    static var tasks: [LifeTask] {
        get {
            guard let data = suite?.data(forKey: tasksKey),
                  let tasks = try? JSONDecoder().decode([LifeTask].self, from: data) else {
                return LifeTask.samples
            }
            return tasks
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            suite?.set(data, forKey: tasksKey)
            refreshWidget()
        }
    }

    static var water: Int {
        get {
            guard suite?.object(forKey: waterKey) != nil else { return 3 }
            return suite?.integer(forKey: waterKey) ?? 3
        }
        set {
            suite?.set(min(max(newValue, 0), 8), forKey: waterKey)
            refreshWidget()
        }
    }

    static var focusMinutes: Int {
        get { suite?.integer(forKey: focusKey) ?? 0 }
        set {
            suite?.set(max(newValue, 0), forKey: focusKey)
            refreshWidget()
        }
    }

    private static func refreshWidget() {
        WidgetCenter.shared.reloadTimelines(ofKind: "LifeGlassWidget")
    }
}

struct LifeTask: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var symbol: String
    var isDone: Bool

    init(id: UUID = UUID(), title: String, symbol: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.isDone = isDone
    }

    static let samples = [
        LifeTask(title: "Plan the day", symbol: "sun.max"),
        LifeTask(title: "Drink 2 more glasses", symbol: "drop"),
        LifeTask(title: "Read for 20 minutes", symbol: "book")
    ]
}
