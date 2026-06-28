# WeightLossTracker

一款帮助您追踪减重进度的iOS应用，支持记录体重、每日打卡、拍照对比、数据统计等功能。

## 功能特点

### 📊 体重记录
- 支持公斤/斤单位切换
- 记录体重变化趋势
- 查看最近体重记录

### ✅ 每日打卡
- 多种打卡类型（运动、饮食控制、喝水、其他）
- 连续打卡天数统计
- 打卡状态展示

### 📸 照片记录
- 拍照记录身体变化
- 支持从相册选择照片
- 照片对比功能（滑动对比）

### 📈 数据统计
- 减肥进度展示
- 累计减重统计
- 周/月打卡统计
- 历史打卡记录

### ⏰ 提醒设置
- 每日打卡提醒
- 自定义提醒时间

## 项目结构

```
WeightLossTracker/
├── WeightLossTracker/
│   ├── Models/              # 数据模型
│   │   ├── User.swift
│   │   ├── WeightRecord.swift
│   │   ├── CheckIn.swift
│   │   ├── PhotoRecord.swift
│   │   └── ReminderSetting.swift
│   ├── Utils/               # 工具类
│   │   ├── CoreDataManager.swift
│   │   ├── UserManager.swift
│   │   ├── WeightManager.swift
│   │   ├── CheckInManager.swift
│   │   ├── PhotoManager.swift
│   │   ├── ReminderManager.swift
│   │   ├── StatisticsManager.swift
│   │   ├── DateFormatterManager.swift
│   │   └── AppConstants.swift
│   ├── ViewControllers/     # 视图控制器
│   │   ├── TabBarController.swift
│   │   ├── ViewController.swift (首页)
│   │   ├── WeightTabViewController.swift
│   │   ├── WeightRecordViewController.swift
│   │   ├── WeightChartViewController.swift
│   │   ├── CheckInViewController.swift
│   │   ├── PhotoListViewController.swift
│   │   ├── PhotoRecordViewController.swift
│   │   ├── PhotoCompareViewController.swift
│   │   ├── StatisticsViewController.swift
│   │   ├── SettingsViewController.swift
│   │   ├── UserCreationViewController.swift
│   │   ├── UserListViewController.swift
│   │   └── ReminderSettingViewController.swift
│   ├── WeightLossTracker.xcdatamodeld/  # Core Data模型
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   └── Info.plist
└── WeightLossTracker.xcodeproj/
```

## 技术栈

- **语言**: Swift 5
- **框架**: UIKit
- **数据库**: Core Data
- **通知**: User Notifications
- **图片**: Photos Framework

## 使用方法

### 方法一：使用Codemagic在线构建（推荐，无需安装Xcode）

#### 前置准备
1. **注册GitHub账号**并创建仓库
2. **注册Apple开发者账号**（免费账号即可用于开发测试）
3. **注册Codemagic账号**: [https://codemagic.io/](https://codemagic.io/)

#### 步骤

**1. 上传项目到GitHub**
```bash
# 在项目目录下执行
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/your-username/WeightLossTracker.git
git push -u origin main
```

**2. 配置Apple开发者证书**
- 登录 [Apple Developer Portal](https://developer.apple.com/)
- 创建App ID（Bundle ID: `com.yourcompany.WeightLossTracker`）
- 创建开发证书（Development Certificate）
- 创建描述文件（Provisioning Profile）

**3. 在Codemagic中配置环境变量**
| 变量名 | 值 |
|--------|-----|
| `APP_STORE_CONNECT_ISSUER_ID` | 从Apple Developer Portal获取 |
| `APP_STORE_CONNECT_KEY_IDENTIFIER` | 从Apple Developer Portal获取 |
| `APP_STORE_CONNECT_PRIVATE_KEY` | 私钥内容（base64编码） |
| `CERTIFICATE_PRIVATE_KEY` | 证书私钥 |
| `PROVISIONING_PROFILE` | 描述文件内容（base64编码） |
| `TEAM_ID` | 您的Apple团队ID |

**4. 修改配置文件**
- 更新 `codemagic.yaml` 中的环境变量
- 更新 `exportOptions.plist` 中的 `teamID` 和描述文件名

**5. 启动构建**
- 在Codemagic中连接您的GitHub仓库
- 选择 `ios-build` 工作流
- 点击 **Start New Build**

**6. 获取IPA文件**
- 构建成功后，在构建日志中下载 `.ipa` 文件
- 通过TestFlight或其他方式安装到设备

### 方法二：使用Xcode本地构建

1. 克隆项目到本地
2. 使用Xcode打开 `WeightLossTracker.xcodeproj`
3. 配置开发者账号签名
4. 选择目标设备或模拟器
5. 运行项目

## 首次使用

1. 打开应用后，系统会提示创建用户
2. 输入昵称、初始体重、目标体重
3. 开始记录体重和打卡

## 权限说明

- **相机**: 用于拍照记录
- **相册**: 用于选择和保存照片
- **通知**: 用于每日打卡提醒

## License

MIT License