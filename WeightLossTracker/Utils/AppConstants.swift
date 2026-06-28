import UIKit

struct AppColors {
    static let primary = UIColor.systemBlue
    static let primaryDark = UIColor.systemBlue.withAlphaComponent(0.8)
    static let secondary = UIColor.systemGreen
    static let accent = UIColor.systemOrange
    static let background = UIColor.white
    static let backgroundGray = UIColor.systemBackground
    static let text = UIColor.label
    static let textSecondary = UIColor.secondaryLabel
    static let textGray = UIColor.gray
    static let tabBarBackground = UIColor.white
    static let tabBarSelected = UIColor.systemBlue
    static let tabBarUnselected = UIColor.systemGray4
    static let success = UIColor.systemGreen
    static let warning = UIColor.systemOrange
    static let error = UIColor.systemRed
}

struct AppFonts {
    static func title(size: CGFloat = 24) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .bold)
    }
    static func subtitle(size: CGFloat = 20) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .semibold)
    }
    static func body(size: CGFloat = 16) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: .regular)
    }
    static func tabBarItem() -> UIFont {
        UIFont.systemFont(ofSize: 10, weight: .medium)
    }
}

struct AppSizes {
    static let cornerRadius: CGFloat = 8
    static let buttonHeight: CGFloat = 50
    static let spacing: CGFloat = 16
    static let padding: CGFloat = 20
    static let avatarSize: CGFloat = 100
    static let tabBarHeight: CGFloat = 49
}

struct AppIdentifiers {
    static let userListSegue = "UserListSegue"
    static let reminderSettingSegue = "ReminderSettingSegue"
}

struct AppInfo {
    static let appName = "减重追踪"
    static let version = "1.0.0"
    static let bundleIdentifier = "com.example.WeightLossTracker"
}

enum WeightUnit: String, CaseIterable {
    case kg = "公斤"
    case jin = "斤"
    
    var conversionRate: Double {
        switch self {
        case .kg: return 1.0
        case .jin: return 0.5
        }
    }
    
    var displayRate: Double {
        switch self {
        case .kg: return 1.0
        case .jin: return 2.0
        }
    }
}

class AppSettings {
    private static let weightUnitKey = "WeightUnit"
    
    static var currentWeightUnit: WeightUnit {
        get {
            if let value = UserDefaults.standard.string(forKey: weightUnitKey),
               let unit = WeightUnit(rawValue: value) {
                return unit
            }
            return .kg
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: weightUnitKey)
            UserDefaults.standard.synchronize()
        }
    }
}