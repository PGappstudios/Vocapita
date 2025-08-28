import Foundation
import UIKit

class SocialMediaManager {
    static let shared = SocialMediaManager()
    
    private init() {}
    
    func openApp(for platform: SocialMediaPlatform) {
        // Special handling for WhatsApp
        if platform == .whatsapp {
            openWhatsApp()
            return
        }
        
        guard let url = URL(string: platform.urlScheme) else {
            openWebVersion(for: platform)
            return
        }
        
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:]) { success in
                if !success {
                    self.openWebVersion(for: platform)
                }
            }
        } else {
            openWebVersion(for: platform)
        }
    }
    
    private func openWhatsApp() {
        // Try to open WhatsApp directly without checking canOpenURL first
        // This bypasses the Info.plist LSApplicationQueriesSchemes requirement
        let whatsAppSchemes = [
            "whatsapp://",           // Main WhatsApp scheme
            "whatsapp://send",       // Send message scheme
            "whatsapp://app"         // App scheme
        ]
        
        // Try the first scheme directly
        if let url = URL(string: whatsAppSchemes[0]) {
            UIApplication.shared.open(url, options: [:]) { success in
                if !success {
                    // If first scheme fails, try the second one
                    if let secondUrl = URL(string: whatsAppSchemes[1]) {
                        UIApplication.shared.open(secondUrl, options: [:]) { secondSuccess in
                            if !secondSuccess {
                                // If second scheme fails, try the third one
                                if let thirdUrl = URL(string: whatsAppSchemes[2]) {
                                    UIApplication.shared.open(thirdUrl, options: [:]) { thirdSuccess in
                                        if !thirdSuccess {
                                            // If all schemes fail, go to App Store
                                            self.openWhatsAppInAppStore()
                                        }
                                    }
                                } else {
                                    self.openWhatsAppInAppStore()
                                }
                            }
                        }
                    } else {
                        self.openWhatsAppInAppStore()
                    }
                }
            }
        } else {
            openWhatsAppInAppStore()
        }
    }
    
    private func openWhatsAppInAppStore() {
        // WhatsApp's App Store URL
        if let appStoreURL = URL(string: "https://apps.apple.com/app/whatsapp-messenger/id310633997") {
            UIApplication.shared.open(appStoreURL, options: [:], completionHandler: nil)
        }
    }
    
    private func openWebVersion(for platform: SocialMediaPlatform) {
        guard let webURL = URL(string: platform.webURL) else { return }
        UIApplication.shared.open(webURL, options: [:], completionHandler: nil)
    }
    
    func isAppInstalled(for platform: SocialMediaPlatform) -> Bool {
        if platform == .whatsapp {
            // For WhatsApp, we assume it's installed since we can't reliably check
            // without LSApplicationQueriesSchemes in Info.plist
            // The openWhatsApp() method will handle the fallback if it's not installed
            return true
        }
        
        guard let url = URL(string: platform.urlScheme) else { return false }
        return UIApplication.shared.canOpenURL(url)
    }
    
    func getAppStatus(for platform: SocialMediaPlatform) -> AppStatus {
        if isAppInstalled(for: platform) {
            return .installed
        } else {
            return .notInstalled
        }
    }
}

enum AppStatus {
    case installed
    case notInstalled
    
    var description: String {
        switch self {
        case .installed:
            return "App installed"
        case .notInstalled:
            return "Open in browser"
        }
    }
    
    var icon: String {
        switch self {
        case .installed:
            return "checkmark.circle.fill"
        case .notInstalled:
            return "safari.fill"
        }
    }
}