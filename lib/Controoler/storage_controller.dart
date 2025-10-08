import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageController {
  static Future<String> upload(File file, {String fileType = 'images'}) async {
    try {
      String oldImage = path.basename(file.path);
      StorageFileApi ref = await Supabase.instance.client.storage.from(
        fileType,
      );
      if (await ref.exists(oldImage)) {
        await ref.remove([oldImage]);
      }
      String pathUrl = await ref.upload(path.basename(file.path), file);
      String imageUrl = ref.getPublicUrl(path.basename(file.path));
      if (pathUrl != '')
        return imageUrl;
      else
        return '';
    } catch (e) {
      print(e);
      return '';
    }
  }
}
