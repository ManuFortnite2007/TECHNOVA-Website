import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LogoStorageService {
  final ImagePicker picker;

  LogoStorageService({ImagePicker? picker})
      : picker = picker ?? ImagePicker();

  Future<String?> pickAndStoreLogo() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1400,
    );

    if (file == null) return null;

    final documents = await getApplicationDocumentsDirectory();
    final brandingDir = Directory(p.join(documents.path, 'branding'));

    if (!await brandingDir.exists()) {
      await brandingDir.create(recursive: true);
    }

    final extension = p.extension(file.path).isEmpty
        ? '.jpg'
        : p.extension(file.path);

    final destination = File(
      p.join(brandingDir.path, 'gym_logo$extension'),
    );

    await File(file.path).copy(destination.path);
    return destination.path;
  }
}
