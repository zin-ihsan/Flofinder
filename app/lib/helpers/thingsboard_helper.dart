import 'dart:convert';
import 'dart:io';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class ThingsboardHelper {
  final String host = 'mqtt.thingsboard.cloud';
  final int port = 8883;
  final String accessToken = 'YOUR_THINGSBOARD_ACCESS_TOKEN';

  late MqttServerClient _client;
  bool _isConnected = false;

  ThingsboardHelper() {
    _client = MqttServerClient.withPort(host, '', port);
    _client.secure = true;
    _client.securityContext = SecurityContext.defaultContext;
    _client.keepAlivePeriod = 20;
    _client.logging(on: false);
    _client.onDisconnected = _onDisconnected;
    _client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier('flofinder_${DateTime.now().millisecondsSinceEpoch}')
        .authenticateAs(accessToken, '')
        .startClean();
  }

  Future<bool> connectToCloud() async {
    if (_isConnected &&
        _client.connectionStatus?.state == MqttConnectionState.connected) {
      return true;
    }

    try {
      await _client.connect();
      _isConnected = true;
      return true;
    } catch (e) {
      _client.disconnect();
      _isConnected = false;
      return false;
    }
  }

  Future<bool> sendToCloud(Map<String, dynamic> data) async {
    if (!_isConnected) {
      final connected = await connectToCloud();
      if (!connected) return false;
    }

    try {
      final msg = jsonEncode(data);
      final builder = MqttClientPayloadBuilder()..addString(msg);

      _client.publishMessage(
        'v1/devices/me/telemetry',
        MqttQos.atLeastOnce,
        builder.payload!,
      );

      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } catch (e) {
      return false;
    }
  }

  void disconnectFromCloud() {
    if (_isConnected) {
      _client.disconnect();
      _isConnected = false;
    }
  }

  void _onDisconnected() {
    _isConnected = false;
  }
}
