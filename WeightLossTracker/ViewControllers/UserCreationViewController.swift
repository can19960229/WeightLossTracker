import UIKit

class UserCreationViewController: UIViewController {
    
    private let avatarImageView = UIImageView()
    private let nicknameTextField = UITextField()
    private let initialWeightTextField = UITextField()
    private let targetWeightTextField = UITextField()
    private let createButton = UIButton(type: .system)
    
    private var selectedAvatarData: Data?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "创建用户"
        
        avatarImageView.image = UIImage(systemName: "person.circle.fill")
        avatarImageView.tintColor = .systemBlue
        avatarImageView.contentMode = .scaleAspectFit
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectAvatar)))
        
        nicknameTextField.placeholder = "请输入昵称"
        nicknameTextField.borderStyle = .roundedRect
        
        initialWeightTextField.placeholder = "初始体重 (kg)"
        initialWeightTextField.borderStyle = .roundedRect
        initialWeightTextField.keyboardType = .decimalPad
        
        targetWeightTextField.placeholder = "目标体重 (kg)"
        targetWeightTextField.borderStyle = .roundedRect
        targetWeightTextField.keyboardType = .decimalPad
        
        createButton.setTitle("创建", for: .normal)
        createButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        createButton.addTarget(self, action: #selector(createUser), for: .touchUpInside)
        
        let stackView = UIStackView(arrangedSubviews: [avatarImageView, nicknameTextField, initialWeightTextField, targetWeightTextField, createButton])
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            avatarImageView.heightAnchor.constraint(equalToConstant: 120),
            avatarImageView.widthAnchor.constraint(equalToConstant: 120),
            avatarImageView.centerXAnchor.constraint(equalTo: stackView.centerXAnchor)
        ])
    }
    
    @objc private func selectAvatar() {
        let alert = UIAlertController(title: "选择头像", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "使用默认头像", style: .default) { [weak self] _ in
            self?.selectedAvatarData = nil
            self?.avatarImageView.image = UIImage(systemName: "person.circle.fill")
            self?.avatarImageView.tintColor = .systemBlue
        })
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func createUser() {
        guard let nickname = nicknameTextField.text, !nickname.trimmingCharacters(in: .whitespaces).isEmpty else {
            showError(message: "请输入昵称")
            return
        }
        
        guard let initialWeightText = initialWeightTextField.text,
              let initialWeight = Double(initialWeightText),
              initialWeight > 0 else {
            showError(message: "初始体重必须大于0")
            return
        }
        
        guard let targetWeightText = targetWeightTextField.text,
              let targetWeight = Double(targetWeightText),
              targetWeight > 0 else {
            showError(message: "目标体重必须大于0")
            return
        }
        
        if let user = UserManager.shared.createUser(nickname: nickname, initialWeight: initialWeight, targetWeight: targetWeight, avatarData: selectedAvatarData) {
            UserManager.shared.setCurrentUser(user)
            dismiss(animated: true)
        } else {
            showError(message: "创建用户失败")
        }
    }
    
    private func showError(message: String) {
        let alert = UIAlertController(title: "错误", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}
