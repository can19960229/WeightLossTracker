import UIKit

class WeightTabViewController: UIViewController {
    
    private let segmentedControl = UISegmentedControl(items: ["记录体重", "趋势图表"])
    private let recordViewController = WeightRecordViewController()
    private let chartViewController = WeightChartViewController()
    
    private var currentViewController: UIViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        switchToViewController(at: 0)
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        title = "体重"
        
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.tintColor = AppColors.primary
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(segmentedControl)
        
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: AppSizes.padding),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppSizes.padding),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppSizes.padding)
        ])
    }
    
    @objc private func segmentedControlChanged() {
        switchToViewController(at: segmentedControl.selectedSegmentIndex)
    }
    
    private func switchToViewController(at index: Int) {
        currentViewController?.willMove(toParent: nil)
        currentViewController?.view.removeFromSuperview()
        currentViewController?.removeFromParent()
        
        let viewController: UIViewController
        
        if index == 0 {
            viewController = recordViewController
        } else {
            viewController = chartViewController
        }
        
        addChild(viewController)
        viewController.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(viewController.view)
        viewController.didMove(toParent: self)
        
        NSLayoutConstraint.activate([
            viewController.view.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: AppSizes.spacing),
            viewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            viewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            viewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        currentViewController = viewController
    }
}