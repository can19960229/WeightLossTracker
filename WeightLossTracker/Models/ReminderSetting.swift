import CoreData

extension ReminderSetting {
    
    convenience init(reminderTime: Date, enabled: Bool, user: User) {
        self.init(context: CoreDataManager.shared.context)
        self.reminderTime = reminderTime
        self.enabled = enabled
        self.user = user
    }
    
    var reminderTimeString: String {
        guard let time = reminderTime else { return "未设置" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter.string(from: time)
    }
}