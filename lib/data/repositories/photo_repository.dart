import 'package:image_picker/image_picker.dart';

abstract class PhotoRepository {
  /// Uploads the picture and returns its public URL.
  Future<String> uploadPhoto(XFile file);
}