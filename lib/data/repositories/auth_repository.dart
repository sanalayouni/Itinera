import 'package:itinera/data/models/user_profile.dart';

abstract class AuthRepository {
  UserProfile? get currentUser;
  Future<void> signOut();
  Future<void> updatePhotoUrl(String url);
  Future<void> updateName(String name);
}