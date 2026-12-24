import SwiftUI

struct ContentView: View {
    @ObservedObject var store: ReminderStore
    @AppStorage("hero") private var hero = Superhero.spidey
    @State private var message = ""
    @State private var target = Date.now.addingTimeInterval(600)
    @State private var invalidDate = false

    private var draft: Reminder {
        Reminder(hero: hero, message: message, date: target)
    }

    // Only the minute is visible when picking an absolute time.
    private var dateSelection: Binding<Date> {
        Binding(get: { target }, set: { date in
            target = Calendar.current.dateInterval(of: .minute, for: date)?.start ?? date
        })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("SpideyMaddy", systemImage: "bolt.circle.fill")
                    .font(.title3.bold())
                Spacer()
                Button("Preview", systemImage: "play.fill") {
                    OverlayController.shared.show(draft)
                }
            }
            Picker("Hero", selection: $hero) {
                ForEach(Superhero.allCases) { Text($0.name).tag($0) }
            }.labelsHidden().pickerStyle(.segmented)

            TextField("Time for a quick break!", text: $message, axis: .vertical)
                .textFieldStyle(.roundedBorder).lineLimit(2...3)
                .accessibilityLabel("Reminder message")
                .onChange(of: message) { _, text in message = String(text.prefix(140)) }

            DatePicker("Remind me", selection: dateSelection, displayedComponents: [.date, .hourAndMinute])
                .onChange(of: target) { invalidDate = false }
            HStack {
                ForEach([5, 15, 30, 60], id: \.self) { minutes in
                    Button("In \(minutes)m") {
                        target = Date.now.addingTimeInterval(Double(minutes * 60))
                    }
                }
            }.controlSize(.small)
            if invalidDate {
                Text("Choose a time in the future.").foregroundStyle(.red)
            }
            Button {
                if store.add(draft) {
                    message = ""
                    invalidDate = false
                } else {
                    invalidDate = true
                }
            } label: {
                Text("Add reminder").frame(maxWidth: .infinity)
            }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
            Divider()
            HStack {
                Text("Upcoming (\(store.pending.count))").font(.headline)
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }.keyboardShortcut("q")
            }
            if store.pending.isEmpty {
                Text("Keep the app running to see reminders on time.")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(store.pending) { item in
                            HStack {
                                Image(item.hero.rawValue).resizable().scaledToFit()
                                    .frame(width: 36, height: 40).accessibilityLabel(item.hero.name)
                                VStack(alignment: .leading) {
                                    Text(item.message).lineLimit(1).help(item.message)
                                    Text(item.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    store.cancel(item.id)
                                } label: { Image(systemName: "xmark.circle") }
                                .buttonStyle(.plain).help("Cancel reminder")
                                .accessibilityLabel("Cancel \(item.message)")
                            }
                        }
                    }
                }.frame(height: min(150, CGFloat(store.pending.count) * 50))
            }
        }.padding(18).frame(width: 370)
    }
}
