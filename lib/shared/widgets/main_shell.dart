import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/providers/theme_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import 'ad_banner_widget.dart';

class MainShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduced = ref.watch(themeSettingsProvider).reducedEffects;

    final items = <_NavSpec>[
      _NavSpec(
        Icons.home_outlined,
        Icons.home_rounded,
        l10n?.navHome ?? 'Home',
      ),
      _NavSpec(
        Icons.auto_stories_outlined,
        Icons.auto_stories_rounded,
        l10n?.navLearn ?? 'Learn',
      ),
      _NavSpec(
        Icons.fitness_center_outlined,
        Icons.fitness_center_rounded,
        l10n?.navPractice ?? 'Practice',
      ),
      const _NavSpec(
        Icons.menu_book_outlined,
        Icons.menu_book_rounded,
        'Books',
      ),
      _NavSpec(
        Icons.insights_outlined,
        Icons.insights_rounded,
        l10n?.navProgress ?? 'Progress',
      ),
      _NavSpec(
        Icons.person_outline_rounded,
        Icons.person_rounded,
        l10n?.navProfile ?? 'Profile',
      ),
    ];

    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 640;

          if (isTablet) {
            return Scaffold(
              body: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.midnightNavy : Colors.white,
                      border: Border(
                        right: BorderSide(
                          color: AppColors.electricBlue.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    child: NavigationRail(
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.midnightNavy,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.electricBlue.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Image.asset(
                            'assets/brand/wordly-symbol.png',
                            width: 32,
                            height: 32,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      backgroundColor: Colors.transparent,
                      selectedIndex: navigationShell.currentIndex,
                      onDestinationSelected: _onDestinationSelected,
                      labelType: NavigationRailLabelType.all,
                      destinations: items
                          .map(
                            (it) => NavigationRailDestination(
                              icon: Icon(it.icon),
                              selectedIcon: Icon(
                                it.selectedIcon,
                                color: AppColors.electricBlue,
                              ),
                              label: Text(it.label),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: navigationShell),
                        const AdBannerWidget(),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          Widget floatingGlassNav = Container(
            margin: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        AppColors.midnightNavy.withValues(alpha: 0.90),
                        const Color(0xFF17274E).withValues(alpha: 0.86),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.92),
                        const Color(0xFFEEF4FF).withValues(alpha: 0.88),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isDark
                    ? AppColors.skyCyan.withValues(alpha: 0.32)
                    : AppColors.electricBlue.withValues(alpha: 0.24),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.midnightNavy.withValues(
                    alpha: isDark ? 0.45 : 0.10,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = navigationShell.currentIndex == index;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _onDestinationSelected(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [
                                  AppColors.electricBlue.withValues(
                                    alpha: isDark ? 0.35 : 0.16,
                                  ),
                                  AppColors.skyCyan.withValues(
                                    alpha: isDark ? 0.20 : 0.10,
                                  ),
                                ],
                              )
                            : null,
                        borderRadius: BorderRadius.circular(18),
                        border: isSelected
                            ? Border.all(
                                color: AppColors.electricBlue.withValues(
                                  alpha: 0.45,
                                ),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSelected ? item.selectedIcon : item.icon,
                            size: 22,
                            color: isSelected
                                ? (isDark
                                      ? AppColors.skyCyan
                                      : AppColors.electricBlue)
                                : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isSelected
                                  ? (isDark
                                        ? AppColors.skyCyan
                                        : AppColors.electricBlue)
                                  : (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          );

          if (!reduced) {
            floatingGlassNav = ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: floatingGlassNav,
              ),
            );
          }

          return Scaffold(
            body: Column(
              children: [
                Expanded(child: navigationShell),
                SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [floatingGlassNav, const AdBannerWidget()],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NavSpec {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _NavSpec(this.icon, this.selectedIcon, this.label);
}
