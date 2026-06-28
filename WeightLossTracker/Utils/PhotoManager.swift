import CoreData
import UIKit

final class PhotoManager {
    static let shared = PhotoManager()
    
    private init() {}
    
    func createPhotoRecord(date: Date, photoData: Data, user: User) -> PhotoRecord? {
        let record = PhotoRecord(date: date, photoData: photoData, user: user)
        CoreDataManager.shared.saveContext()
        return record
    }
    
    func getPhotoRecords(for user: User) -> [PhotoRecord] {
        let predicate = NSPredicate(format: "user == %@", user)
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)
        return CoreDataManager.shared.fetch(PhotoRecord.self, predicate: predicate, sortDescriptors: [sortDescriptor])
    }
    
    func deletePhotoRecord(_ record: PhotoRecord) -> Bool {
        CoreDataManager.shared.delete(record)
        return true
    }
    
    func compressImage(_ image: UIImage, maxSize: CGSize) -> Data {
        let scale = min(maxSize.width / image.size.width, maxSize.height / image.size.height)
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let scaledImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        if let scaledImage = scaledImage {
            return scaledImage.jpegData(compressionQuality: 0.8) ?? image.jpegData(compressionQuality: 0.8) ?? Data()
        }
        return image.jpegData(compressionQuality: 0.8) ?? Data()
    }
}