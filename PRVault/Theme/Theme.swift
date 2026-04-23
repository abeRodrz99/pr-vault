import SwiftUI

extension Color {
    static let prAccent = Color(red: 0.949, green: 0.490, blue: 0.149)     // #f27d26
    static let prBackgroundDark = Color(red: 0.047, green: 0.051, blue: 0.071)  // #0c0d12
    static let prBackgroundLight = Color(red: 0.980, green: 0.980, blue: 0.973) // #fafaf8
}

struct GlassCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    var darker: Bool = false

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(scheme == .dark
                          ? Color.white.opacity(darker ? 0.04 : 0.10)
                          : Color.white.opacity(0.40))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(scheme == .dark ? 0.15 : 0.30), lineWidth: 1)
            }
    }
}

extension View {
    func glassCard(darker: Bool = false) -> some View {
        modifier(GlassCardModifier(darker: darker))
    }
}
