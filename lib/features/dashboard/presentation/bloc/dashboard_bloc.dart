import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_mac/core/usecase/usecase.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_disk_info.dart';
import 'package:clean_mac/features/dashboard/domain/usecases/get_category_sizes.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDiskInfo getDiskInfo;
  final GetCategorySizes getCategorySizes;

  DashboardBloc({
    required this.getDiskInfo,
    required this.getCategorySizes,
  }) : super(DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<RefreshDashboard>(_onRefreshDashboard);
  }

  Future<void> _onLoadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    await _loadData(emit);
  }

  Future<void> _onRefreshDashboard(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    await _loadData(emit);
  }

  Future<void> _loadData(Emitter<DashboardState> emit) async {
    final diskInfoResult = await getDiskInfo(NoParams());

    if (diskInfoResult.isLeft()) {
      diskInfoResult.fold(
        (failure) => emit(DashboardError(failure.message)),
        (_) {},
      );
      return;
    }

    final diskInfo = diskInfoResult.getOrElse(() => throw StateError('unreachable'));
    final categoriesResult = await getCategorySizes(NoParams());
    categoriesResult.fold(
      (failure) => emit(DashboardError(failure.message)),
      (categories) => emit(DashboardLoaded(
        diskInfo: diskInfo,
        categorySizes: categories,
      )),
    );
  }
}
