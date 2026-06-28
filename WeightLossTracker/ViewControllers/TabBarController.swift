import UIKit

class TabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }
    
    private func setupTabBar() {
        tabBar.backgroundColor = AppColors.tabBarBackground
        tabBar.tintColor = AppColors.tabBarSelected
        tabBar.unselectedItemTintColor = AppColors.tabBarUnselected
        tabBar.barTintColor = AppColors.tabBarBackground
        tabBar.isTranslucent = false
    }
    
    private func setupViewControllers() {
        let viewControllers = [
            createNavigationController(with: ViewController(), title: "首页", imageName: "house"),
            createNavigationController(with: WeightTabViewController(), title: "体重", imageName: "scale"),
            createNavigationController(with: PhotoListViewController(), title: "照片", imageName: "camera"),
            createNavigationController(with: StatisticsViewController(), title: "统计", imageName: "barchart"),
            createNavigationController(with: SettingsViewController(), title: "设置", imageName: "gear")
        ]
        
        self.viewControllers = viewControllers
    }
    
    private func createNavigationController(with rootViewController: UIViewController, title: String, imageName: String) -> UINavigationController {
        let navigationController = UINavigationController(rootViewController: rootViewController)
        navigationController.navigationBar.barTintColor = AppColors.background
        navigationController.navigationBar.tintColor = AppColors.primary
        navigationController.navigationBar.titleTextAttributes = [
            NSAttributedString.Key.font: AppFonts.subtitle(),
            NSAttributedString.Key.foregroundColor: AppColors.text
        ]
        
        let tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: imageName),
            selectedImage: UIImage(systemName: imageName + ".fill")
        )
        tabBarItem.setTitleTextAttributes([
            NSAttributedString.Key.font: AppFonts.tabBarItem(),
            NSAttributedString.Key.foregroundColor: AppColors.tabBarSelected
        ], for: .selected)
        tabBarItem.setTitleTextAttributes([
            NSAttributedString.Key.font: AppFonts.tabBarItem(),
            NSAttributedString.Key.foregroundColor: AppColors.tabBarUnselected
        ], for: .normal)
        
        navigationController.tabBarItem = tabBarItem
        rootViewController.title = title
        
        return navigationController
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkUserStatus()
    }
    
    private func checkUserStatus() {
        guard UserManager.shared.getCurrentUser() == nil else { return }
        
        DispatchQueue.main.async { [weak self] in
            let creationVC = UserCreationViewController()
            creationVC.modalPresentationStyle = .fullScreen
            self?.present(creationVC, animated: true)
        }
    }
}