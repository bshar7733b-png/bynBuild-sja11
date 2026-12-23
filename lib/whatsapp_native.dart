import 'dart:io';
import 'package:flutter/services.dart';

class WhatsAppNative {
  static const MethodChannel _channel = MethodChannel('com.bashar.gifts/whatsapp');

  static Future<bool> sendDirectToWhatsApp({
    required String phone,
    required String message,
    List<String> imagePaths = const [],
  }) async {
    final existingImages = <String>[];
    for (final p in imagePaths) {
      if (p.isNotEmpty && File(p).existsSync()) {
        existingImages.add(p);
      }
    }
    final res = await _channel.invokeMethod<bool>('sendDirectWhatsApp', {
      'phone': phone,
      'message': message,
      'imagePaths': existingImages,
    });
    return res ?? false;
  }
}
