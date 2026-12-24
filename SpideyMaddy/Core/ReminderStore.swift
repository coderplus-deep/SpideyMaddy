import Foundation
import Combine

@MainActor
final class ReminderStore: ObservableObject {
    @Published private(set) var pending: [Reminder]
    private let defaults: UserDefaults
    private let deliver: (Reminder) -> Void
    private let key = "reminders.v1"
    private var timer: Timer?

    init(defaults: UserDefaults = .standard, deliver: @escaping (Reminder) -> Void) {
        self.defaults = defaults
        self.deliver = deliver
        pending = (try? JSONDecoder().decode([Reminder].self, from: defaults.data(forKey: key) ?? Data())) ?? []
        refresh()
    }

    @discardableResult
    func add(_ reminder: Reminder) -> Bool {
        guard reminder.date > Date.now, !pending.contains(where: { $0.id == reminder.id }) else { return false }
        pending.append(reminder)
        pending.sort { $0.date < $1.date }
        save()
        refresh()
        return true
    }

    func cancel(_ id: UUID) {
        pending.removeAll { $0.id == id }
        save()
        refresh()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(pending) {
            defaults.set(data, forKey: key)
        }
    }

    // Reconcile against wall time after wake, clock changes and relaunch.
    func refresh(now: Date = .now) {
        timer?.invalidate()
        timer = nil
        let due = pending.prefix { $0.date <= now }
        if !due.isEmpty {
            pending.removeFirst(due.count)
            save()
            due.forEach(deliver)
        }
        guard let next = pending.first else { return }
        let alarm = Timer(fire: next.date, interval: 0, repeats: false) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in self.refresh() }
        }
        timer = alarm
        RunLoop.main.add(alarm, forMode: .common)
    }
}
