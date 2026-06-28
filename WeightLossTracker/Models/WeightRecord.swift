import CoreData

extension WeightRecord {
    
    convenience init(date: Date, weight: Double, note: String, user: User) {
        self.init(context: CoreDataManager.shared.context)
        self.date = date
        self.weight = weight
        self.note = note
        self.user = user
    }
}