import CoreData

enum CheckInType: String, CaseIterable {
    case exercise = "运动"
    case dietControl = "饮食控制"
    case water = "喝水"
    case other = "其他"
    
    var description: String {
        rawValue
    }
}

extension CheckIn {
    
    convenience init(date: Date, type: CheckInType, note: String, user: User) {
        self.init(context: CoreDataManager.shared.context)
        self.date = date
        self.checkInType = type.rawValue
        self.note = note
        self.user = user
    }
    
    var typeEnum: CheckInType {
        guard let type = checkInType, let enumType = CheckInType(rawValue: type) else {
            return .other
        }
        return enumType
    }
}