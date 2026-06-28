import UIKit

class ViewController: UIViewController {
    
    private let welcomeLabel = UILabel()
    private let avatarImageView = UIImageView()
    private let nicknameLabel = UILabel()
    private let weightInfoLabel = UILabel()
    private let weightChangeLabel = UILabel()
    private let progressLabel = UILabel()
    private let checkInStatusLabel = UILabel()
    private let streakLabel = UILabel()
    private let goCheckInButton = UIButton(type: .system)
    
    private var currentUser: User? {
        didSet {
            updateUI()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        currentUser = UserManager.shared.getCurrentUser()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        currentUser = UserManager.shared.getCurrentUser()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        title = "首页"
        
        welcomeLabel.font = AppFonts.title()
        welcomeLabel.textAlignment = .center
        
        avatarImageView.contentMode = .scaleAspectFit
        avatarImageView.tintColor = AppColors.primary
        
        nicknameLabel.font = AppFonts.subtitle()
        nicknameLabel.textAlignment = .center
        
        weightInfoLabel.font = AppFonts.body()
        weightInfoLabel.textAlignment = .center
        weightInfoLabel.textColor = AppColors.textSecondary
        
        weightChangeLabel.font = AppFonts.body(size: 16)
        weightChangeLabel.textAlignment = .center
        
        progressLabel.font = AppFonts.body()
        progressLabel.textAlignment = .center
        progressLabel.textColor = AppColors.success
        
        checkInStatusLabel.font = AppFonts.body(size: 16)
        checkInStatusLabel.textAlignment = .center
        
        streakLabel.font = AppFonts.body()
        streakLabel.textAlignment = .center
        streakLabel.textColor = AppColors.accent
        
        goCheckInButton.setTitle("去打卡", for: .normal)
        goCheckInButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        goCheckInButton.backgroundColor = AppColors.primary
        goCheckInButton.tintColor = .white
        goCheckInButton.layer.cornerRadius = AppSizes.cornerRadius
        goCheckInButton.addTarget(self, action: #selector(goToCheckIn), for: .touchUpInside)
        
        let stackView = UIStackView(arrangedSubviews: [
            welcomeLabel,
            avatarImageView,
            nicknameLabel,
            weightInfoLabel,
            weightChangeLabel,
            progressLabel,
            checkInStatusLabel,
            streakLabel,
            goCheckInButton
        ])
        stackView.axis = .vertical
        stackView.spacing = AppSizes.spacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppSizes.padding),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppSizes.padding),
            avatarImageView.heightAnchor.constraint(equalToConstant: AppSizes.avatarSize),
            avatarImageView.widthAnchor.constraint(equalToConstant: AppSizes.avatarSize),
            goCheckInButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight)
        ])
    }
    
    private func updateUI() {
        guard let user = currentUser else {
            welcomeLabel.text = "欢迎使用"
            nicknameLabel.text = "请先创建用户"
            weightInfoLabel.text = ""
            weightChangeLabel.text = ""
            progressLabel.text = ""
            checkInStatusLabel.text = ""
            streakLabel.text = ""
            avatarImageView.image = UIImage(systemName: "person.circle.fill")
            goCheckInButton.isHidden = true
            return
        }
        
        goCheckInButton.isHidden = false
        welcomeLabel.text = "欢迎回来！"
        nicknameLabel.text = user.nickname
        
        if let image = user.avatarImage {
            avatarImageView.image = image
            avatarImageView.tintColor = nil
        } else {
            avatarImageView.image = UIImage(systemName: "person.circle.fill")
            avatarImageView.tintColor = AppColors.primary
        }
        
        let unit = AppSettings.currentWeightUnit
        let currentWeight = String(format: "%.1f", user.currentWeight * unit.displayRate)
        let targetWeight = String(format: "%.1f", user.targetWeight * unit.displayRate)
        let initialWeight = String(format: "%.1f", user.initialWeight * unit.displayRate)
        let weightLoss = String(format: "%.1f", user.weightLoss * unit.displayRate)
        
        weightInfoLabel.text = "初始: \(initialWeight)\(unit.rawValue) | 当前: \(currentWeight)\(unit.rawValue) | 目标: \(targetWeight)\(unit.rawValue)"
        
        if let change = WeightManager.shared.getWeightChange(for: user) {
            let displayChange = change * unit.displayRate
            if change > 0 {
                weightChangeLabel.text = "⬇️ 较上次减少 \(String(format: "%.1f", displayChange))\(unit.rawValue)"
                weightChangeLabel.textColor = AppColors.success
            } else if change < 0 {
                weightChangeLabel.text = "⬆️ 较上次增加 \(String(format: "%.1f", abs(displayChange)))\(unit.rawValue)"
                weightChangeLabel.textColor = AppColors.error
            } else {
                weightChangeLabel.text = "➡️ 体重无变化"
                weightChangeLabel.textColor = AppColors.textGray
            }
        } else {
            weightChangeLabel.text = "📝 记录你的第一条体重"
            weightChangeLabel.textColor = AppColors.textGray
        }
        
        if user.weightLoss > 0 {
            progressLabel.text = "已减重 \(weightLoss)\(unit.rawValue)，完成度 \(String(format: "%.1f", user.progress))%"
        } else {
            progressLabel.text = "开始你的减重之旅吧！"
        }
        
        let hasCheckedIn = CheckInManager.shared.hasCheckedInToday(user: user)
        if hasCheckedIn {
            checkInStatusLabel.text = "✅ 今日已打卡"
            checkInStatusLabel.textColor = AppColors.success
            goCheckInButton.setTitle("今日已打卡", for: .normal)
            goCheckInButton.backgroundColor = .gray
            goCheckInButton.isEnabled = false
        } else {
            checkInStatusLabel.text = "⏰ 今日未打卡"
            checkInStatusLabel.textColor = AppColors.accent
            goCheckInButton.setTitle("去打卡", for: .normal)
            goCheckInButton.backgroundColor = AppColors.primary
            goCheckInButton.isEnabled = true
        }
        
        let streakDays = CheckInManager.shared.getStreakDays(user: user)
        streakLabel.text = "🔥 连续打卡 \(streakDays) 天"
    }
    
    @objc private func goToCheckIn() {
        let checkInVC = CheckInViewController()
        navigationController?.pushViewController(checkInVC, animated: true)
    }
}