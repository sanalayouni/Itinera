import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:itinera/data/models/user_profile.dart';
import 'package:itinera/data/repositories/auth_repository.dart';
import 'package:itinera/data/repositories/photo_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(AuthRepository auth, PhotoRepository photos)
      : _auth = auth,
        _photos = photos,
        _profile = auth.currentUser;

  final AuthRepository _auth;
  final PhotoRepository _photos;
  UserProfile? _profile;

  bool _isSigningOut = false;
  bool _isSaving = false;
  bool _isSavingPhoto = false;
  bool _disposed = false;
  String? _errorMessage;

  UserProfile? get profile => _profile;
  bool get isSigningOut => _isSigningOut;
  bool get isSaving => _isSaving;
  bool get isSavingPhoto => _isSavingPhoto;
  String? get errorMessage => _errorMessage;

  /// Uploads the picture to Cloudinary, then saves its URL in the profile.
  Future<bool> updatePhoto(XFile file) async {
    _isSavingPhoto = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = await _photos.uploadPhoto(file);
      await _auth.updatePhotoUrl(url);
      _profile = _auth.currentUser; // read the new picture
      _isSavingPhoto = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isSavingPhoto = false;
      _errorMessage = 'Could not update your picture. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateName(String name) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.updateName(name);
      _profile = _auth.currentUser; // read the new name
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isSaving = false;
      _errorMessage = 'Could not update your name. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Returns true on success. The app then goes back to the sign-up page by
  /// itself, because the auth gate in main.dart listens to the login state.
  Future<bool> signOut() async {
    _isSigningOut = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.signOut();
      return true; // no notifyListeners: this ViewModel is about to be removed
    } catch (_) {
      _isSigningOut = false;
      _errorMessage = 'Could not log out. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // An upload can finish after the user logged out. Notifying a disposed
  // ViewModel would crash, so we block it.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}