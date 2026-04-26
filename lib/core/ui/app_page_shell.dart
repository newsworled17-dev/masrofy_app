import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class AppPageShell extends StatelessWidget {
  const AppPageShell({
    required this.child,
    this.bottomNavigation,
    this.floatingAction,
    super.key,
  });

  final Widget child;
  final Widget? bottomNavigation;
  final Widget? floatingAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surface, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.lg,
                    AppSpacing.page,
                    168,
                  ),
                  child: child,
                ),
              ),
              if (bottomNavigation != null)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 180,
                  child: IgnorePointer(child: _BottomNavigationFade()),
                ),
              if (bottomNavigation != null)
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.sm,
                  child: bottomNavigation!,
                ),
              if (floatingAction != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 88,
                  child: Center(child: floatingAction),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavigationFade extends StatelessWidget {
  const _BottomNavigationFade();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background.withValues(alpha: 0),
            AppColors.background.withValues(alpha: 0.92),
            AppColors.background,
          ],
          stops: const [0, 0.48, 1],
        ),
      ),
    );
  }
}
