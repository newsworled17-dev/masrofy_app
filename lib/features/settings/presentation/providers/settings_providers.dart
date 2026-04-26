import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/local/local_database_providers.dart';
import '../../data/drift_data_management_repository.dart';
import '../../data/shared_preferences_data_management_repository.dart';
import '../../domain/data_management_repository.dart';

final dataManagementRepositoryProvider = Provider<DataManagementRepository>((
  ref,
) {
  if (kIsWeb) {
    return SharedPreferencesDataManagementRepository();
  }

  return DriftDataManagementRepository(ref.watch(appDatabaseProvider));
});
