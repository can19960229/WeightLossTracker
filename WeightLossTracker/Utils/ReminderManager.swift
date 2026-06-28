import Foundation
import CoreData
import UserNotifications

final class ReminderManager {
    
    static let shared = ReminderManager()
    
    private init() {}
    
    private let notificationCategoryIdentifier = "WeightLossTrackerReminder"
    private let notificationActionIdentifier = "CheckInAction"
    
    func setReminder(time: Date, enabled: Bool, user: User) -> Bool {
        if let existingSetting = user.reminderSetting as? ReminderSetting {
            existingSetting.reminderTime = time
            existingSetting.enabled = enabled
        } else {
            let _ = ReminderSetting(reminderTime: time, enabled: enabled, user: user)
        }
        
        CoreDataManager.shared.saveContext()
        
        if enabled {
            scheduleDailyReminder(user: user)
        } else {
            cancelReminder(user: user)
        }
        
        return true
    }
    
    func getReminderSetting(for user: User) -> ReminderSetting? {
        return user.reminderSetting as? ReminderSetting
    }
    
    func scheduleDailyReminder(user: User) {
        guard let setting = getReminderSetting(for: user),
              setting.enabled,
              let reminderTime = setting.reminderTime else {
            return
        }
        
        cancelReminder(user: user)
        
        let center = UNUserNotificationCenter.current()
        
        let content = UNMutableNotificationContent()
        content.title = "减重打卡提醒"
        content.body = "\(user.nickname ?? "用户")，记得今天打卡哦！"
        content.sound = UNNotificationSound.default
        content.categoryIdentifier = notificationCategoryIdentifier
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: reminderTime)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        guard let userId = user.id?.uuidString else { return }
        let request = UNNotificationRequest(identifier: userId, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Failed to schedule reminder: \(error)")
            }
        }
    }
    
    func cancelReminder(user: User) {
        guard let userId = user.id?.uuidString else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [userId])
    }
    
    func checkAndScheduleReminders() {
        guard let currentUser = UserManager.shared.getCurrentUser() else { return }
        
        if let setting = getReminderSetting(for: currentUser), setting.enabled {
            scheduleDailyReminder(user: currentUser)
        }
    }
    
    func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
        
        let action = UNNotificationAction(identifier: notificationActionIdentifier,
                                          title: "去打卡",
                                          options: [.foreground])
        let category = UNNotificationCategory(identifier: notificationCategoryIdentifier,
                                              actions: [action],
                                              intentIdentifiers: [],
                                              options: [])
        center.setNotificationCategories([category])
    }
}