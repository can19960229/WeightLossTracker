import UIKit

class CheckInViewController: UIViewController {
    
    private let dateLabel = UILabel()
    private let statusLabel = UILabel()
    private let streakLabel = UILabel()
    private let typeLabel = UILabel()
    private let typeSegmentedControl = UISegmentedControl(items: CheckInType.allCases.map { $0.description })
    private let noteLabel = UILabel()
    private let noteTextView = UITextView()
    private let checkInButton = UIButton(type: .system)
    
    private var currentUser: User?
    private var selectedType: CheckInType {
        CheckInType.allCases[typeSegmentedControl.selectedSegmentIndex]
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        currentUser = UserManager.shared.getCurrentUser()
        updateUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        currentUser = UserManager.shared.getCurrentUser()
        updateUI()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        title = "每日打卡"
        
        dateLabel.font = AppFonts.title()
        dateLabel.textAlignment = .center
        
        statusLabel.font = AppFonts.subtitle()
        statusLabel.textAlignment = .center
        
        streakLabel.font = AppFonts.body()
        streakLabel.textAlignment = .center
        streakLabel.textColor = AppColors.accent
        
        typeLabel.font = AppFonts.body(size: 16)
        typeLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        typeLabel.text = "打卡类型"
        
        typeSegmentedControl.selectedSegmentIndex = 0
        typeSegmentedControl.apportionsSegmentWidthsByContent = true
        typeSegmentedControl.tintColor = AppColors.primary
        
        noteLabel.font = AppFonts.body(size: 16)
        noteLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        noteLabel.text = "备注"
        
        noteTextView.layer.borderWidth = 1
        noteTextView.layer.borderColor = UIColor.lightGray.cgColor
        noteTextView.layer.cornerRadius = AppSizes.cornerRadius
        noteTextView.font = AppFonts.body()
        noteTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        noteTextView.placeholder = "记录一下今天的努力..."
        
        checkInButton.setTitle("完成打卡", for: .normal)
        checkInButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        checkInButton.backgroundColor = AppColors.primary
        checkInButton.tintColor = .white
        checkInButton.layer.cornerRadius = AppSizes.cornerRadius
        checkInButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight).isActive = true
        checkInButton.addTarget(self, action: #selector(handleCheckIn), for: .touchUpInside)
        
        let stackView = UIStackView(arrangedSubviews: [dateLabel, statusLabel, streakLabel, typeLabel, typeSegmentedControl, noteLabel, noteTextView, checkInButton])
        stackView.axis = .vertical
        stackView.spacing = AppSizes.spacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppSizes.padding),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppSizes.padding),
            noteTextView.heightAnchor.constraint(equalToConstant: 120)
        ])
    }
    
    private func updateUI() {
        guard let user = currentUser else {
            dateLabel.text = ""
            statusLabel.text = "请先登录"
            streakLabel.text = ""
            checkInButton.isEnabled = false
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        dateLabel.text = formatter.string(from: Date())
        
        let hasCheckedIn = CheckInManager.shared.hasCheckedInToday(user: user)
        if hasCheckedIn {
            statusLabel.text = "✅ 今日已打卡"
            statusLabel.textColor = .systemGreen
            checkInButton.setTitle("今日已打卡", for: .normal)
            checkInButton.backgroundColor = .gray
            checkInButton.isEnabled = false
            typeSegmentedControl.isUserInteractionEnabled = false
            noteTextView.isEditable = false
            
            if let todayCheckIn = CheckInManager.shared.getCheckIn(for: Date(), user: user) {
                noteTextView.text = todayCheckIn.note ?? ""
                if let index = CheckInType.allCases.firstIndex(of: todayCheckIn.typeEnum) {
                    typeSegmentedControl.selectedSegmentIndex = index
                }
            }
        } else {
            statusLabel.text = "⏰ 今日未打卡"
            statusLabel.textColor = .systemOrange
            checkInButton.setTitle("完成打卡", for: .normal)
            checkInButton.backgroundColor = .systemBlue
            checkInButton.isEnabled = true
            typeSegmentedControl.isUserInteractionEnabled = true
            noteTextView.isEditable = true
            noteTextView.text = ""
        }
        
        let streakDays = CheckInManager.shared.getStreakDays(user: user)
        streakLabel.text = "🔥 连续打卡 \(streakDays) 天"
    }
    
    @objc private func handleCheckIn() {
        guard let user = currentUser else { return }
        
        let checkIn = CheckInManager.shared.createCheckIn(
            date: Date(),
            type: selectedType,
            note: noteTextView.text ?? "",
            user: user
        )
        
        if checkIn != nil {
            let alert = UIAlertController(title: "打卡成功", message: "恭喜你完成今日打卡！", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        } else {
            let alert = UIAlertController(title: "打卡失败", message: "请稍后重试", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default))
            present(alert, animated: true)
        }
    }
}

extension UITextView {
    var placeholder: String? {
        get {
            guard let placeholderLabel = subviews.compactMap({ $0 as? UILabel }).first, placeholderLabel.tag == 999 else { return nil }
            return placeholderLabel.text
        }
        set {
            if let placeholderLabel = subviews.compactMap({ $0 as? UILabel }).first, placeholderLabel.tag == 999 {
                placeholderLabel.text = newValue
                return
            }
            guard let newValue = newValue else { return }
            let placeholderLabel = UILabel()
            placeholderLabel.text = newValue
            placeholderLabel.textColor = .placeholderText
            placeholderLabel.font = font
            placeholderLabel.sizeToFit()
            placeholderLabel.tag = 999
            placeholderLabel.frame.origin = CGPoint(x: 8, y: 8)
            addSubview(placeholderLabel)
        }
    }
}