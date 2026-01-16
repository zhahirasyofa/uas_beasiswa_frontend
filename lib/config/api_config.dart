import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) return "http://localhost:8080/api";
    if (Platform.isAndroid) return "http://192.168.1.8:8080/api";
    return "http://localhost:8080/api";
  }
}
