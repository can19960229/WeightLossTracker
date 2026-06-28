import CoreData

final class StatisticsManager {
    static let shared = StatisticsManager()
    
    private init() {}
    
    func getWeightProgress(user: User) -> Double {
        return user.progress
    }
    
    func getTotalWeightLoss(user: User) -> Double {
        return user.weightLoss
    }
    
    func getWeeklyCheckInCount(user: User) -> Int {
        let calendar = Calendar.current
        let today = Date()
        guard let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
            return 0
        }
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek)!
        
        let predicate = NSPredicate(format: "user == %@ AND date >= %@ AND date < %@", user, startOfWeek as NSDate, endOfWeek as NSDate)
        let checkIns = CoreDataManager.shared.fetch(CheckIn.self, predicate: predicate)
        return checkIns.count
    }
    
    func getMonthlyCheckInCount(user: User) -> Int {
        let calendar = Calendar.current
        let today = Date()
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!
        let endOfMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth)!
        
        let predicate = NSPredicate(format: "user == %@ AND date >= %@ AND date < %@", user, startOfMonth as NSDate, endOfMonth as NSDate)
        let checkIns = CoreDataManager.shared.fetch(CheckIn.self, predicate: predicate)
        return checkIns.count
    }
    
    func getCheckInHistory(user: User, days: Int) -> [CheckIn] {
        let calendar = Calendar.current
        let endDate = calendar.startOfDay(for: Date())
        let startDate = calendar.date(byAdding: .day, value: -days, to: endDate)!
        
        let predicate = NSPredicate(format: "user == %@ AND date >= %@ AND date < %@", user, startDate as NSDate, endDate as NSDate)
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)
        return CoreDataManager.shared.fetch(CheckIn.self, predicate: predicate, sortDescriptors: [sortDescriptor])
    }
}