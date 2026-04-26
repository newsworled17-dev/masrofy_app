import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/insights/presentation/pages/insights_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/onboarding/presentation/providers/setup_providers.dart';
import '../features/savings/presentation/pages/savings_page.dart';
import '../features/settings/presentation/pages/settings_categories_page.dart';
import '../features/settings/presentation/pages/settings_data_page.dart';
import '../features/settings/presentation/pages/settings_income_page.dart';
import '../features/settings/presentation/pages/settings_notifications_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final setupProfile = ValueNotifier(ref.read(setupProfileProvider));
  ref
    ..onDispose(setupProfile.dispose)
    ..listen(setupProfileProvider, (_, next) {
      setupProfile.value = next;
    });

  return GoRouter(
    initialLocation: '/',
    refreshListenable: setupProfile,
    redirect: (context, state) {
      final isOnboarding = state.uri.path == '/onboarding';

      return setupProfile.value.when(
        data: (profile) {
          if (profile == null) {
            return isOnboarding ? null : '/onboarding';
          }

          return isOnboarding ? '/' : null;
        },
        loading: () => null,
        error: (_, _) => isOnboarding ? null : '/onboarding',
      );
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'dashboard',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: DashboardPage()),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/savings',
        name: 'savings',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SavingsPage()),
      ),
      GoRoute(
        path: '/plan',
        name: 'plan',
        redirect: (context, state) => '/savings',
      ),
      GoRoute(
        path: '/insights',
        name: 'insights',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: InsightsPage()),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsPage()),
      ),
      GoRoute(
        path: '/settings/income',
        name: 'settings-income',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsIncomePage()),
      ),
      GoRoute(
        path: '/settings/categories',
        name: 'settings-categories',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsCategoriesPage()),
      ),
      GoRoute(
        path: '/settings/notifications',
        name: 'settings-notifications',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsNotificationsPage()),
      ),
      GoRoute(
        path: '/settings/data',
        name: 'settings-data',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SettingsDataPage()),
      ),
    ],
  );
});
