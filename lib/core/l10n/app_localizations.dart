enum AppLocale { tr, en }

class AppLocalizations {
  static AppLocale _current = AppLocale.tr;

  static AppLocale get current => _current;
  static void setLocale(AppLocale locale) => _current = locale;

  static String get(String key) {
    final map = _current == AppLocale.tr ? _tr : _en;
    return map[key] ?? key;
  }

  static const Map<String, String> _tr = {
    // App
    'app_title': 'CleanMac',

    // Sidebar
    'nav_overview': 'Genel Bakış',
    'nav_smart_clean': 'Akıllı Temizlik',
    'nav_scanner': 'Disk Tarayıcı',
    'nav_large_files': 'Büyük Dosyalar',

    // Dashboard
    'overview': 'Genel Bakış',
    'disk_usage': 'Disk Kullanımı',
    'in_use': 'Kullanımda',
    'total': 'Toplam',
    'used': 'Kullanılan',
    'free_space': 'Boş Alan',
    'category_distribution': 'Kategori Dağılımı',
    'total_colon': 'Toplam:',
    'cleanable': 'Temizlenebilir',
    'scanning_disk': 'Disk bilgileri taranıyor...',
    'refresh': 'Yenile',
    'retry': 'Tekrar Dene',

    // Categories
    'cat_applications': 'Uygulamalar',
    'cat_desktop': 'Masaüstü',
    'cat_documents': 'Belgeler',
    'cat_downloads': 'İndirilenler',
    'cat_movies': 'Filmler',
    'cat_music': 'Müzik',
    'cat_photos': 'Fotoğraflar',
    'cat_caches': 'Önbellekler',
    'cat_developer': 'Geliştirici',
    'cat_app_support': 'Uygulama Desteği',

    // Smart Clean
    'smart_clean': 'Akıllı Temizlik',
    'total_cleanable': 'Toplam temizlenebilir:',
    'select_safe': 'Güvenli Olanları Seç',
    'deselect_all': 'Seçimi Kaldır',
    'selected_colon': 'Seçili:',
    'move_to_trash': 'Çöp Kutusuna Taşı',
    'delete_permanently': 'Kalıcı Sil',
    'scanning_cleanable': 'Temizlenebilir alanlar taranıyor...',
    'nothing_to_clean': 'Temizlenecek bir şey bulunamadı!',
    'rescan': 'Yeniden Tara',
    'deleting_items': 'öğe siliniyor...',
    'space_cleaned': 'alan temizlendi!',

    // Risk levels
    'risk_safe': 'Güvenli',
    'risk_moderate': 'Orta Risk',
    'risk_caution': 'Dikkatli Ol',

    // Cleanable categories
    'xcode_derived': 'Xcode DerivedData',
    'xcode_derived_desc': 'Xcode derleme önbellekleri. Güvenle silinebilir, proje tekrar derlendiğinde oluşturulur.',
    'xcode_simulators': 'Xcode Simulators',
    'xcode_simulators_desc': 'Kullanılmayan iOS simülatör verileri.',
    'ios_device_support': 'iOS DeviceSupport',
    'ios_device_support_desc': 'Eski iOS cihaz destek dosyaları.',
    'system_caches': 'Sistem Önbellekleri',
    'system_caches_desc': 'Uygulama ve sistem önbellekleri. Güvenle silinebilir.',
    'app_logs': 'Uygulama Logları',
    'app_logs_desc': 'Uygulama log dosyaları.',
    'node_modules': 'Node Modules',
    'node_modules_desc': 'JavaScript/Node.js bağımlılık klasörleri. npm install ile geri yüklenir.',
    'cocoapods_cache': 'CocoaPods Cache',
    'cocoapods_cache_desc': 'CocoaPods önbellek dosyaları.',
    'gradle_cache': 'Gradle Cache',
    'gradle_cache_desc': 'Android/Gradle derleme önbellekleri.',
    'homebrew_cache': 'Homebrew Cache',
    'homebrew_cache_desc': 'Homebrew indirme önbellekleri.',
    'trash': 'Çöp Kutusu',
    'trash_desc': 'Çöp kutusundaki dosyalar.',
    'capcut_cache': 'CapCut Cache',
    'capcut_cache_desc': 'CapCut video düzenleme önbellekleri.',
    'docker': 'Docker',
    'docker_desc': 'Docker image ve container verileri.',

    // Scanner
    'disk_scanner': 'Disk Tarayıcı',
    'scanning_folder': 'Klasör taranıyor...',
    'back': 'Geri',

    // Large Files
    'large_files': 'Büyük Dosyalar',
    'min_size': 'Minimum boyut:',
    'files_found': 'dosya bulundu',
    'selected': 'seçili',
    'searching_large': 'Büyük dosyalar aranıyor...',
    'deleting_files': 'Dosyalar siliniyor...',
    'no_files_found': 'Bu boyutta dosya bulunamadı.',
    'select_all': 'Tümünü Seç',
    'to_trash': 'Çöp Kutusuna',

    // Delete dialog
    'confirm_trash': 'Çöp Kutusuna Taşı',
    'confirm_delete': 'Kalıcı Olarak Sil',
    'items_will_trash': 'çöp kutusuna taşınacak',
    'items_will_delete': 'kalıcı olarak silinecek',
    'cannot_undo': 'Bu işlem geri alınamaz!',
    'cancel': 'İptal',

    // Language
    'language': 'Dil',
  };

  static const Map<String, String> _en = {
    // App
    'app_title': 'CleanMac',

    // Sidebar
    'nav_overview': 'Overview',
    'nav_smart_clean': 'Smart Clean',
    'nav_scanner': 'Disk Scanner',
    'nav_large_files': 'Large Files',

    // Dashboard
    'overview': 'Overview',
    'disk_usage': 'Disk Usage',
    'in_use': 'In Use',
    'total': 'Total',
    'used': 'Used',
    'free_space': 'Free Space',
    'category_distribution': 'Category Distribution',
    'total_colon': 'Total:',
    'cleanable': 'Cleanable',
    'scanning_disk': 'Scanning disk info...',
    'refresh': 'Refresh',
    'retry': 'Retry',

    // Categories
    'cat_applications': 'Applications',
    'cat_desktop': 'Desktop',
    'cat_documents': 'Documents',
    'cat_downloads': 'Downloads',
    'cat_movies': 'Movies',
    'cat_music': 'Music',
    'cat_photos': 'Photos',
    'cat_caches': 'Caches',
    'cat_developer': 'Developer',
    'cat_app_support': 'App Support',

    // Smart Clean
    'smart_clean': 'Smart Clean',
    'total_cleanable': 'Total cleanable:',
    'select_safe': 'Select All Safe',
    'deselect_all': 'Deselect All',
    'selected_colon': 'Selected:',
    'move_to_trash': 'Move to Trash',
    'delete_permanently': 'Delete Permanently',
    'scanning_cleanable': 'Scanning cleanable items...',
    'nothing_to_clean': 'Nothing to clean!',
    'rescan': 'Rescan',
    'deleting_items': 'items being deleted...',
    'space_cleaned': 'space cleaned!',

    // Risk levels
    'risk_safe': 'Safe',
    'risk_moderate': 'Moderate',
    'risk_caution': 'Caution',

    // Cleanable categories
    'xcode_derived': 'Xcode DerivedData',
    'xcode_derived_desc': 'Xcode build caches. Safe to delete, will be recreated on next build.',
    'xcode_simulators': 'Xcode Simulators',
    'xcode_simulators_desc': 'Unused iOS simulator data.',
    'ios_device_support': 'iOS DeviceSupport',
    'ios_device_support_desc': 'Old iOS device support files.',
    'system_caches': 'System Caches',
    'system_caches_desc': 'App and system caches. Safe to delete.',
    'app_logs': 'App Logs',
    'app_logs_desc': 'Application log files.',
    'node_modules': 'Node Modules',
    'node_modules_desc': 'JavaScript/Node.js dependencies. Restored with npm install.',
    'cocoapods_cache': 'CocoaPods Cache',
    'cocoapods_cache_desc': 'CocoaPods cache files.',
    'gradle_cache': 'Gradle Cache',
    'gradle_cache_desc': 'Android/Gradle build caches.',
    'homebrew_cache': 'Homebrew Cache',
    'homebrew_cache_desc': 'Homebrew download caches.',
    'trash': 'Trash',
    'trash_desc': 'Files in the Trash.',
    'capcut_cache': 'CapCut Cache',
    'capcut_cache_desc': 'CapCut video editing caches.',
    'docker': 'Docker',
    'docker_desc': 'Docker image and container data.',

    // Scanner
    'disk_scanner': 'Disk Scanner',
    'scanning_folder': 'Scanning folder...',
    'back': 'Back',

    // Large Files
    'large_files': 'Large Files',
    'min_size': 'Minimum size:',
    'files_found': 'files found',
    'selected': 'selected',
    'searching_large': 'Searching for large files...',
    'deleting_files': 'Deleting files...',
    'no_files_found': 'No files found at this size.',
    'select_all': 'Select All',
    'to_trash': 'To Trash',

    // Delete dialog
    'confirm_trash': 'Move to Trash',
    'confirm_delete': 'Delete Permanently',
    'items_will_trash': 'will be moved to trash',
    'items_will_delete': 'will be permanently deleted',
    'cannot_undo': 'This action cannot be undone!',
    'cancel': 'Cancel',

    // Language
    'language': 'Language',
  };
}

// Shorthand
String tr(String key) => AppLocalizations.get(key);
