import Foundation
import CoreData

final class UserManager {
    
    static let shared = UserManager()
    
    private init() {}
    
    private let currentUserIdKey = "CurrentUserId"
    
    func createUser(nickname: String, initialWeight: Double, targetWeight: Double, avatarData: Data?) -> User? {
        guard nickname.trimmingCharacters(in: .whitespaces).isEmpty == false else { return nil }
        guard initialWeight > 0 else { return nil }
        guard targetWeight > 0 else { return nil }
        
        let user = User(nickname: nickname, initialWeight: initialWeight, targetWeight: targetWeight, avatarData: avatarData)
        CoreDataManager.shared.saveContext()
        return user
    }
    
    func getAllUsers() -> [User] {
        let sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return CoreDataManager.shared.fetch(User.self, sortDescriptors: sortDescriptors)
    }
    
    func getUser(with id: UUID) -> User? {
        let predicate = NSPredicate(format: "id == %@", id as CVarArg)
        let users = CoreDataManager.shared.fetch(User.self, predicate: predicate)
        return users.first
    }
    
    func deleteUser(_ user: User) -> Bool {
        if let currentUser = getCurrentUser(), currentUser.id == user.id {
            clearCurrentUser()
        }
        CoreDataManager.shared.delete(user)
        return true
    }
    
    func setCurrentUser(_ user: User) {
        if let id = user.id {
            UserDefaults.standard.set(id.uuidString, forKey: currentUserIdKey)
            UserDefaults.standard.synchronize()
        }
    }
    
    func getCurrentUser() -> User? {
        guard let idString = UserDefaults.standard.string(forKey: currentUserIdKey),
              let id = UUID(uuidString: idString) else { return nil }
        return getUser(with: id)
    }
    
    func clearCurrentUser() {
        UserDefaults.standard.removeObject(forKey: currentUserIdKey)
        UserDefaults.standard.synchronize()
    }
}
