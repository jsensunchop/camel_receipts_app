import 'package:flutter/services.dart';

class EHSNativeService{
  static const MethodChannel _channel = MethodChannel("com.ehs.safety/methods");

  static Future<Map<String, String>> getDeviceInfo() async{
    try{
      final Map<dynamic, dynamic> info = await _channel.invokeMethod('getDeviceInfo');
      return Map<String, String>.from(info);
    } on PlatformException catch (e) {
      throw Exception('Error getting device info: ${e.message}');
    }
  }
}