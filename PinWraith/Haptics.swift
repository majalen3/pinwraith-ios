import UIKit

enum HapticKind: String {
    case confirm
    case select
    case warning
    case success
}

enum Haptics {
    static func play(_ kind: HapticKind) {
        switch kind {
        case .confirm, .select:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
