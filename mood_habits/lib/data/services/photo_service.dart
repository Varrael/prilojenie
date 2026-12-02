import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Выбор фото с камеры или из галереи и копирование в папку приложения,
/// чтобы фото не пропало, если пользователь удалит его из галереи.
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndSave(ImageSource source,
      {String prefix = 'photo'}) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null; // пользователь передумал

    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      return Uri.dataFromBytes(bytes, mimeType: file.mimeType ?? 'image/jpeg')
          .toString();
    }

    final docs = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${docs.path}/photos');
    await photosDir.create(recursive: true);

    final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
    final target =
        '${photosDir.path}/${prefix}_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await file.saveTo(target);
    return target;
  }
}

/// В браузере фото хранится вместе с записью в IndexedDB, на телефоне — в файле.
ImageProvider savedPhoto(String path) {
  if (path.startsWith('data:')) {
    return MemoryImage(UriData.parse(path).contentAsBytes());
  }
  return FileImage(File(path));
}
