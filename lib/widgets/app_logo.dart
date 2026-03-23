import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  /// The logo image provided in this workspace.
  ///
  /// Note: it is stored in the Cursor project cache path, not inside
  /// `d:\\AMC-Ignacio\\assets/` yet.
  static const String _logoPath =
      r'C:\Users\STUDENT-PC13\.cursor\projects\d-AMC-Ignacio\assets\c__Users_STUDENT-PC13_AppData_Roaming_Cursor_User_workspaceStorage_9cdaf5624543b50e48dc36d42a290a53_images_spider_M-fd1d5600-2a7e-4445-a949-5119e6470fdd.png';

  final double size;

  const AppLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.image_not_supported_outlined),
      );
    }

    final file = File(_logoPath);
    if (!file.existsSync()) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.image_not_supported_outlined),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.file(
        file,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

