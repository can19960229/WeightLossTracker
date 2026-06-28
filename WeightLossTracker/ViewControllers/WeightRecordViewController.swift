import UIKit

enum WeightUnit: String, CaseIterable {
    case kg = "公斤"
    case jin = "斤"
    
    var conversionRate: Double {
        switch self {
        case .kg: return 1.0
        case .jin: return 0.5
        }
    }
}

class WeightRecordViewController: UIViewController {
    
    private let dateLabel = UILabel()
    private let weightLabel = UILabel()
    private let weightTextField = UITextField()
    private let unitLabel = UILabel()
    private let unitSegmentedControl = UISegmentedControl(items: WeightUnit.allCases.map { $0.rawValue })
    private let noteLabel = UILabel()
    private let noteTextView = UITextView()
    private let lastRecordLabel = UILabel()
    private let weightChangeLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    
    private var currentUser: User?
    private var selectedUnit: WeightUnit {
        WeightUnit.allCases[unitSegmentedControl.selectedSegmentIndex]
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
        title = "记录体重"
        
        dateLabel.font = AppFonts.title()
        dateLabel.textAlignment = .center
        
        weightLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        weightLabel.text = "体重"
        
        weightTextField.keyboardType = .decimalPad
        weightTextField.font = AppFonts.title(size: 24)
        weightTextField.textAlignment = .center
        weightTextField.placeholder = "请输入体重"
        weightTextField.layer.borderWidth = 1
        weightTextField.layer.borderColor = UIColor.lightGray.cgColor
        weightTextField.layer.cornerRadius = AppSizes.cornerRadius
        
        unitLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        unitLabel.text = "单位"
        
        unitSegmentedControl.selectedSegmentIndex = 0
        unitSegmentedControl.apportionsSegmentWidthsByContent = true
        unitSegmentedControl.tintColor = AppColors.primary
        
        noteLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        noteLabel.text = "备注"
        
        noteTextView.layer.borderWidth = 1
        noteTextView.layer.borderColor = UIColor.lightGray.cgColor
        noteTextView.layer.cornerRadius = AppSizes.cornerRadius
        noteTextView.font = AppFonts.body()
        noteTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        noteTextView.placeholder = "记录一下今天的感受..."
        
        lastRecordLabel.font = AppFonts.body()
        lastRecordLabel.textAlignment = .center
        lastRecordLabel.textColor = AppColors.textGray
        
        weightChangeLabel.font = AppFonts.body(size: 16)
        weightChangeLabel.textAlignment = .center
        
        saveButton.setTitle("保存记录", for: .normal)
        saveButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        saveButton.backgroundColor = AppColors.primary
        saveButton.tintColor = .white
        saveButton.layer.cornerRadius = AppSizes.cornerRadius
        saveButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight).isActive = true
        saveButton.addTarget(self, action: #selector(handleSave), for: .touchUpInside)
        
        let stackView = UIStackView(arrangedSubviews: [dateLabel, lastRecordLabel, weightChangeLabel, weightLabel, weightTextField, unitLabel, unitSegmentedControl, noteLabel, noteTextView, saveButton])
        stackView.axis = .vertical
        stackView.spacing = AppSizes.spacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppSizes.padding),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppSizes.padding),
            noteTextView.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    private func updateUI() {
        guard let user = currentUser else {
            dateLabel.text = ""
            lastRecordLabel.text = "请先登录"
            weightChangeLabel.text = ""
            saveButton.isEnabled = false
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        dateLabel.text = formatter.string(from: Date())
        
        let latestWeight = WeightManager.shared.getLatestWeight(for: user)
        let weightChange = WeightManager.shared.getWeightChange(for: user)
        
        if let latest = latestWeight {
            let displayWeight = latest * selectedUnit.conversionRate
            lastRecordLabel.text = "上次记录: \(String(format: "%.1f", displayWeight))\(selectedUnit.rawValue)"
            
            if let change = weightChange {
                let displayChange = change * selectedUnit.conversionRate
                if displayChange > 0 {
                    weightChangeLabel.text = "⬇️ 较上次减少 \(String(format: "%.1f", displayChange))\(selectedUnit.rawValue)"
                    weightChangeLabel.textColor = .systemGreen
                } else if displayChange < 0 {
                    weightChangeLabel.text = "⬆️ 较上次增加 \(String(format: "%.1f", abs(displayChange)))\(selectedUnit.rawValue)"
                    weightChangeLabel.textColor = .systemRed
                } else {
                    weightChangeLabel.text = "➡️ 体重无变化"
                    weightChangeLabel.textColor = .gray
                }
            } else {
                weightChangeLabel.text = "这是你的第一条记录"
                weightChangeLabel.textColor = .gray
            }
        } else {
            lastRecordLabel.text = "暂无体重记录"
            weightChangeLabel.text = ""
        }
        
        saveButton.isEnabled = true
    }
    
    @objc private func handleSave() {
        guard let user = currentUser, let text = weightTextField.text, !text.isEmpty else {
            showAlert(title: "输入错误", message: "请输入体重")
            return
        }
        
        guard let inputWeight = Double(text) else {
            showAlert(title: "输入错误", message: "请输入有效的体重数值")
            return
        }
        
        if inputWeight <= 0 || inputWeight > 500 {
            showAlert(title: "输入错误", message: "请输入合理的体重范围")
            return
        }
        
        let weightInKg = inputWeight * selectedUnit.conversionRate
        
        let record = WeightManager.shared.createWeightRecord(
            date: Date(),
            weight: weightInKg,
            note: noteTextView.text ?? "",
            user: user
        )
        
        if record != nil {
            let alert = UIAlertController(title: "保存成功", message: "体重记录已保存！", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        } else {
            showAlert(title: "保存失败", message: "请稍后重试")
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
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