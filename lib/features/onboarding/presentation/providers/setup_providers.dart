import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/data/local/local_database_providers.dart';
import '../../data/drift_setup_repository.dart';
import '../../data/shared_preferences_setup_repository.dart';
import '../../domain/salary_cycle.dart';
import '../../domain/setup_profile.dart';
import '../../domain/setup_repository.dart';
import '../../domain/setup_validator.dart';

final setupRepositoryProvider = Provider<SetupRepository>((ref) {
  if (kIsWeb) {
    return SharedPreferencesSetupRepository();
  }

  return DriftSetupRepository(ref.watch(appDatabaseProvider));
});

final setupProfileProvider = StreamProvider<SetupProfile?>((ref) {
  return ref.watch(setupRepositoryProvider).watchProfile();
});

final setupValidatorProvider = Provider<SetupValidator>((ref) {
  return const SetupValidator();
});

final salaryCycleEngineProvider = Provider<SalaryCycleEngine>((ref) {
  return const SalaryCycleEngine();
});
