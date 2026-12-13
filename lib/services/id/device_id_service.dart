import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class DeviceIdService {
  static const String _deviceIdKey = 'deviceId';
  static const Uuid _uuid = Uuid();
  
  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDeviceId = prefs.getString(_deviceIdKey);
    if (savedDeviceId != null && savedDeviceId.trim().isNotEmpty) {
      print('========================================');
      print('DEVICE ID');
      print('========================================');
      print('Device ID sudah tersedia');
      print('Device ID: $savedDeviceId');
      print('Length: ${savedDeviceId.length}');
      print('========================================');
      return savedDeviceId.trim();
    }
    final newDeviceId = _uuid.v4();
    if (newDeviceId.length > 255) {
      throw Exception('Device ID melebihi 255 karakter');
    }
    final saved = await prefs.setString(_deviceIdKey, newDeviceId);
    if (!saved) {
      throw Exception('Device ID gagal disimpan');
    }
    print('========================================');
    print('DEVICE ID CREATED');
    print('========================================');
    print('Device ID baru dibuat');
    print('Device ID: $newDeviceId');
    print('Length: ${newDeviceId.length}');
    print('========================================');
    return newDeviceId;
  }

  Future<void> clearDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_deviceIdKey);
    print('========================================');
    print('DEVICE ID CLEARED');
    print('========================================');
  }
}