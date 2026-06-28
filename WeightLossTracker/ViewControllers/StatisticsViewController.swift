import UIKit

class StatisticsViewController: UIViewController {
    
    private let progressCardView = UIView()
    private let progressTitleLabel = UILabel()
    private let progressInfoLabel = UILabel()
    private let progressBar = UIProgressView()
    private let progressPercentLabel = UILabel()
    
    private let weightLossCardView = UIView()
    private let weightLossTitleLabel = UILabel()
    private let weightLossValueLabel = UILabel()
    
    private let weeklyCardView = UIView()
    private let weeklyTitleLabel = UILabel()
    private let weeklyValueLabel = UILabel()
    
    private let monthlyCardView = UIView()
    private let monthlyTitleLabel = UILabel()
    private let monthlyValueLabel = UILabel()
    
    private let historyTitleLabel = UILabel()
    private let checkInTableView = UITableView()
    
    private var currentUser: User?
    private var checkInHistory: [CheckIn] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        
        title = "数据统计"
        
        progressCardView.backgroundColor = .white
        progressCardView.layer.cornerRadius = 12
        progressCardView.layer.shadowColor = UIColor.black.cgColor
        progressCardView.layer.shadowOpacity = 0.1
        progressCardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        progressCardView.layer.shadowRadius = 8
        
        progressTitleLabel.font = AppFonts.body(size: 16)
        progressTitleLabel.text = "减肥进度"
        
        progressInfoLabel.font = AppFonts.body(size: 14)
        progressInfoLabel.textColor = AppColors.textGray
        
        progressBar.progressViewStyle = .default
        progressBar.tintColor = AppColors.success
        
        progressPercentLabel.font = AppFonts.body(size: 16)
        progressPercentLabel.textColor = AppColors.success
        
        let progressStackView = UIStackView(arrangedSubviews: [progressTitleLabel, progressInfoLabel, progressBar, progressPercentLabel])
        progressStackView.axis = .vertical
        progressStackView.spacing = 8
        progressStackView.translatesAutoresizingMaskIntoConstraints = false
        progressCardView.addSubview(progressStackView)
        
        NSLayoutConstraint.activate([
            progressStackView.topAnchor.constraint(equalTo: progressCardView.topAnchor, constant: 16),
            progressStackView.leadingAnchor.constraint(equalTo: progressCardView.leadingAnchor, constant: 16),
            progressStackView.trailingAnchor.constraint(equalTo: progressCardView.trailingAnchor, constant: -16),
            progressStackView.bottomAnchor.constraint(equalTo: progressCardView.bottomAnchor, constant: -16)
        ])
        
        weightLossCardView.backgroundColor = .white
        weightLossCardView.layer.cornerRadius = 12
        weightLossCardView.layer.shadowColor = UIColor.black.cgColor
        weightLossCardView.layer.shadowOpacity = 0.1
        weightLossCardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        weightLossCardView.layer.shadowRadius = 8
        
        weightLossTitleLabel.font = AppFonts.body(size: 14)
        weightLossTitleLabel.textColor = AppColors.textGray
        weightLossTitleLabel.text = "累计减重"
        
        weightLossValueLabel.font = AppFonts.title(size: 28)
        weightLossValueLabel.textColor = AppColors.success
        
        let weightLossStackView = UIStackView(arrangedSubviews: [weightLossTitleLabel, weightLossValueLabel])
        weightLossStackView.axis = .vertical
        weightLossStackView.spacing = 4
        weightLossStackView.alignment = .center
        weightLossStackView.translatesAutoresizingMaskIntoConstraints = false
        weightLossCardView.addSubview(weightLossStackView)
        
        NSLayoutConstraint.activate([
            weightLossStackView.centerXAnchor.constraint(equalTo: weightLossCardView.centerXAnchor),
            weightLossStackView.centerYAnchor.constraint(equalTo: weightLossCardView.centerYAnchor)
        ])
        
        weeklyCardView.backgroundColor = .white
        weeklyCardView.layer.cornerRadius = 12
        weeklyCardView.layer.shadowColor = UIColor.black.cgColor
        weeklyCardView.layer.shadowOpacity = 0.1
        weeklyCardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        weeklyCardView.layer.shadowRadius = 8
        
        weeklyTitleLabel.font = AppFonts.body(size: 14)
        weeklyTitleLabel.textColor = AppColors.textGray
        weeklyTitleLabel.text = "本周打卡"
        
        weeklyValueLabel.font = AppFonts.title(size: 28)
        weeklyValueLabel.textColor = AppColors.primary
        
        let weeklyStackView = UIStackView(arrangedSubviews: [weeklyTitleLabel, weeklyValueLabel])
        weeklyStackView.axis = .vertical
        weeklyStackView.spacing = 4
        weeklyStackView.alignment = .center
        weeklyStackView.translatesAutoresizingMaskIntoConstraints = false
        weeklyCardView.addSubview(weeklyStackView)
        
        NSLayoutConstraint.activate([
            weeklyStackView.centerXAnchor.constraint(equalTo: weeklyCardView.centerXAnchor),
            weeklyStackView.centerYAnchor.constraint(equalTo: weeklyCardView.centerYAnchor)
        ])
        
        monthlyCardView.backgroundColor = .white
        monthlyCardView.layer.cornerRadius = 12
        monthlyCardView.layer.shadowColor = UIColor.black.cgColor
        monthlyCardView.layer.shadowOpacity = 0.1
        monthlyCardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        monthlyCardView.layer.shadowRadius = 8
        
        monthlyTitleLabel.font = AppFonts.body(size: 14)
        monthlyTitleLabel.textColor = AppColors.textGray
        monthlyTitleLabel.text = "本月打卡"
        
        monthlyValueLabel.font = AppFonts.title(size: 28)
        monthlyValueLabel.textColor = AppColors.accent
        
        let monthlyStackView = UIStackView(arrangedSubviews: [monthlyTitleLabel, monthlyValueLabel])
        monthlyStackView.axis = .vertical
        monthlyStackView.spacing = 4
        monthlyStackView.alignment = .center
        monthlyStackView.translatesAutoresizingMaskIntoConstraints = false
        monthlyCardView.addSubview(monthlyStackView)
        
        NSLayoutConstraint.activate([
            monthlyStackView.centerXAnchor.constraint(equalTo: monthlyCardView.centerXAnchor),
            monthlyStackView.centerYAnchor.constraint(equalTo: monthlyCardView.centerYAnchor)
        ])
        
        let statsRowStackView = UIStackView(arrangedSubviews: [weightLossCardView, weeklyCardView, monthlyCardView])
        statsRowStackView.axis = .horizontal
        statsRowStackView.spacing = 12
        statsRowStackView.distribution = .fillEqually
        
        historyTitleLabel.font = AppFonts.subtitle()
        historyTitleLabel.text = "历史打卡记录"
        
        checkInTableView.register(CheckInCell.self, forCellReuseIdentifier: "CheckInCell")
        checkInTableView.dataSource = self
        checkInTableView.delegate = self
        checkInTableView.rowHeight = UITableView.automaticDimension
        checkInTableView.estimatedRowHeight = 80
        checkInTableView.backgroundColor = .clear
        
        let mainStackView = UIStackView(arrangedSubviews: [progressCardView, statsRowStackView, historyTitleLabel, checkInTableView])
        mainStackView.axis = .vertical
        mainStackView.spacing = 16
        mainStackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStackView)
        
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            mainStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mainStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            weightLossCardView.heightAnchor.constraint(equalToConstant: 100),
            weeklyCardView.heightAnchor.constraint(equalToConstant: 100),
            monthlyCardView.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    private func loadData() {
        currentUser = UserManager.shared.getCurrentUser()
        
        guard let user = currentUser else {
            return
        }
        
        let progress = StatisticsManager.shared.getWeightProgress(user: user)
        let currentWeight = user.currentWeight
        let targetWeight = user.targetWeight
        
        progressInfoLabel.text = "\(String(format: "%.1f", currentWeight))kg / \(String(format: "%.1f", targetWeight))kg"
        progressBar.progress = Float(min(1.0, progress / 100))
        progressPercentLabel.text = "\(String(format: "%.1f", progress))%"
        
        let totalWeightLoss = StatisticsManager.shared.getTotalWeightLoss(user: user)
        weightLossValueLabel.text = "\(String(format: "%.1f", totalWeightLoss))kg"
        
        let weeklyCount = StatisticsManager.shared.getWeeklyCheckInCount(user: user)
        weeklyValueLabel.text = "\(weeklyCount)"
        
        let monthlyCount = StatisticsManager.shared.getMonthlyCheckInCount(user: user)
        monthlyValueLabel.text = "\(monthlyCount)"
        
        checkInHistory = StatisticsManager.shared.getCheckInHistory(user: user, days: 30)
        checkInTableView.reloadData()
    }
}

extension StatisticsViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return checkInHistory.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CheckInCell", for: indexPath) as! CheckInCell
        let checkIn = checkInHistory[indexPath.row]
        cell.configure(with: checkIn)
        return cell
    }
}

class CheckInCell: UITableViewCell {
    
    private let dateLabel = UILabel()
    private let typeLabel = UILabel()
    private let noteLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .white
        layer.cornerRadius = 8
        clipsToBounds = true
        
        dateLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        dateLabel.textColor = .systemBlue
        
        typeLabel.font = UIFont.systemFont(ofSize: 14)
        typeLabel.textColor = .systemGreen
        
        noteLabel.font = UIFont.systemFont(ofSize: 12)
        noteLabel.textColor = .gray
        noteLabel.numberOfLines = 0
        
        let stackView = UIStackView(arrangedSubviews: [dateLabel, typeLabel, noteLabel])
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with checkIn: CheckIn) {
        if let date = checkIn.date {
            dateLabel.text = DateFormatterManager.shared.string(from: date, formatter: DateFormatterManager.shared.displayDateFormatter)
        } else {
            dateLabel.text = ""
        }
        
        typeLabel.text = "类型: \(checkIn.typeEnum.description)"
        
        if let note = checkIn.note, !note.isEmpty {
            noteLabel.text = "备注: \(note)"
        } else {
            noteLabel.text = ""
        }
    }
}