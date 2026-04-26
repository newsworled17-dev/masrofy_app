import 'setup_profile.dart';

abstract interface class SetupRepository {
  Stream<SetupProfile?> watchProfile();

  Future<SetupProfile?> loadProfile();

  Future<void> saveProfile(SetupProfile profile);

  Future<bool> hasCompletedSetup();
}
