import UIKit

class PhotoCompareViewController: UIViewController {
    
    private let leftDateLabel = UILabel()
    private let rightDateLabel = UILabel()
    private let comparisonView = ComparisonView()
    
    private let photo1: PhotoRecord
    private let photo2: PhotoRecord
    
    init(photo1: PhotoRecord, photo2: PhotoRecord) {
        self.photo1 = photo1
        self.photo2 = photo2
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureDates()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        title = "照片对比"
        
        leftDateLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        leftDateLabel.textColor = .white
        leftDateLabel.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.8)
        leftDateLabel.textAlignment = .center
        leftDateLabel.layer.cornerRadius = 8
        leftDateLabel.clipsToBounds = true
        
        rightDateLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        rightDateLabel.textColor = .white
        rightDateLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.8)
        rightDateLabel.textAlignment = .center
        rightDateLabel.layer.cornerRadius = 8
        rightDateLabel.clipsToBounds = true
        
        comparisonView.configure(leftImage: photo1.photoImage, rightImage: photo2.photoImage)
        
        let dateStack = UIStackView(arrangedSubviews: [leftDateLabel, rightDateLabel])
        dateStack.axis = .horizontal
        dateStack.spacing = 16
        dateStack.distribution = .fillEqually
        
        let mainStack = UIStackView(arrangedSubviews: [dateStack, comparisonView])
        mainStack.axis = .vertical
        mainStack.spacing = 16
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            leftDateLabel.heightAnchor.constraint(equalToConstant: 40),
            rightDateLabel.heightAnchor.constraint(equalToConstant: 40),
            comparisonView.heightAnchor.constraint(equalTo: comparisonView.widthAnchor)
        ])
    }
    
    private func configureDates() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = photo1.date {
            leftDateLabel.text = "照片1\n\(formatter.string(from: date))"
        } else {
            leftDateLabel.text = "照片1\n未知日期"
        }
        
        if let date = photo2.date {
            rightDateLabel.text = "照片2\n\(formatter.string(from: date))"
        } else {
            rightDateLabel.text = "照片2\n未知日期"
        }
    }
}

class ComparisonView: UIView {
    
    private let leftImageView = UIImageView()
    private let rightImageView = UIImageView()
    private let overlayImageView = UIImageView()
    private let dividerLine = UIView()
    private let dividerHandle = UIView()
    private let panGesture = UIPanGestureRecognizer()
    
    private var overlayWidthConstraint: NSLayoutConstraint!
    private var dividerCenterXConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        panGesture.addTarget(self, action: #selector(handlePan))
        addGestureRecognizer(panGesture)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        leftImageView.contentMode = .scaleAspectFit
        rightImageView.contentMode = .scaleAspectFit
        overlayImageView.contentMode = .scaleAspectFit
        
        dividerLine.backgroundColor = .white
        dividerLine.layer.shadowColor = UIColor.black.cgColor
        dividerLine.layer.shadowOpacity = 0.5
        dividerLine.layer.shadowRadius = 2
        
        dividerHandle.backgroundColor = .white
        dividerHandle.layer.cornerRadius = 15
        dividerHandle.layer.shadowColor = UIColor.black.cgColor
        dividerHandle.layer.shadowOpacity = 0.5
        dividerHandle.layer.shadowRadius = 3
        
        let handleIcon = UIImageView(image: UIImage(systemName: "arrow.left.right"))
        handleIcon.tintColor = .black
        handleIcon.contentMode = .scaleAspectFit
        
        dividerHandle.addSubview(handleIcon)
        handleIcon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            handleIcon.centerXAnchor.constraint(equalTo: dividerHandle.centerXAnchor),
            handleIcon.centerYAnchor.constraint(equalTo: dividerHandle.centerYAnchor),
            handleIcon.widthAnchor.constraint(equalToConstant: 20),
            handleIcon.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        addSubview(rightImageView)
        addSubview(leftImageView)
        addSubview(overlayImageView)
        addSubview(dividerLine)
        addSubview(dividerHandle)
        
        leftImageView.translatesAutoresizingMaskIntoConstraints = false
        rightImageView.translatesAutoresizingMaskIntoConstraints = false
        overlayImageView.translatesAutoresizingMaskIntoConstraints = false
        dividerLine.translatesAutoresizingMaskIntoConstraints = false
        dividerHandle.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            leftImageView.topAnchor.constraint(equalTo: topAnchor),
            leftImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            leftImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            leftImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            rightImageView.topAnchor.constraint(equalTo: topAnchor),
            rightImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            rightImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            rightImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            overlayImageView.topAnchor.constraint(equalTo: topAnchor),
            overlayImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlayImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            dividerLine.topAnchor.constraint(equalTo: topAnchor),
            dividerLine.bottomAnchor.constraint(equalTo: bottomAnchor),
            dividerLine.widthAnchor.constraint(equalToConstant: 2),
            
            dividerHandle.centerYAnchor.constraint(equalTo: centerYAnchor),
            dividerHandle.widthAnchor.constraint(equalToConstant: 30),
            dividerHandle.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        overlayWidthConstraint = overlayImageView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.5)
        overlayWidthConstraint.isActive = true
        
        dividerCenterXConstraint = dividerLine.centerXAnchor.constraint(equalTo: centerXAnchor)
        dividerCenterXConstraint.isActive = true
        
        NSLayoutConstraint.activate([
            dividerHandle.centerXAnchor.constraint(equalTo: dividerLine.centerXAnchor)
        ])
    }
    
    func configure(leftImage: UIImage?, rightImage: UIImage?) {
        leftImageView.image = leftImage
        rightImageView.image = rightImage
        overlayImageView.image = leftImage
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let point = gesture.location(in: self)
        let progress = max(0, min(1, point.x / bounds.width))
        
        overlayWidthConstraint.constant = bounds.width * progress
        dividerCenterXConstraint.constant = bounds.width * (progress - 0.5)
        
        switch gesture.state {
        case .began, .changed:
            layoutIfNeeded()
        case .ended, .cancelled:
            if progress < 0.25 {
                animateToProgress(0)
            } else if progress > 0.75 {
                animateToProgress(1)
            }
        default:
            break
        }
    }
    
    private func animateToProgress(_ progress: CGFloat) {
        overlayWidthConstraint.constant = bounds.width * progress
        dividerCenterXConstraint.constant = bounds.width * (progress - 0.5)
        UIView.animate(withDuration: 0.3) {
            self.layoutIfNeeded()
        }
    }
}