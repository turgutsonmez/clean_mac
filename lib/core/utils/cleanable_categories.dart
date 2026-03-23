class CleanableCategory {
  final String name;
  final String description;
  final String icon;
  final List<String> paths;
  final bool isSafeToDelete;
  final String riskLevel; // 'safe', 'moderate', 'caution'

  const CleanableCategory({
    required this.name,
    required this.description,
    required this.icon,
    required this.paths,
    this.isSafeToDelete = true,
    this.riskLevel = 'safe',
  });
}

class CleanableCategories {
  static List<CleanableCategory> get all => [
    const CleanableCategory(
      name: 'Xcode DerivedData',
      description: 'Xcode derleme önbellekleri. Güvenle silinebilir, proje tekrar derlendiğinde oluşturulur.',
      icon: '🔨',
      paths: ['~/Library/Developer/Xcode/DerivedData'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Xcode Simulators',
      description: 'Kullanılmayan iOS simülatör verileri.',
      icon: '📱',
      paths: ['~/Library/Developer/CoreSimulator/Devices'],
      isSafeToDelete: true,
      riskLevel: 'moderate',
    ),
    const CleanableCategory(
      name: 'iOS DeviceSupport',
      description: 'Eski iOS cihaz destek dosyaları.',
      icon: '📲',
      paths: ['~/Library/Developer/Xcode/iOS DeviceSupport'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Sistem Önbellekleri',
      description: 'Uygulama ve sistem önbellekleri. Güvenle silinebilir.',
      icon: '🗂',
      paths: ['~/Library/Caches'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Uygulama Logları',
      description: 'Uygulama log dosyaları.',
      icon: '📝',
      paths: ['~/Library/Logs'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Node Modules',
      description: 'JavaScript/Node.js bağımlılık klasörleri. npm install ile geri yüklenir.',
      icon: '📦',
      paths: [], // Dynamically scanned
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'CocoaPods Cache',
      description: 'CocoaPods önbellek dosyaları.',
      icon: '🫘',
      paths: ['~/Library/Caches/CocoaPods'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Gradle Cache',
      description: 'Android/Gradle derleme önbellekleri.',
      icon: '🐘',
      paths: ['~/.gradle/caches'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Homebrew Cache',
      description: 'Homebrew indirme önbellekleri.',
      icon: '🍺',
      paths: ['~/Library/Caches/Homebrew'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Çöp Kutusu',
      description: 'Çöp kutusundaki dosyalar.',
      icon: '🗑',
      paths: ['~/.Trash'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'CapCut Cache',
      description: 'CapCut video düzenleme önbellekleri.',
      icon: '🎬',
      paths: ['~/Movies/CapCut/User Data/Cache'],
      isSafeToDelete: true,
      riskLevel: 'safe',
    ),
    const CleanableCategory(
      name: 'Docker',
      description: 'Docker image ve container verileri.',
      icon: '🐳',
      paths: ['~/Library/Containers/com.docker.docker/Data'],
      isSafeToDelete: false,
      riskLevel: 'caution',
    ),
  ];
}
