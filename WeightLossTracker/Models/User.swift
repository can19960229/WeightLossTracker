import CoreData
import UIKit

extension User {
    
    convenience init(nickname: String, initialWeight: Double, targetWeight: Double, avatarData: Data?) {
        self.init(context: CoreDataManager.shared.context)
        self.id = UUID()
        self.nickname = nickname
        self.initialWeight = initialWeight
        self.targetWeight = targetWeight
        self.avatarData = avatarData
        self.createdAt = Date()
    }
    
    var avatarImage: UIImage? {
        guard let data = avatarData else { return nil }
        return UIImage(data: data)
    }
    
    var progress: Double {
        guard initialWeight > 0 else { return 0 }
        let diff = initialWeight - targetWeight
        if diff <= 0 { return 100 }
        return max(0, (1 - (currentWeight - targetWeight) / diff) * 100)
    }
    
    var currentWeight: Double {
        let records = weightRecords?.allObjects as? [WeightRecord] ?? []
        let sortedRecords = records.sorted { $0.date ?? Date() > $1.date ?? Date() }
        return sortedRecords.first?.weight ?? initialWeight
    }
    
    var weightLoss: Double {
        initialWeight - currentWeight
    }
}
