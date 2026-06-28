import UIKit
import AVFoundation
import Photos

class PhotoRecordViewController: UIViewController {
    
    private let photoPreviewImageView = UIImageView()
    private let takePhotoButton = UIButton(type: .system)
    private let chooseFromAlbumButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)
    
    private var selectedImage: UIImage?
    private var currentUser: User?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        currentUser = UserManager.shared.getCurrentUser()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        title = "拍照记录"
        
        photoPreviewImageView.contentMode = .scaleAspectFit
        photoPreviewImageView.backgroundColor = .lightGray
        photoPreviewImageView.layer.borderWidth = 2
        photoPreviewImageView.layer.borderColor = AppColors.primary.cgColor
        photoPreviewImageView.layer.cornerRadius = AppSizes.cornerRadius
        
        takePhotoButton.setTitle("📷 拍照", for: .normal)
        takePhotoButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        takePhotoButton.backgroundColor = AppColors.primary
        takePhotoButton.tintColor = .white
        takePhotoButton.layer.cornerRadius = AppSizes.cornerRadius
        takePhotoButton.addTarget(self, action: #selector(takePhoto), for: .touchUpInside)
        
        chooseFromAlbumButton.setTitle("📱 从相册选择", for: .normal)
        chooseFromAlbumButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        chooseFromAlbumButton.backgroundColor = AppColors.success
        chooseFromAlbumButton.tintColor = .white
        chooseFromAlbumButton.layer.cornerRadius = AppSizes.cornerRadius
        chooseFromAlbumButton.addTarget(self, action: #selector(chooseFromAlbum), for: .touchUpInside)
        
        saveButton.setTitle("💾 保存照片", for: .normal)
        saveButton.titleLabel?.font = AppFonts.subtitle(size: 18)
        saveButton.backgroundColor = AppColors.accent
        saveButton.tintColor = .white
        saveButton.layer.cornerRadius = AppSizes.cornerRadius
        saveButton.isEnabled = false
        saveButton.addTarget(self, action: #selector(savePhoto), for: .touchUpInside)
        
        let buttonStack = UIStackView(arrangedSubviews: [takePhotoButton, chooseFromAlbumButton])
        buttonStack.axis = .horizontal
        buttonStack.spacing = AppSizes.spacing
        buttonStack.distribution = .fillEqually
        
        let mainStack = UIStackView(arrangedSubviews: [photoPreviewImageView, buttonStack, saveButton])
        mainStack.axis = .vertical
        mainStack.spacing = AppSizes.spacing
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: AppSizes.padding),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -AppSizes.padding),
            photoPreviewImageView.heightAnchor.constraint(equalToConstant: 300),
            takePhotoButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight),
            chooseFromAlbumButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight),
            saveButton.heightAnchor.constraint(equalToConstant: AppSizes.buttonHeight)
        ])
    }
    
    @objc private func takePhoto() {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            DispatchQueue.main.async {
                if granted {
                    self?.presentCamera()
                } else {
                    self?.showPermissionAlert(message: "请在设置中允许访问相机")
                }
            }
        }
    }
    
    @objc private func chooseFromAlbum() {
        PHPhotoLibrary.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                if status == .authorized {
                    self?.presentPhotoPicker()
                } else {
                    self?.showPermissionAlert(message: "请在设置中允许访问相册")
                }
            }
        }
    }
    
    @objc private func savePhoto() {
        guard let image = selectedImage, let user = currentUser else { return }
        
        let compressedData = PhotoManager.shared.compressImage(image, maxSize: CGSize(width: 500, height: 500))
        _ = PhotoManager.shared.createPhotoRecord(date: Date(), photoData: compressedData, user: user)
        
        let alert = UIAlertController(title: "保存成功", message: "照片已保存到记录中", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
    
    private func presentCamera() {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = self
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    private func presentPhotoPicker() {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    private func showPermissionAlert(message: String) {
        let alert = UIAlertController(title: "权限不足", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "去设置", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        present(alert, animated: true)
    }
}

extension PhotoRecordViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            selectedImage = editedImage
            photoPreviewImageView.image = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            selectedImage = originalImage
            photoPreviewImageView.image = originalImage
        }
        
        saveButton.isEnabled = selectedImage != nil
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}