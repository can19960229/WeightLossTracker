import CoreData
import UIKit

extension PhotoRecord {
    
    convenience init(date: Date, photoData: Data, user: User) {
        self.init(context: CoreDataManager.shared.context)
        self.date = date
        self.photoData = photoData
        self.user = user
    }
    
    var photoImage: UIImage? {
        guard let data = photoData else { return nil }
        return UIImage(data: data)
    }
}