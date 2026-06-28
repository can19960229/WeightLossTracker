import CoreData

final class CheckInManager {
    static let shared = CheckInManager()
    
    private init() {}
    
    func createCheckIn(date: Date, type: CheckInType, note: String, user: User) -> CheckIn? {
        let checkIn = CheckIn(date: date, type: type, note: note, user: user)
        CoreDataManager.shared.saveContext()
        return checkIn
    }
    
    func getCheckIns(for user: User) -> [CheckIn] {
        let predicate = NSPredicate(format: "user == %@", user)
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)
        return CoreDataManager.shared.fetch(CheckIn.self, predicate: predicate, sortDescriptors: [sortDescriptor])
    }
    
    func getCheckIn(for date: Date, user: User) -> CheckIn? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let predicate = NSPredicate(format: "user == %@ AND date >= %@ AND date < %@", user, startOfDay as NSDate, endOfDay as NSDate)
        let checkIns = CoreDataManager.shared.fetch(CheckIn.self, predicate: predicate)
        return checkIns.first
    }
    
    func hasCheckedInToday(user: User) -> Bool {
        let today = Date()
        return getCheckIn(for: today, user: user) != nil
    }
    
    func getStreakDays(user: User) -> Int {
        var streak = 0
        let checkIns = getCheckIns(for: user)
        let calendar = Calendar.current
        
        guard !checkIns.isEmpty else { return 0 }
        
        let today = Date()
        let startOfToday = calendar.startOfDay(for: today)
        
        let sortedCheckIns = checkIns.sorted { ($0.date ?? Date()) > ($1.date ?? Date()) }
        
        var currentDate = startOfToday
        
        for checkIn in sortedCheckIns {
            guard let checkInDate = checkIn.date else { continue }
            let checkInStartOfDay = calendar.startOfDay(for: checkInDate)
            
            if checkInStartOfDay == currentDate {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else if checkInStartOfDay < currentDate {
                break
            }
        }
        
        return streak
    }
    
    func deleteCheckIn(_ checkIn: CheckIn) -> Bool {
        CoreDataManager.shared.delete(checkIn)
        return true
    }
}