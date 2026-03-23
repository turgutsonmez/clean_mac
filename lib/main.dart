import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:clean_mac/core/l10n/app_localizations.dart';
import 'package:clean_mac/core/l10n/locale_cubit.dart';
import 'package:clean_mac/di/injection_container.dart';
import 'package:clean_mac/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:clean_mac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:clean_mac/features/scanner/presentation/bloc/scanner_bloc.dart';
import 'package:clean_mac/features/scanner/presentation/pages/scanner_page.dart';
import 'package:clean_mac/features/smart_clean/presentation/bloc/smart_clean_bloc.dart';
import 'package:clean_mac/features/smart_clean/presentation/pages/smart_clean_page.dart';
import 'package:clean_mac/features/large_files/presentation/bloc/large_files_bloc.dart';
import 'package:clean_mac/features/large_files/presentation/pages/large_files_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initDependencies();
  runApp(const CleanMacApp());
}

class CleanMacApp extends StatelessWidget {
  const CleanMacApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocaleCubit(),
      child: BlocBuilder<LocaleCubit, AppLocale>(
        builder: (context, locale) {
          return MacosApp(
            title: 'CleanMac',
            theme: MacosThemeData.light(),
            darkTheme: MacosThemeData.dark(),
            themeMode: ThemeMode.system,
            home: const MainWindow(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class MainWindow extends StatefulWidget {
  const MainWindow({super.key});

  @override
  State<MainWindow> createState() => _MainWindowState();
}

class _MainWindowState extends State<MainWindow> {
  int _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final brightness = MacosTheme.brightnessOf(context);
    final isDark = brightness == Brightness.dark;

    final sidebarBg = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7);
    final contentBg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F7);

    return Material(
      type: MaterialType.transparency,
      child: Row(
        children: [
          // Custom Sidebar
          Container(
            width: 220,
            color: sidebarBg,
            child: Column(
              children: [
                // Logo header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF0A84FF), Color(0xFF5E5CE6)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.cleaning_services_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'CleanMac',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: isDark ? Colors.white : const Color(0xFF1D1D1F),
                        ),
                      ),
                    ],
                  ),
                ),
                // Nav items
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        _SidebarItem(
                          icon: Icons.speed_rounded,
                          label: tr('nav_overview'),
                          color: const Color(0xFF0A84FF),
                          isSelected: _pageIndex == 0,
                          isDark: isDark,
                          onTap: () => setState(() => _pageIndex = 0),
                        ),
                        _SidebarItem(
                          icon: Icons.auto_fix_high_rounded,
                          label: tr('nav_smart_clean'),
                          color: const Color(0xFF30D158),
                          isSelected: _pageIndex == 1,
                          isDark: isDark,
                          onTap: () => setState(() => _pageIndex = 1),
                        ),
                        _SidebarItem(
                          icon: Icons.folder_open_rounded,
                          label: tr('nav_scanner'),
                          color: const Color(0xFFFF9F0A),
                          isSelected: _pageIndex == 2,
                          isDark: isDark,
                          onTap: () => setState(() => _pageIndex = 2),
                        ),
                        _SidebarItem(
                          icon: Icons.inventory_2_rounded,
                          label: tr('nav_large_files'),
                          color: const Color(0xFFBF5AF2),
                          isSelected: _pageIndex == 3,
                          isDark: isDark,
                          onTap: () => setState(() => _pageIndex = 3),
                        ),
                      ],
                    ),
                  ),
                ),
                // Language switcher
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 2, bottom: 8),
                        child: Text(
                          tr('language'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.5)
                                : const Color(0xFF86868B),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      BlocBuilder<LocaleCubit, AppLocale>(
                        builder: (context, locale) {
                          return GestureDetector(
                            onTap: () =>
                                context.read<LocaleCubit>().toggleLocale(),
                            child: Container(
                              height: 34,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _LanguageOption(
                                      label: 'TR',
                                      isActive: locale == AppLocale.tr,
                                      isDark: isDark,
                                    ),
                                  ),
                                  Expanded(
                                    child: _LanguageOption(
                                      label: 'EN',
                                      isActive: locale == AppLocale.en,
                                      isDark: isDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Content area
          Expanded(
            child: Container(
              color: contentBg,
              child: IndexedStack(
                index: _pageIndex,
                children: [
                  BlocProvider(
                    create: (_) => getIt<DashboardBloc>(),
                    child: const DashboardPage(),
                  ),
                  BlocProvider(
                    create: (_) => getIt<SmartCleanBloc>(),
                    child: const SmartCleanPage(),
                  ),
                  BlocProvider(
                    create: (_) => getIt<ScannerBloc>(),
                    child: const ScannerPage(),
                  ),
                  BlocProvider(
                    create: (_) => getIt<LargeFilesBloc>(),
                    child: const LargeFilesPage(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final selectedBg = const Color(0xFF0A84FF);
    final hoverBg = widget.isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);
    final textColor = widget.isSelected
        ? Colors.white
        : (widget.isDark ? Colors.white : const Color(0xFF1D1D1F));
    final iconColor = widget.isSelected ? Colors.white : widget.color;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? selectedBg
                : (_hovering ? hoverBg : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 20, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: textColor,
                    letterSpacing: -0.1,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isDark;

  const _LanguageOption({
    required this.label,
    required this.isActive,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isActive
            ? (isDark ? const Color(0xFF0A84FF) : Colors.white)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive
                ? (isDark ? Colors.white : const Color(0xFF1D1D1F))
                : (isDark
                    ? Colors.white.withValues(alpha: 0.45)
                    : const Color(0xFF86868B)),
          ),
        ),
      ),
    );
  }
}
