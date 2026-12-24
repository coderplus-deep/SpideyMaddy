import Foundation

@main
struct ReminderTests {
    @MainActor static func main() {
        let suite = "test.\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        var shown = [Reminder]()
        let date = Date.now.addingTimeInterval(3600)
        let early = Reminder(hero: .spidey, message: "  Water  ", date: date)
        let late = Reminder(hero: .batman, message: " ", date: date.addingTimeInterval(60))
        let other = Reminder(hero: .superman, message: "Walk", date: date)
        precondition(early.message == "Water" && late.message == "Time for a quick break!")
        do {
            let store = ReminderStore(defaults: defaults) { shown.append($0) }
            precondition(!store.add(Reminder(hero: .spidey, message: "", date: .distantPast)))
            precondition(store.add(late) && store.add(early) && store.add(other))
            precondition(!store.add(early))
            precondition(store.pending == [early, other, late])
            store.cancel(late.id)
        }
        let restored = ReminderStore(defaults: defaults) { shown.append($0) }
        precondition(restored.pending == [early, other] && shown.isEmpty)
        restored.refresh(now: date)
        restored.refresh(now: .distantFuture)
        precondition(shown == [early, other] && restored.pending.isEmpty)
        precondition(ReminderStore(defaults: defaults) { _ in fatalError() }.pending.isEmpty)
        let live = Reminder(hero: .batman, message: "Live", date: Date.now.addingTimeInterval(0.2))
        precondition(restored.add(live))
        RunLoop.main.run(until: Date.now.addingTimeInterval(1))
        precondition(shown == [early, other, live] && restored.pending.isEmpty)
        print("Reminder checks passed")
    }
}
