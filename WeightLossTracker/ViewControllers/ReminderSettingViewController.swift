import UIKit

class ReminderSettingViewController: UIViewController {
    
    private let titleLabel = UILabel()
    private let enabledSwitch = UISwitch()
    private let enabledLabel = UILabel()
    private let timeLabel = UILabel()
    private let datePicker = UIDatePicker()
    private let statusLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    
    private var currentUser: User?
    private var currentSetting: ReminderSetting?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        currentUser = UserManager.shared.getCurrentUser()
        loadCurrentSetting()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        title = "提醒设置"
        
        titleLabel.font = AppFonts.title()
        titleLabel.textAlignment = .center
        titleLabel.text = "每日打卡提醒"
        
        enabledLabel.font = AppFonts.subtitle()
        enabledLabel.text = "开启提醒"
        enabledSwitch.onTintColor = AppColors.primary
        enabledSwitch.addTarget(self, action: #selector(handleSwitchChange), for: .valueChanged)
        
        timeLabel.font = AppFonts.subtitle()
        timeLabel.text = "提醒时间"
        
        datePicker.datePickerMode = .time
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.minuteInterval = 15
        
        statusLabel.font = AppFonts.body()
        statusLabel.textAlignment = .center
        statusLabel.textColor = AppColors.textGray
        
        saveButton.setTitle("保存设置", for: .normal)
        saveButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        saveButton.backgroundColor = AppColors.primary
        saveButton.tintColor = .white
        saveButton.layer.cornerRadius = AppSizes.cornerRadius
        saveButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight).isActive = true
        saveButton.addTarget(self, action: #selector(handleSave), for: .touchUpInside)
        
        let enabledStackView = UIStackView(arrangedSubviews: [enabledLabel, enabledSwitch])
        enabledStackView.axis = .horizontal
        enabledStackView.alignment = .center
        enabledStackView.spacing = AppSizes.spacing
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, enabledStackView, timeLabel, datePicker, statusLabel, saveButton])
        stackView.axis = .vertical
        stackView.spacing = AppSizes.spacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppSizes.padding),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppSizes.padding),
            datePicker.heightAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    private func loadCurrentSetting() {
        guard let user = currentUser else { return }
        
        currentSetting = ReminderManager.shared.getReminderSetting(for: user)
        
        if let setting = currentSetting {
            enabledSwitch.isOn = setting.enabled
            if let time = setting.reminderTime {
                datePicker.date = time
            }
            updateStatusLabel()
        } else {
            enabledSwitch.isOn = false
            let defaultTime = Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date()
            datePicker.date = defaultTime
            statusLabel.text = "提醒功能未开启"
        }
    }
    
    @objc private func handleSwitchChange() {
        updateStatusLabel()
    }
    
    private func updateStatusLabel() {
        if enabledSwitch.isOn {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            formatter.dateStyle = .none
            statusLabel.text = "⏰ 每日 \(formatter.string(from: datePicker.date)) 提醒打卡"
            statusLabel.textColor = .systemGreen
        } else {
            statusLabel.text = "提醒功能已关闭"
            statusLabel.textColor = .gray
        }
    }
    
    @objc private func handleSave() {
        guard let user = currentUser else {
            let alert = UIAlertController(title: "错误", message: "请先登录", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default))
            present(alert, animated: true)
            return
        }
        
        if enabledSwitch.isOn {
            ReminderManager.shared.requestNotificationPermission()
        }
        
        let success = ReminderManager.shared.setReminder(time: datePicker.date, enabled: enabledSwitch.isOn, user: user)
        
        if success {
            let alert = UIAlertController(title: "保存成功", message: enabledSwitch.isOn ? "提醒已设置，记得按时打卡！" : "提醒已关闭", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
                self?.navigationController?.popViewController(animated: true)
            })
            present(alert, animated: true)
        } else {
            let alert = UIAlertController(title: "保存失败", message: "请稍后重试", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default))
            present(alert, animated: true)
        }
    }
}