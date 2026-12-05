import 'package:hive/hive.dart';
import 'package:flutter_application_flofinder/live_monitoring.dart';

 class HistoryHelper {
  static final HistoryHelper _instance = HistoryHelper._internal();
  factory HistoryHelper() => _instance;
  HistoryHelper._internal();

  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox('historyBox');
  }

  Future<void> saveData(SensorData data, String latlng) async {
    final timestamp = DateTime.now().toIso8601String();
    await _box.put(timestamp, {
      'latlng': latlng,
      'nit': data.nit,
      'pho': data.pho,
      'pot': data.pot,
      'ec': data.ec,
      'ph': data.ph,
      'temp': data.temp,
      'humid': data.humid,
      'time': timestamp,
    });
  }

  List<Map<String, dynamic>> getAllHistory() {
    return _box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}