import 'package:firebase_auth/firebase_auth.dart';
import 'package:itinera/data/models/user_profile.dart';
import 'package:itinera/data/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  UserProfile? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;

    final email = user.email ?? '';
    final displayName = user.displayName?.trim() ?? '';

    return UserProfile(
      uid: user.uid,
      // If the account has no name, use the part of the email before the @.
      name: displayName.isNotEmpty ? displayName : email.split('@').first,
      email: email,
      photoUrl: user.photoURL,
    );
  }

  @override
  Future<void> updateName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user is logged in');

    await user.updateDisplayName(name);
    await user.reload(); // refresh the local copy
  }

  @override
  Future<void> updatePhotoUrl(String url) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user is logged in');

    await user.updatePhotoURL(url);
    await user.reload();
  }

  @override
  Future<void> signOut() => _auth.signOut();
}