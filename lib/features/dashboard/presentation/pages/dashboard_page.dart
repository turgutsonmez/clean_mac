import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:clean_mac/features/dashboard/presentation/widgets/disk_usage_chart.dart';
import 'package:clean_mac/features/dashboard/presentation/widgets/category_list.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark =
        MacosTheme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? const Color(0xFF1E1E1E)
        : const Color(0xFFF5F5F7);

    return Container(
      color: bgColor,
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardInitial) {
            context.read<DashboardBloc>().add(LoadDashboard());
            return _buildLoading(isDark);
          }

          if (state is DashboardLoading) {
            return _buildLoading(isDark);
          }

          if (state is DashboardError) {
            return _buildError(context, state, isDark);
          }

          if (state is DashboardLoaded) {
            return _buildContent(context, state, isDark);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoading(bool isDark) {
    final secondaryLabel =
        isDark ? const Color(0xFF98989D) : const Color(0xFF86868B);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CupertinoActivityIndicator(radius: 14),
          const SizedBox(height: 20),
          Text(
            tr('scanning_disk'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: secondaryLabel,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(
      BuildContext context, DashboardError state, bool isDark) {
    final labelColor = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final secondaryLabel =
        isDark ? const Color(0xFF98989D) : const Color(0xFF86868B);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFF453A).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              CupertinoIcons.exclamationmark_triangle_fill,
              size: 28,
              color: Color(0xFFFF453A),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            state.message,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () =>
                  context.read<DashboardBloc>().add(RefreshDashboard()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A84FF),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0A84FF).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  tr('retry'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, DashboardLoaded state, bool isDark) {
    final labelColor = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final secondaryLabel =
        isDark ? const Color(0xFF98989D) : const Color(0xFF86868B);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                tr('overview'),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () =>
                      context.read<DashboardBloc>().add(RefreshDashboard()),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2C2C2E)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Tooltip(
                      message: tr('refresh'),
                      child: Icon(
                        CupertinoIcons.arrow_clockwise,
                        size: 16,
                        color: secondaryLabel,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Disk usage card
          DiskUsageChart(diskInfo: state.diskInfo),
          const SizedBox(height: 24),

          // Category breakdown card
          CategoryList(categories: state.categorySizes),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
