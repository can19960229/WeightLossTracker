import UIKit
import CoreData
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        CoreDataManager.shared.loadPersistentStores()
        
        UNUserNotificationCenter.current().delegate = self
        
        ReminderManager.shared.requestNotificationPermission()
        ReminderManager.shared.checkAndScheduleReminders()
        
        window = UIWindow(frame: UIScreen.main.bounds)
        let tabBarController = TabBarController()
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
        
        return true
    }

    func applicationWillTerminate(_ application: UIApplication) {
        CoreDataManager.shared.saveContext()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let actionIdentifiers = [UNNotificationDefaultActionIdentifier, "CheckInAction"]
        if actionIdentifiers.contains(response.actionIdentifier) {
            if let window = window, let tabBarController = window.rootViewController as? UITabBarController {
                tabBarController.selectedIndex = 0
                if let navigationController = tabBarController.selectedViewController as? UINavigationController {
                    let checkInVC = CheckInViewController()
                    navigationController.pushViewController(checkInVC, animated: true)
                }
            }
        }
        completionHandler()
    }
}