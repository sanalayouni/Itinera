import 'package:image_picker/image_picker.dart';
import 'package:itinera/data/repositories/photo_repository.dart';
import 'package:itinera/data/services/image_upload_service.dart';

class CloudinaryPhotoRepository implements PhotoRepository {
  CloudinaryPhotoRepository(this._service);

  final ImageUploadService _service;

  @override
  Future<String> uploadPhoto(XFile file) => _service.upload(file);
}