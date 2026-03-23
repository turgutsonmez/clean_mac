import 'package:get_it/get_it.dart';
import 'package:clean_mac/core/services/disk_info_service.dart';

// Dashboard
import 'package:clean_mac/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:clean_mac/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:clean_mac/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_category_sizes.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_bloc.dart';

// Scanner
import 'package:clean_mac/features/scanner/data/datasources/scanner_local_datasource.dart';
import 'package:clean_mac/features/scanner/data/repositories/scanner_repository_impl.dart';
import 'package:clean_mac/features/scanner/domain/repositories/scanner_repository.dart';
import 'package:clean_mac/features/scanner/domain/usecases/scan_directory.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_bloc.dart';

// Smart Clean
import 'package:clean_mac/features/smart_clean/data/datasources/smart_clean_local_datasource.dart';
import 'package:clean_mac/features/smart_clean/data/repositories/smart_clean_repository_impl.dart';
import 'package:clean_mac/features/smart_clean/domain/repositories/smart_clean_repository.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/scan_cleanable_items.dart';
import 'package:clean_mac/features/smart_clean/domain/usecases/delete_selected_items.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_bloc.dart';

// Large Files
import 'package:clean_mac/features/large_files/data/datasources/large_files_local_datasource.dart';
import 'package:clean_mac/features/large_files/data/repositories/large_files_repository_impl.dart';
import 'package:clean_mac/features/large_files/domain/repositories/large_files_repository.dart';
import 'package:clean_mac/features/large_files/domain/usecases/find_large_files.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_bloc.dart';

final getIt = GetIt.instance;

void initDependencies() {
  // Core Services
  getIt.registerLazySingleton(() => DiskInfoService());

  // === Dashboard ===
  getIt.registerLazySingleton<DashboardLocalDataSource>(
    () => DashboardLocalDataSourceImpl(diskInfoService: getIt()),
  );
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(localDataSource: getIt()),
  );
  getIt.registerLazySingleton(() => GetDiskInfo(getIt()));
  getIt.registerLazySingleton(() => GetCategorySizes(getIt()));
  getIt.registerFactory(() => DashboardBloc(
    getDiskInfo: getIt(),
    getCategorySizes: getIt(),
  ));

  // === Scanner ===
  getIt.registerLazySingleton<ScannerLocalDataSource>(
    () => ScannerLocalDataSourceImpl(diskInfoService: getIt()),
  );
  getIt.registerLazySingleton<ScannerRepository>(
    () => ScannerRepositoryImpl(localDataSource: getIt()),
  );
  getIt.registerLazySingleton(() => ScanDirectory(getIt()));
  getIt.registerFactory(() => ScannerBloc(scanDirectory: getIt()));

  // === Smart Clean ===
  getIt.registerLazySingleton<SmartCleanLocalDataSource>(
    () => SmartCleanLocalDataSourceImpl(diskInfoService: getIt()),
  );
  getIt.registerLazySingleton<SmartCleanRepository>(
    () => SmartCleanRepositoryImpl(localDataSource: getIt()),
  );
  getIt.registerLazySingleton(() => ScanCleanableItems(getIt()));
  getIt.registerLazySingleton(() => DeleteSelectedItems(getIt()));
  getIt.registerFactory(() => SmartCleanBloc(
    scanCleanableItems: getIt(),
    deleteSelectedItems: getIt(),
  ));

  // === Large Files ===
  getIt.registerLazySingleton<LargeFilesLocalDataSource>(
    () => LargeFilesLocalDataSourceImpl(diskInfoService: getIt()),
  );
  getIt.registerLazySingleton<LargeFilesRepository>(
    () => LargeFilesRepositoryImpl(localDataSource: getIt()),
  );
  getIt.registerLazySingleton(() => FindLargeFiles(getIt()));
  getIt.registerFactory(() => LargeFilesBloc(
    findLargeFiles: getIt(),
    repository: getIt(),
  ));
}
