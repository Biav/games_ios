import SwiftUI

enum SandColor: String, CaseIterable, Codable, Identifiable {
    case blue
    case pink
    case red
    case purple
    case yellow
    case lilac
    case white
    case orange

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .blue: return "Azul"
        case .pink: return "Rosa"
        case .red: return "Vermelho"
        case .purple: return "Roxo"
        case .yellow: return "Amarelo"
        case .lilac: return "Lilás"
        case .white: return "Branco"
        case .orange: return "Laranja"
        }
    }

    var color: Color {
        switch self {
        case .blue: return Color(red: 0.23, green: 0.43, blue: 0.96)
        case .pink: return Color(red: 0.98, green: 0.45, blue: 0.72)
        case .red: return Color(red: 0.91, green: 0.26, blue: 0.27)
        case .purple: return Color(red: 0.56, green: 0.27, blue: 0.78)
        case .yellow: return Color(red: 0.98, green: 0.83, blue: 0.28)
        case .lilac: return Color(red: 0.78, green: 0.63, blue: 0.95)
        case .white: return Color(red: 0.96, green: 0.96, blue: 0.96)
        case .orange: return Color(red: 0.98, green: 0.58, blue: 0.22)
        }
    }
}
