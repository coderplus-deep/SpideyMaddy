import SwiftUI

struct HeroOverlay: View {
    let item: Reminder
    let finish: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false
    @State private var angle = -18.0

    private var accent: Color {
        switch item.hero {
        case .spidey: .red
        case .batman: .yellow
        case .superman: .cyan
        }
    }

    var body: some View {
        GeometryReader { bounds in
            VStack(spacing: 0) {
                Rectangle().fill(.gray).frame(width: 2, height: bounds.size.height * 0.09)
                Image(item.hero.rawValue)
                    .resizable().scaledToFit()
                    .frame(height: min(340, bounds.size.height * 0.39))
                    .shadow(radius: 8, y: 4)
                VStack(spacing: 7) {
                    Text(item.hero.name.uppercased())
                        .font(.caption.bold()).tracking(2).foregroundStyle(accent)
                    Text(item.message)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center).foregroundStyle(.white)
                        .minimumScaleFactor(0.65)
                }
                .padding(18).frame(maxWidth: .infinity)
                .background(Color(white: 0.09).gradient, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(accent.opacity(0.65)))
                .shadow(color: .black.opacity(0.3), radius: 12, y: 6)
            }
            .frame(width: min(350, bounds.size.width * 0.85))
            .rotationEffect(.degrees(reduceMotion ? 0 : angle), anchor: .top)
            .offset(y: visible || reduceMotion ? 0 : -bounds.size.height)
            .opacity(visible ? 1 : 0)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .task {
            withAnimation(reduceMotion ? .easeIn(duration: 0.2) : .spring(response: 0.72, dampingFraction: 0.76)) {
                visible = true
            }
            withAnimation(.spring(response: 1.05, dampingFraction: 0.34)) { angle = 0 }
            do {
                try await Task.sleep(for: .seconds(10))
                withAnimation(.easeIn(duration: 0.5)) { visible = false }
                try await Task.sleep(for: .milliseconds(550))
                finish()
            } catch { return }
        }
    }
}
