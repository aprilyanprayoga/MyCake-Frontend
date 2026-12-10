import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

// Membaca gambar dari path hasil image_picker (jalan di Android dan web)
// dan mengirim content-type eksplisit supaya lolos filter backend
// (hanya image/jpeg, image/png, image/webp).
Future<MultipartFile> buildImagePart(String path) async {
  final file = XFile(path);
  final bytes = await file.readAsBytes();

  final hasExt = file.name.contains('.');
  var ext = hasExt ? file.name.split('.').last.toLowerCase() : 'jpg';
  if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) ext = 'jpg';

  final subtype = ext == 'png' ? 'png' : (ext == 'webp' ? 'webp' : 'jpeg');
  final base = hasExt
      ? file.name.substring(0, file.name.lastIndexOf('.'))
      : 'upload';

  return MultipartFile.fromBytes(
    bytes,
    filename: '$base.$ext',
    contentType: DioMediaType('image', subtype),
  );
}