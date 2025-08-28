import UIKit
import SwiftUI

/// Centralized haptic feedback manager for consistent user experience
class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    // MARK: - Impact Feedback
    
    /// Light impact for subtle interactions (navigation, small buttons)
    func lightImpact() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    /// Medium impact for standard interactions (buttons, selections)
    func mediumImpact() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    /// Heavy impact for important interactions (recording, major actions)
    func heavyImpact() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }
    
    // MARK: - Notification Feedback
    
    /// Success notification for completed actions
    func success() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
    }
    
    /// Warning notification for cautionary actions
    func warning() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.warning)
    }
    
    /// Error notification for failed actions
    func error() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.error)
    }
    
    // MARK: - Selection Feedback
    
    /// Selection feedback for picker-style interactions
    func selection() {
        let selectionFeedback = UISelectionFeedbackGenerator()
        selectionFeedback.selectionChanged()
    }
    
    // MARK: - Convenience Methods
    
    /// Haptic feedback for button taps
    func buttonTap() {
        mediumImpact()
    }
    
    /// Haptic feedback for navigation actions
    func navigation() {
        lightImpact()
    }
    
    /// Haptic feedback for recording actions
    func recording() {
        heavyImpact()
    }
    
    /// Haptic feedback for copy actions
    func copy() {
        mediumImpact()
    }
    
    /// Haptic feedback for share actions
    func share() {
        mediumImpact()
    }
    
    /// Haptic feedback for toggle actions
    func toggle() {
        lightImpact()
    }
    
    /// Haptic feedback for swipe gestures
    func swipe() {
        lightImpact()
    }
    
    /// Haptic feedback for long press gestures
    func longPress() {
        mediumImpact()
    }
}

// MARK: - SwiftUI View Extension

extension View {
    /// Adds haptic feedback to any tap gesture
    func hapticTap(_ style: HapticStyle = .medium, action: @escaping () -> Void) -> some View {
        self.onTapGesture {
            switch style {
            case .light:
                HapticManager.shared.lightImpact()
            case .medium:
                HapticManager.shared.mediumImpact()
            case .heavy:
                HapticManager.shared.heavyImpact()
            case .selection:
                HapticManager.shared.selection()
            case .success:
                HapticManager.shared.success()
            case .warning:
                HapticManager.shared.warning()
            case .error:
                HapticManager.shared.error()
            }
            action()
        }
    }
    
    /// Adds haptic feedback to button press
    func hapticButton(_ style: HapticStyle = .medium) -> some View {
        self.simultaneousGesture(
            TapGesture()
                .onEnded { _ in
                    switch style {
                    case .light:
                        HapticManager.shared.lightImpact()
                    case .medium:
                        HapticManager.shared.mediumImpact()
                    case .heavy:
                        HapticManager.shared.heavyImpact()
                    case .selection:
                        HapticManager.shared.selection()
                    case .success:
                        HapticManager.shared.success()
                    case .warning:
                        HapticManager.shared.warning()
                    case .error:
                        HapticManager.shared.error()
                    }
                }
        )
    }
}

// MARK: - Haptic Style Enum

enum HapticStyle {
    case light
    case medium
    case heavy
    case selection
    case success
    case warning
    case error
}
