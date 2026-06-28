import CoreData

final class WeightManager {
    static let shared = WeightManager()
    
    private init() {}
    
    func createWeightRecord(date: Date, weight: Double, note: String, user: User) -> WeightRecord? {
        let record = WeightRecord(date: date, weight: weight, note: note, user: user)
        CoreDataManager.shared.saveContext()
        return record
    }
    
    func getWeightRecords(for user: User) -> [WeightRecord] {
        let predicate = NSPredicate(format: "user == %@", user)
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)
        return CoreDataManager.shared.fetch(WeightRecord.self, predicate: predicate, sortDescriptors: [sortDescriptor])
    }
    
    func getLatestWeight(for user: User) -> Double? {
        let records = getWeightRecords(for: user)
        return records.first?.weight
    }
    
    func getWeightChange(for user: User) -> Double? {
        let records = getWeightRecords(for: user)
        guard records.count >= 2 else { return nil }
        let latest = records[0]
        let previous = records[1]
        return previous.weight - latest.weight
    }
    
    func deleteWeightRecord(_ record: WeightRecord) -> Bool {
        CoreDataManager.shared.delete(record)
        return true
    }
    
    func getWeightRecords(for user: User, days: Int) -> [WeightRecord] {
        let calendar = Calendar.current
        let endDate = calendar.startOfDay(for: Date())
        let startDate = calendar.date(byAdding: .day, value: -days, to: endDate)!
        
        let predicate = NSPredicate(format: "user == %@ AND date >= %@ AND date < %@", user, startDate as NSDate, endDate as NSDate)
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: true)
        return CoreDataManager.shared.fetch(WeightRecord.self, predicate: predicate, sortDescriptors: [sortDescriptor])
    }
}