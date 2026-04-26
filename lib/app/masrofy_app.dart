import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/design_system.dart';
import '../features/insights/presentation/providers/insights_providers.dart';
import '../features/notifications/presentation/providers/notification_providers.dart';
import 'app_router.dart';

class MasrofyApp extends ConsumerWidget {
  const MasrofyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    ref.listen(notificationPreferencesProvider, (previous, next) {
      next.whenData((preferences) {
        unawaited(
          ref
              .read(notificationControllerProvider)
              .syncDailyReminder(preferences),
        );
      });
    });
    ref.listen(insightsSnapshotProvider, (previous, next) {
      unawaited(
        ref.read(notificationControllerProvider).maybeShowBudgetWarning(next),
      );
    });
    ref.listen(notificationOpenedPayloadProvider, (previous, next) {
      next.whenData((payload) {
        unawaited(
          ref
              .read(notificationControllerProvider)
              .markNotificationOpened(payload),
        );
      });
    });
    unawaited(
      ref.read(notificationControllerProvider).reconcileNotificationRecords(),
    );

    return MaterialApp.router(
      title: 'مصروفي',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
