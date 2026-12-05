import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'services/ble_service.dart';
import 'connect_bluetooth.dart';
import 'live_monitoring.dart';
import 'smart_prediction.dart';
import 'history_tracker.dart';
import 'weather_forecast.dart';

class SensorDataParser {
  static String extractPrediction(String csv) {
    final parts = csv.replaceAll(";", "").trim().split(',');
    if (parts.length > 7) {
      return parts[7].replaceAll(";", "").trim();
    }
    return "";
  }
}

class SmallCard extends StatelessWidget {
  final String title1;
  final String title2;
  final String buttonText;
  final String imagePath;
  final VoidCallback onPressed;

  const SmallCard({
    super.key,
    required this.title1,
    required this.title2,
    required this.buttonText,
    required this.imagePath,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160.w,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF61D576),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title1,
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    title2,
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Image.asset(
                imagePath,
                height: 50.h,
                width: 50.w,
                fit: BoxFit.contain,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              onPressed: onPressed,
              child: Text(
                buttonText,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BleService _bleService = BleService();
  bool isConnected = false;
  String? connectedDevice;
  String receivedMessage = "";

  StreamSubscription<String>? _dataSubscription;

  Future<void> _connectToDevice(String deviceId, String deviceName) async {
    try {
      await _bleService.connectToDevice(deviceId);
      if (!mounted) return;
      setState(() {
        isConnected = true;
        connectedDevice = deviceName;
      });
      _bleService.subscribeToCharacteristic();
      _listenToData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal connect ke $deviceName")));
    }
  }

  Future<void> _disconnectDevice() async {
    await _bleService.disconnectDevice();
    await _dataSubscription?.cancel();
    if (!mounted) return;
    setState(() {
      isConnected = false;
      connectedDevice = null;
      receivedMessage = "";
    });
  }

  void _listenToData() {
    _dataSubscription?.cancel();
    _dataSubscription = _bleService.dataStream.listen((data) {
      if (!mounted) return;

      // Ambil paket terakhir (jika ada banyak data dipisahkan ';')
      final packets = data.trim().split(';');
      final lastPacket = packets.isNotEmpty
          ? packets.lastWhere((p) => p.isNotEmpty, orElse: () => '')
          : '';
      if (lastPacket.isEmpty) return;

      // Ambil hanya nilai prediksi
      final prediction = SensorDataParser.extractPrediction(lastPacket);

      // Update hanya kalau ada prediksi valid
      if (prediction.isNotEmpty) {
        setState(() {
          receivedMessage = prediction;
        });
      }
    });
  }

  @override
  void dispose() {
    _bleService.disconnectDevice();
    _dataSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(411, 891),
      minTextAdapt: true,
      splitScreenMode: true,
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
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 80.h),
                    Padding(
                      padding: EdgeInsets.only(left: 10.w),
                      child: Text(
                        'Hello GroUsers!',
                        style: GoogleFonts.inter(
                          fontSize: 30.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      height: 140.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 15.w),
                            child: Text(
                              "Let's Grow Smart\nwith Grofinder",
                              style: GoogleFonts.inter(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Image.asset(
                            "assets/flofinder_grow.png",
                            width: 100.w,
                            height: 100.h,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        SizedBox(width: 5.w),
                        _buildStatusCard(
                          title: isConnected ? "Connected" : "Disconnected",
                          icon: isConnected
                              ? "assets/connected.png"
                              : "assets/disconnected.png",
                          width: 180.w,
                        ),
                        SizedBox(width: 15.w),
                        _buildStatusCard(
                          title: isConnected
                              ? connectedDevice ?? "GroFinder"
                              : "Device Name",
                          icon: "assets/device_name.png",
                          width: 190.w,
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Column(
                          children: [
                            _buildTopCard(),
                            SizedBox(height: 15.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SmallCard(
                                  title1: "Live",
                                  title2: "Monitoring",
                                  buttonText: "View Parameters",
                                  imagePath: "assets/live_monitoring.png",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LiveMonitoring(
                                          bleService: _bleService,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SmallCard(
                                  title1: "Tracker",
                                  title2: "History",
                                  buttonText: "View Tracker",
                                  imagePath: "assets/tracker.png",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => HistoryTracker(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SmallCard(
                                  title1: "Smart",
                                  title2: "Prediction",
                                  buttonText: "Start Prediction",
                                  imagePath: "assets/smart_prediction.png",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SmartPrediction(
                                          predictionData: receivedMessage,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SmallCard(
                                  title1: "Weather",
                                  title2: "Forecast",
                                  buttonText: "View",
                                  imagePath: "assets/logo_weather.png",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder : (context) => const WeatherForecast()
                                      )
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusCard({
    required String title,
    required String icon,
    required double width,
  }) {
    return Container(
      width: width,
      height: 60.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          Image.asset(icon, width: 30.w, height: 30.h),
        ],
      ),
    );
  }

  Widget _buildTopCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      height: 120.h,
      decoration: BoxDecoration(
        color: const Color(0xFF61D576),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isConnected ? "Device Connected!" : "Ready to grow smart?",
                style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                isConnected
                    ? "Your GroFinder is ready"
                    : "Connect your \nGroFinder now!",
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/plant.png", width: 60.w, height: 60.h),
              ElevatedButton(
                onPressed: () async {
                  if (isConnected) {
                    await _disconnectDevice();
                  } else {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ConnectBluetooth(),
                      ),
                    );
                    if (result != null &&
                        result["id"] != null &&
                        result["name"] != null) {
                      await _connectToDevice(result["id"], result["name"]);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 4.h,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  isConnected ? "Disconnect" : "Connect",
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
