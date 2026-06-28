import UIKit

class UserListViewController: UIViewController {
    
    private let tableView = UITableView()
    private var users: [User] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadUsers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadUsers()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "用户列表"
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UserTableViewCell.self, forCellReuseIdentifier: "UserCell")
        tableView.dataSource = self
        tableView.delegate = self
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    private func loadUsers() {
        users = UserManager.shared.getAllUsers()
        tableView.reloadData()
    }
    
    private func showDeleteAlert(for user: User) {
        let alert = UIAlertController(title: "删除用户", message: "确定要删除用户 \(user.nickname ?? "") 吗？", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            UserManager.shared.deleteUser(user)
            self?.loadUsers()
        })
        present(alert, animated: true)
    }
}

extension UserListViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        users.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "UserCell", for: indexPath) as! UserTableViewCell
        let user = users[indexPath.row]
        cell.configure(with: user)
        return cell
    }
}

extension UserListViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let user = users[indexPath.row]
        UserManager.shared.setCurrentUser(user)
        navigationController?.popToRootViewController(animated: true)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] _, _, completion in
            guard let user = self?.users[indexPath.row] else {
                completion(false)
                return
            }
            self?.showDeleteAlert(for: user)
            completion(true)
        }
        deleteAction.backgroundColor = .red
        
        let config = UISwipeActionsConfiguration(actions: [deleteAction])
        return config
    }
}

class UserTableViewCell: UITableViewCell {
    
    private let avatarImageView = UIImageView()
    private let nicknameLabel = UILabel()
    private let weightLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        avatarImageView.contentMode = .scaleAspectFit
        avatarImageView.tintColor = .systemBlue
        
        nicknameLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        
        weightLabel.font = UIFont.systemFont(ofSize: 14)
        weightLabel.textColor = .gray
        
        let stackView = UIStackView(arrangedSubviews: [avatarImageView, nicknameLabel, weightLabel])
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            avatarImageView.heightAnchor.constraint(equalToConstant: 44),
            avatarImageView.widthAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    func configure(with user: User) {
        if let image = user.avatarImage {
            avatarImageView.image = image
            avatarImageView.tintColor = nil
        } else {
            avatarImageView.image = UIImage(systemName: "person.circle.fill")
            avatarImageView.tintColor = .systemBlue
        }
        nicknameLabel.text = user.nickname
        weightLabel.text = "当前: \(String(format: "%.1f", user.currentWeight))kg / 目标: \(String(format: "%.1f", user.targetWeight))kg"
    }
}
