import Foundation

/// The skin tone applied to emoji that support one. Raw values are what's stored in Preferences.
enum SkinTone: String, CaseIterable, Identifiable {
    case none, light, mediumLight, medium, mediumDark, dark

    var id: String { rawValue }

    /// The Unicode skin tone modifier, or nil for the default yellow.
    private var modifier: Unicode.Scalar? {
        switch self {
        case .none: nil
        case .light: "\u{1F3FB}"
        case .mediumLight: "\u{1F3FC}"
        case .medium: "\u{1F3FD}"
        case .mediumDark: "\u{1F3FE}"
        case .dark: "\u{1F3FF}"
        }
    }

    /// `emoji` in this skin tone, or unchanged if it doesn't come in skin tones.
    func apply(to emoji: String) -> String {
        // Unicode lists 👪 as taking a modifier, but there are no toned versions of it.
        guard let modifier, emoji != "👪" else { return emoji }
        let scalars = Array(emoji.unicodeScalars)
        var bases = scalars.indices.filter { scalars[$0].properties.isEmojiModifierBase }
        if bases.count > 1 {
            // Couples (joined by ❤️ or 🤝) have toned versions, with a tone on each person. Families don't.
            guard scalars.contains("❤") || scalars.contains("🤝") else { return emoji }
            bases.removeAll { scalars[$0] == "🤝" }
        }

        var toned = String.UnicodeScalarView()
        for (index, scalar) in scalars.enumerated() {
            // The modifier takes the place of the emoji variation selector: ☝️ becomes ☝🏽.
            if scalar == "\u{FE0F}", bases.contains(index - 1) { continue }
            toned.append(scalar)
            if bases.contains(index) { toned.append(modifier) }
        }
        return String(toned)
    }
}
