import UIKit

class PhotoListViewController: UIViewController {
    
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    private let compareButton = UIButton(type: .system)
    
    private var photoRecords: [PhotoRecord] = []
    private var selectedRecords: [PhotoRecord] = []
    private var currentUser: User?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        currentUser = UserManager.shared.getCurrentUser()
        loadPhotoRecords()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadPhotoRecords()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "照片记录"
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PhotoCell.self, forCellWithReuseIdentifier: PhotoCell.reuseIdentifier)
        collectionView.allowsMultipleSelection = true
        
        compareButton.setTitle("🔄 对比选中照片", for: .normal)
        compareButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        compareButton.backgroundColor = .systemPurple
        compareButton.tintColor = .white
        compareButton.layer.cornerRadius = 8
        compareButton.isEnabled = false
        compareButton.addTarget(self, action: #selector(comparePhotos), for: .touchUpInside)
        
        let mainStack = UIStackView(arrangedSubviews: [collectionView, compareButton])
        mainStack.axis = .vertical
        mainStack.spacing = 16
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            compareButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func loadPhotoRecords() {
        guard let user = currentUser else { return }
        photoRecords = PhotoManager.shared.getPhotoRecords(for: user)
        collectionView.reloadData()
    }
    
    @objc private func comparePhotos() {
        guard selectedRecords.count == 2 else { return }
        
        let compareVC = PhotoCompareViewController(photo1: selectedRecords[0], photo2: selectedRecords[1])
        navigationController?.pushViewController(compareVC, animated: true)
    }
    
    private func updateCompareButtonState() {
        compareButton.isEnabled = selectedRecords.count == 2
    }
}

extension PhotoListViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return photoRecords.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoCell.reuseIdentifier, for: indexPath) as! PhotoCell
        let record = photoRecords[indexPath.item]
        cell.configure(with: record)
        cell.isSelected = selectedRecords.contains(record)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (view.bounds.width - 48) / 3
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let record = photoRecords[indexPath.item]
        
        if !selectedRecords.contains(record) {
            if selectedRecords.count >= 2 {
                selectedRecords.removeFirst()
            }
            selectedRecords.append(record)
        }
        
        updateCompareButtonState()
    }
    
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        let record = photoRecords[indexPath.item]
        selectedRecords.removeAll { $0 === record }
        updateCompareButtonState()
    }
    
    func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            UIView.animate(withDuration: 0.1) {
                cell.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
        if let cell = collectionView.cellForItem(at: indexPath) {
            UIView.animate(withDuration: 0.1) {
                cell.transform = .identity
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let record = photoRecords[indexPath.item]
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let deleteAction = UIAction(title: "删除", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in
                self?.deletePhoto(record)
            }
            
            let previewAction = UIAction(title: "查看大图") { _ in
                self?.previewPhoto(record)
            }
            
            return UIMenu(title: "", children: [previewAction, deleteAction])
        }
    }
    
    private func previewPhoto(_ record: PhotoRecord) {
        let previewVC = PhotoPreviewViewController(photoRecord: record)
        present(previewVC, animated: true)
    }
    
    private func deletePhoto(_ record: PhotoRecord) {
        let alert = UIAlertController(title: "确认删除", message: "确定要删除这张照片吗？", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            PhotoManager.shared.deletePhotoRecord(record)
            self?.loadPhotoRecords()
        })
        present(alert, animated: true)
    }
}

class PhotoCell: UICollectionViewCell {
    static let reuseIdentifier = "PhotoCell"
    
    private let imageView = UIImageView()
    private let dateLabel = UILabel()
    private let selectionOverlay = UIView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        
        dateLabel.font = UIFont.systemFont(ofSize: 10)
        dateLabel.textColor = .white
        dateLabel.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        dateLabel.textAlignment = .center
        
        selectionOverlay.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.5)
        selectionOverlay.layer.cornerRadius = 8
        selectionOverlay.isHidden = true
        
        contentView.addSubview(imageView)
        contentView.addSubview(dateLabel)
        contentView.addSubview(selectionOverlay)
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        selectionOverlay.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            dateLabel.heightAnchor.constraint(equalToConstant: 20),
            
            selectionOverlay.topAnchor.constraint(equalTo: contentView.topAnchor),
            selectionOverlay.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            selectionOverlay.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            selectionOverlay.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
    
    func configure(with record: PhotoRecord) {
        imageView.image = record.photoImage ?? UIImage(systemName: "photo")
        
        if let date = record.date {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM-dd"
            dateLabel.text = formatter.string(from: date)
        } else {
            dateLabel.text = ""
        }
    }
    
    override var isSelected: Bool {
        didSet {
            selectionOverlay.isHidden = !isSelected
        }
    }
}

class PhotoPreviewViewController: UIViewController {
    private let imageView = UIImageView()
    private let dateLabel = UILabel()
    
    init(photoRecord: PhotoRecord) {
        super.init(nibName: nil, bundle: nil)
        imageView.image = photoRecord.photoImage
        if let date = photoRecord.date {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy年MM月dd日 HH:mm"
            dateLabel.text = formatter.string(from: date)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        imageView.contentMode = .scaleAspectFit
        dateLabel.font = UIFont.systemFont(ofSize: 16)
        dateLabel.textColor = .white
        dateLabel.textAlignment = .center
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissPreview))
        view.addGestureRecognizer(tapGesture)
        
        let mainStack = UIStackView(arrangedSubviews: [dateLabel, imageView])
        mainStack.axis = .vertical
        mainStack.spacing = 16
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    @objc private func dismissPreview() {
        dismiss(animated: true)
    }
}