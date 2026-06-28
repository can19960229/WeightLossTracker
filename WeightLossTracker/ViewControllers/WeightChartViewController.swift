import UIKit

class WeightChartViewController: UIViewController {
    
    private let periodSegmentedControl = UISegmentedControl(items: ["最近7天", "最近30天"])
    private let chartView = WeightChartView()
    private let statisticsLabel = UILabel()
    private let recordButton = UIButton(type: .system)
    
    private var currentUser: User?
    private var selectedDays: Int = 7
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        currentUser = UserManager.shared.getCurrentUser()
        periodSegmentedControl.addTarget(self, action: #selector(periodChanged), for: .valueChanged)
        updateChart()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        currentUser = UserManager.shared.getCurrentUser()
        updateChart()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "体重趋势"
        
        periodSegmentedControl.selectedSegmentIndex = 0
        periodSegmentedControl.apportionsSegmentWidthsByContent = true
        
        chartView.backgroundColor = .white
        chartView.layer.borderWidth = 1
        chartView.layer.borderColor = UIColor.lightGray.cgColor
        chartView.layer.cornerRadius = 8
        
        statisticsLabel.font = UIFont.systemFont(ofSize: 16)
        statisticsLabel.textAlignment = .center
        statisticsLabel.numberOfLines = 0
        
        recordButton.setTitle("记录体重", for: .normal)
        recordButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        recordButton.backgroundColor = .systemBlue
        recordButton.tintColor = .white
        recordButton.layer.cornerRadius = 8
        recordButton.addTarget(self, action: #selector(goToRecord), for: .touchUpInside)
        
        let stackView = UIStackView(arrangedSubviews: [periodSegmentedControl, chartView, statisticsLabel, recordButton])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            chartView.heightAnchor.constraint(equalToConstant: 300),
            recordButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func periodChanged() {
        selectedDays = periodSegmentedControl.selectedSegmentIndex == 0 ? 7 : 30
        updateChart()
    }
    
    private func updateChart() {
        guard let user = currentUser else {
            chartView.data = []
            statisticsLabel.text = "请先登录"
            return
        }
        
        let records = WeightManager.shared.getWeightRecords(for: user, days: selectedDays)
        chartView.data = records
        
        updateStatistics(records: records)
    }
    
    private func updateStatistics(records: [WeightRecord]) {
        guard !records.isEmpty else {
            statisticsLabel.text = "暂无数据"
            return
        }
        
        let weights = records.map { $0.weight }
        let validWeights = weights.filter { $0 > 0 }
        guard !validWeights.isEmpty else {
            statisticsLabel.text = "暂无有效数据"
            return
        }
        
        let minWeight = validWeights.min() ?? 0
        let maxWeight = validWeights.max() ?? 0
        let avgWeight = validWeights.reduce(0, +) / Double(validWeights.count)
        
        var changeText = ""
        if records.count >= 2 {
            let first = records.first?.weight ?? 0
            let last = records.last?.weight ?? 0
            let change = last - first
            if change > 0 {
                changeText = "，期间增加 \(String(format: "%.1f", change))kg"
            } else if change < 0 {
                changeText = "，期间减少 \(String(format: "%.1f", abs(change)))kg"
            } else {
                changeText = "，期间无变化"
            }
        }
        
        statisticsLabel.text = String(format: "最低: %.1fkg | 最高: %.1fkg | 平均: %.1fkg%@", minWeight, maxWeight, avgWeight, changeText)
    }
    
    @objc private func goToRecord() {
        let recordVC = WeightRecordViewController()
        navigationController?.pushViewController(recordVC, animated: true)
    }
}

class WeightChartView: UIView {
    
    var data: [WeightRecord] = [] {
        didSet {
            setNeedsDisplay()
        }
    }
    
    private let padding: CGFloat = 40
    private let yAxisSteps: Int = 5
    
    override func draw(_ rect: CGRect) {
        guard !data.isEmpty else {
            drawEmptyState()
            return
        }
        
        let chartRect = CGRect(
            x: padding,
            y: padding,
            width: bounds.width - padding * 2,
            height: bounds.height - padding * 2
        )
        
        let weights = data.map { $0.weight }
        let minWeight = weights.min() ?? 0
        let maxWeight = weights.max() ?? 0
        let weightRange = maxWeight - minWeight > 0 ? maxWeight - minWeight : 1
        
        drawGrid(in: chartRect, minWeight: minWeight - weightRange * 0.1, maxWeight: maxWeight + weightRange * 0.1)
        drawYAxis(in: chartRect, minWeight: minWeight - weightRange * 0.1, maxWeight: maxWeight + weightRange * 0.1)
        drawXAxis(in: chartRect)
        drawLineChart(in: chartRect, minWeight: minWeight - weightRange * 0.1, maxWeight: maxWeight + weightRange * 0.1)
        drawPoints(in: chartRect, minWeight: minWeight - weightRange * 0.1, maxWeight: maxWeight + weightRange * 0.1)
    }
    
    private func drawEmptyState() {
        let text = "暂无体重记录"
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16),
            .foregroundColor: UIColor.gray
        ]
        let textSize = text.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (bounds.width - textSize.width) / 2,
            y: (bounds.height - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        text.draw(in: textRect, withAttributes: attributes)
    }
    
    private func drawGrid(in rect: CGRect, minWeight: Double, maxWeight: Double) {
        let context = UIGraphicsGetCurrentContext()
        context?.setStrokeColor(UIColor.lightGray.cgColor)
        context?.setLineWidth(0.5)
        
        let weightStep = (maxWeight - minWeight) / Double(yAxisSteps)
        
        for i in 0...yAxisSteps {
            let y = rect.origin.y + rect.height * CGFloat(i) / CGFloat(yAxisSteps)
            context?.move(to: CGPoint(x: rect.origin.x, y: y))
            context?.addLine(to: CGPoint(x: rect.origin.x + rect.width, y: y))
        }
        
        let xStep = rect.width / CGFloat(max(data.count - 1, 1))
        for i in 0..<data.count {
            let x = rect.origin.x + xStep * CGFloat(i)
            context?.move(to: CGPoint(x: x, y: rect.origin.y))
            context?.addLine(to: CGPoint(x: x, y: rect.origin.y + rect.height))
        }
        
        context?.strokePath()
    }
    
    private func drawYAxis(in rect: CGRect, minWeight: Double, maxWeight: Double) {
        let context = UIGraphicsGetCurrentContext()
        context?.setStrokeColor(UIColor.black.cgColor)
        context?.setLineWidth(1)
        
        context?.move(to: CGPoint(x: rect.origin.x, y: rect.origin.y))
        context?.addLine(to: CGPoint(x: rect.origin.x, y: rect.origin.y + rect.height))
        context?.strokePath()
        
        let weightStep = (maxWeight - minWeight) / Double(yAxisSteps)
        
        for i in 0...yAxisSteps {
            let weight = maxWeight - weightStep * Double(i)
            let y = rect.origin.y + rect.height * CGFloat(i) / CGFloat(yAxisSteps)
            
            let text = String(format: "%.1f", weight)
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(
                x: padding - textSize.width - 5,
                y: y - textSize.height / 2,
                width: textSize.width,
                height: textSize.height
            )
            text.draw(in: textRect, withAttributes: attributes)
        }
    }
    
    private func drawXAxis(in rect: CGRect) {
        let context = UIGraphicsGetCurrentContext()
        context?.setStrokeColor(UIColor.black.cgColor)
        context?.setLineWidth(1)
        
        context?.move(to: CGPoint(x: rect.origin.x, y: rect.origin.y + rect.height))
        context?.addLine(to: CGPoint(x: rect.origin.x + rect.width, y: rect.origin.y + rect.height))
        context?.strokePath()
        
        let xStep = rect.width / CGFloat(max(data.count - 1, 1))
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        
        for (index, record) in data.enumerated() {
            let x = rect.origin.x + xStep * CGFloat(index)
            if let date = record.date {
                let text = formatter.string(from: date)
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.black
                ]
                let textSize = text.size(withAttributes: attributes)
                let textRect = CGRect(
                    x: x - textSize.width / 2,
                    y: rect.origin.y + rect.height + 5,
                    width: textSize.width,
                    height: textSize.height
                )
                text.draw(in: textRect, withAttributes: attributes)
            }
        }
    }
    
    private func drawLineChart(in rect: CGRect, minWeight: Double, maxWeight: Double) {
        guard data.count >= 2 else { return }
        
        let context = UIGraphicsGetCurrentContext()
        context?.setStrokeColor(UIColor.systemBlue.cgColor)
        context?.setLineWidth(2)
        context?.beginPath()
        
        let weightRange = maxWeight - minWeight
        guard weightRange > 0 else { return }
        
        let xStep = rect.width / CGFloat(data.count - 1)
        
        for (index, record) in data.enumerated() {
            let x = rect.origin.x + xStep * CGFloat(index)
            let normalizedWeight = (record.weight - minWeight) / weightRange
            let normalizedY = max(0, min(1, CGFloat(normalizedWeight)))
            let y = rect.origin.y + rect.height * (1 - normalizedY)
            
            if index == 0 {
                context?.move(to: CGPoint(x: x, y: y))
            } else {
                context?.addLine(to: CGPoint(x: x, y: y))
            }
        }
        
        context?.strokePath()
    }
    
    private func drawPoints(in rect: CGRect, minWeight: Double, maxWeight: Double) {
        let weightRange = maxWeight - minWeight
        guard weightRange > 0 else { return }
        
        let xStep = rect.width / CGFloat(max(data.count - 1, 1))
        
        for (index, record) in data.enumerated() {
            let x = rect.origin.x + xStep * CGFloat(index)
            let normalizedWeight = (record.weight - minWeight) / weightRange
            let normalizedY = max(0, min(1, CGFloat(normalizedWeight)))
            let y = rect.origin.y + rect.height * (1 - normalizedY)
            
            let pointPath = UIBezierPath(ovalIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8))
            UIColor.systemBlue.setFill()
            pointPath.fill()
            
            UIColor.white.setStroke()
            pointPath.lineWidth = 2
            pointPath.stroke()
        }
    }
}