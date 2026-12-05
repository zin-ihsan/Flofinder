import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'dart:async';

class BleService {
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  final FlutterReactiveBle _ble = FlutterReactiveBle();

  StreamSubscription<ConnectionStateUpdate>? _connectionSub;
  StreamSubscription<List<int>>? _notificationSub;
  String? connectedDeviceId;

  final Uuid serviceUuid = Uuid.parse("65a631cc-bc9a-4d4b-92ba-825aff29d294");
  final Uuid characteristicTxUuid = Uuid.parse(
    "dee3a104-eed3-4a32-98f6-6171e9e29da6",
  );
  final Uuid characteristicRxUuid = Uuid.parse(
    "f5f95af9-4df3-44f6-b640-0c5f4803b362",
  );

  final StreamController<DeviceConnectionState> _connectionStateController =
      StreamController<DeviceConnectionState>.broadcast();
  Stream<DeviceConnectionState> get connectionState =>
      _connectionStateController.stream;

  final StreamController<String> _dataController =
      StreamController<String>.broadcast();
  Stream<String> get dataStream => _dataController.stream;

  Stream<DiscoveredDevice> scanForDevices() {
    return _ble.scanForDevices(
      withServices: [serviceUuid],
      scanMode: ScanMode.lowLatency,
    );
  }

  Future<void> connectToDevice(String deviceId) async {
    if (connectedDeviceId != null && connectedDeviceId != deviceId) {
      await _connectionSub?.cancel();
      connectedDeviceId = null;
    }

    connectedDeviceId = deviceId;

    _connectionSub = _ble
        .connectToDevice(
          id: deviceId,
          connectionTimeout: const Duration(seconds: 20),
        )
        .listen(
          (update) async {
            _connectionStateController.add(update.connectionState);

            // Request MTU begitu tersambung
            if (update.connectionState == DeviceConnectionState.connected) {
              try {
                final mtu = await _ble.requestMtu(
                  deviceId: deviceId,
                  mtu: 185, // bisa 185–247 tergantung dukungan perangkat
                );
                print("MTU negotiated: $mtu");
              } catch (e) {
                print("Gagal minta MTU: $e");
              }
            }

            if (update.connectionState == DeviceConnectionState.disconnected) {
              _notificationSub?.cancel();
              _notificationSub = null;
            }
          },
          onError: (error) {
            _connectionStateController.add(DeviceConnectionState.disconnected);
          },
        );
  }

  void subscribeToCharacteristic() {
    if (connectedDeviceId == null) {
      throw Exception("No device connected");
    }

    final characteristic = QualifiedCharacteristic(
      serviceId: serviceUuid,
      characteristicId: characteristicTxUuid,
      deviceId: connectedDeviceId!,
    );

    _notificationSub = _ble.subscribeToCharacteristic(characteristic).listen((
      data,
    ) {
      final value = String.fromCharCodes(data);
      _dataController.add(value);
    });
  }

  Future<void> writeToCharacteristic(List<int> value) async {
    if (connectedDeviceId == null) {
      throw Exception("No device connected");
    }

    final characteristic = QualifiedCharacteristic(
      serviceId: serviceUuid,
      characteristicId: characteristicRxUuid,
      deviceId: connectedDeviceId!,
    );

    await _ble.writeCharacteristicWithResponse(characteristic, value: value);
  }

  Future<void> disconnectDevice() async {
    await _notificationSub?.cancel();
    _notificationSub = null;

    if (_connectionSub != null) {
      await _connectionSub?.cancel();
      _connectionSub = null;
      connectedDeviceId = null;
      _connectionStateController.add(DeviceConnectionState.disconnected);
    }
  }

  void dispose() {
    _connectionSub?.cancel();
    _notificationSub?.cancel();
    _dataController.close();
    _connectionStateController.close();
  }
}
