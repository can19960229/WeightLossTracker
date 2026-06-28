import UIKit

class SettingsViewController: UIViewController {
    
    private let tableView = UITableView()
    private let settingsData: [SettingSection] = [
        SettingSection(
            title: "管理",
            items: [
                SettingItem(title: "用户管理", icon: "person", type: .navigation),
                SettingItem(title: "提醒设置", icon: "bell", type: .navigation)
            ]
        ),
        SettingSection(
            title: "偏好设置",
            items: [
                SettingItem(title: "单位设置", icon: "scale", type: .switcher)
            ]
        ),
        SettingSection(
            title: "关于",
            items: [
                SettingItem(title: "关于", icon: "info.circle", type: .about)
            ]
        )
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        title = "设置"
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(SettingsCell.self, forCellReuseIdentifier: SettingsCell.reuseIdentifier)
        tableView.tableHeaderView = UIView()
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .singleLine
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func showAboutAlert() {
        let alert = UIAlertController(
            title: AppInfo.appName,
            message: "版本: \(AppInfo.version)\n\n一款帮助你追踪减重进度的应用。记录体重、拍照对比、查看统计，让减重更有动力！",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

extension SettingsViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        settingsData.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        settingsData[section].items.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        settingsData[section].title
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: SettingsCell.reuseIdentifier, for: indexPath) as? SettingsCell else {
            return UITableViewCell()
        }
        
        let item = settingsData[indexPath.section].items[indexPath.row]
        cell.configure(with: item)
        
        if item.type == .switcher {
            cell.switchControl.isOn = AppSettings.currentWeightUnit == .jin
            cell.switchControl.addTarget(self, action: #selector(unitSwitchChanged), for: .valueChanged)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let item = settingsData[indexPath.section].items[indexPath.row]
        
        switch item.type {
        case .navigation:
            handleNavigationItem(item)
        case .about:
            showAboutAlert()
        default:
            break
        }
    }
    
    private func handleNavigationItem(_ item: SettingItem) {
        if item.title == "用户管理" {
            let userListVC = UserListViewController()
            navigationController?.pushViewController(userListVC, animated: true)
        } else if item.title == "提醒设置" {
            let reminderVC = ReminderSettingViewController()
            navigationController?.pushViewController(reminderVC, animated: true)
        }
    }
    
    @objc private func unitSwitchChanged(_ sender: UISwitch) {
        AppSettings.currentWeightUnit = sender.isOn ? .jin : .kg
    }
}

struct SettingSection {
    let title: String
    let items: [SettingItem]
}

struct SettingItem {
    let title: String
    let icon: String
    let type: SettingItemType
}

enum SettingItemType {
    case navigation
    case switcher
    case about
}

class SettingsCell: UITableViewCell {
    static let reuseIdentifier = "SettingsCell"
    
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    let switchControl = UISwitch()
    private let arrowImageView = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = AppColors.primary
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = AppFonts.body()
        titleLabel.textColor = AppColors.text
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        switchControl.isHidden = true
        switchControl.translatesAutoresizingMaskIntoConstraints = false
        
        arrowImageView.image = UIImage(systemName: "chevron.right")
        arrowImageView.tintColor = AppColors.textGray
        arrowImageView.contentMode = .scaleAspectFit
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(switchControl)
        contentView.addSubview(arrowImageView)
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: AppSizes.padding),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: AppSizes.spacing),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            switchControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -AppSizes.padding),
            switchControl.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            arrowImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -AppSizes.padding),
            arrowImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 20),
            arrowImageView.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    func configure(with item: SettingItem) {
        iconImageView.image = UIImage(systemName: item.icon)
        titleLabel.text = item.title
        
        switch item.type {
        case .navigation:
            switchControl.isHidden = true
            arrowImageView.isHidden = false
        case .switcher:
            switchControl.isHidden = false
            arrowImageView.isHidden = true
        case .about:
            switchControl.isHidden = true
            arrowImageView.isHidden = false
        }
    }
}