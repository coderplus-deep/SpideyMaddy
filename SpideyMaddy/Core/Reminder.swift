import Foundation

enum Superhero: String, Codable, CaseIterable, Identifiable {
    case spidey, batman, superman
    var id: String { rawValue }
    var name: String { self == .spidey ? "Spider-Man" : rawValue.capitalized }
}

struct Reminder: Codable, Equatable, Identifiable {
    let id: UUID
    let hero: Superhero
    let message: String
    let date: Date

    init(hero: Superhero, message: String, date: Date) {
        id = UUID()
        self.hero = hero
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        self.message = text.isEmpty ? "Time for a quick break!" : text
        self.date = date
    }
}
