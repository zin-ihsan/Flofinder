import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/ble_service.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class ConnectBluetooth extends StatefulWidget {
  const ConnectBluetooth({super.key});

  @override
  State<ConnectBluetooth> createState() => _ConnectBluetoothState();
}

class _ConnectBluetoothState extends State<ConnectBluetooth> {
  final BleService _bleService = BleService();
  StreamSubscription<DiscoveredDevice>? _scanSub;
  List<DiscoveredDevice> devices = [];
  bool _isConnecting = false;
  String? _connectingDeviceName;

  @override
  void initState() {
    super.initState();
    _checkPermissions().then((_) {
      _startScan();
    });
  }

  Future<void> _checkPermissions() async {
    final permissions = [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.location,
    ];
    for (var p in permissions) {
      if (await p.isDenied) {
        await p.request();
      }
    }
  }

  void _startScan() {
    devices.clear();
    _scanSub?.cancel();

    _scanSub = _bleService.scanForDevices().listen((device) {
      if (device.name.isNotEmpty) {
        final known = devices.any((d) => d.id == device.id);
        if (!known) {
          setState(() {
            devices.add(device);
          });
        }
      }
    });

    Future.delayed(const Duration(seconds: 10), () {
      _scanSub?.cancel();
    });
  }

  Future<void> _connect(DiscoveredDevice device) async {
    await _scanSub?.cancel();

    setState(() {
      _isConnecting = true;
      _connectingDeviceName = device.name.isNotEmpty ? device.name : device.id;
    });

    try {
      await _bleService.connectToDevice(device.id);

      if (!mounted) return;
      showTopNotification(context, "Connected to ${device.name}");

      Navigator.pop(context, {
        "id": device.id,
        "name": device.name.isNotEmpty ? device.name : device.id,
      });
    } catch (e) {
      debugPrint("Connection error: $e");
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
      showTopNotification(context, "Connection failed: $e");
    }
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshDevices() async {
    await _scanSub?.cancel();
    _startScan();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(411, 891),
      builder: (_, __) {
        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/background_flofinder.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 20.w, top: 10.h),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context, null),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Container(
                      width: 300.w,
                      height: 80.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 30.w),
                          Text(
                            "Select Your\nGrofinder Device",
                            style: GoogleFonts.inter(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 25.w),
                          Image.asset(
                            "assets/device_name.png",
                            width: 65.w,
                            height: 65.h,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isConnecting)
                    Padding(
                      padding: EdgeInsets.all(20.h),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Color(0xFF61D576)),
                          SizedBox(height: 10.h),
                          Text(
                            "Connecting to $_connectingDeviceName...",
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!_isConnecting)
                    Padding(
                      padding: EdgeInsets.only(top: 20.h),
                      child: Container(
                        width: 350.w,
                        height: 600.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: RefreshIndicator(
                          onRefresh: _refreshDevices,
                          child: devices.isEmpty
                              ? Center(
                                  child: Text(
                                    "Scanning devices...",
                                    style: GoogleFonts.inter(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: devices.length,
                                  itemBuilder: (context, index) {
                                    final device = devices[index];
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 25.w,
                                      ),
                                      child: DeviceCard(
                                        name: device.name.isNotEmpty
                                            ? device.name
                                            : device.id,
                                        onTap: () => _connect(device),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class DeviceCard extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const DeviceCard({super.key, required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(30.r),
        onTap: onTap,
        child: Container(
          height: 45.h,
          decoration: BoxDecoration(
            color: Color(0xFF61D576),
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Center(
            child: Text(
              name,
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TopNotification extends StatefulWidget {
  final String message;
  final VoidCallback onDismissed;
  const TopNotification({
    Key? key,
    required this.message,
    required this.onDismissed,
  }) : super(key: key);

  @override
  State<TopNotification> createState() => _TopNotificationState();
}

class _TopNotificationState extends State<TopNotification>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _offset = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
    Future.delayed(const Duration(seconds: 2)).then((_) {
      _controller.reverse().then((value) => widget.onDismissed());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _offset,
        child: Material(
          elevation: 8,
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.bluetooth_connected, color: Colors.black),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.message,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showTopNotification(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) =>
        TopNotification(message: message, onDismissed: () => entry.remove()),
  );

  overlay.insert(entry);
}
