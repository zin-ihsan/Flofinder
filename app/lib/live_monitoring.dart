import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'helpers/history_helper.dart';
import 'services/ble_service.dart';

class SmallGreen extends StatelessWidget {
  final String params;
  final String logoPath;
  final String value;

  const SmallGreen({
    super.key,
    required this.logoPath,
    required this.params,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110.w,
      height: 100.h,
      decoration: BoxDecoration(
        color: const Color(0xFF61D576),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 15),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  params,
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Positioned(
            top: 6.h,
            right: 6.w,
            child: Image.asset(
              logoPath,
              width: 30.w,
              height: 30.h,
            ),
          ),
        ],
      ),
    );
  }
}

class SensorData {
  final String nit;
  final String pho;
  final String pot;
  final String ec;
  final String ph;
  final String temp;
  final String humid;
  final String prediction;

  SensorData({
    required this.nit,
    required this.pho,
    required this.pot,
    required this.ec,
    required this.ph,
    required this.temp,
    required this.humid,
    this.prediction = '',
  });

  factory SensorData.fromCsv(String csv, {SensorData? previous}) {
    final parts = csv.replaceAll(";", "").trim().split(',');
    if (parts.length < 7) {
      return previous ??
          SensorData(
            nit: '0',
            pho: '0',
            pot: '0',
            ec: '0',
            ph: '0',
            temp: '0',
            humid: '0',
            prediction: '',
          );
    }
    return SensorData(
      nit: parts[0].trim(),
      pho: parts[1].trim(),
      pot: parts[2].trim(),
      ec: parts[3].trim(),
      ph: parts[4].trim(),
      temp: parts[5].trim(),
      humid: parts[6].trim(),
      prediction: parts.length > 7 ? parts[7].replaceAll(";", "").trim() : '',
    );
  }
}

class LiveMonitoring extends StatefulWidget {
  final BleService? bleService;

  const LiveMonitoring({super.key, this.bleService});

  @override
  State<LiveMonitoring> createState() => _LiveMonitoringState();
}

class _LiveMonitoringState extends State<LiveMonitoring> {
  SensorData currentData = SensorData(
    nit: '0',
    pho: '0',
    pot: '0',
    ec: '0',
    ph: '0',
    temp: '0',
    humid: '0',
  );

  StreamSubscription<String>? _subscription;
  DateTime _lastUpdate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.bleService != null) {
      widget.bleService!.subscribeToCharacteristic();
      _subscription = widget.bleService!.dataStream.listen((str) {
        if (str.isEmpty) return;
        final packets = str.trim().split(';');
        final lastPacket =
            packets.isNotEmpty ? packets.lastWhere((p) => p.isNotEmpty, orElse: () => '') : '';
        if (lastPacket.isEmpty) return;
        final now = DateTime.now();
        if (now.difference(_lastUpdate).inMilliseconds < 200) return;
        _lastUpdate = now;
        final data = SensorData.fromCsv(lastPacket, previous: currentData);
        if (!mounted) return;
        setState(() {
          currentData = data;
        });
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 10.h),
                child: Container(
                  width: 250.w,
                  height: 80.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Live Monitoring",
                        style: GoogleFonts.inter(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Image.asset(
                        "assets/live_monitoring.png",
                        width: 60.w,
                        height: 60.h,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 40.h),
                child: Container(
                  width: 350.w,
                  height: 550.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SmallGreen(
                              logoPath: "assets/N.png",
                              params: "Nitrogen",
                              value: currentData.nit,
                            ),
                            SmallGreen(
                              logoPath: "assets/P.png",
                              params: "Phosphorus",
                              value: currentData.pho,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SmallGreen(
                              logoPath: "assets/K.png",
                              params: "Potassium",
                              value: currentData.pot,
                            ),
                            SmallGreen(
                              logoPath: "assets/pH.png",
                              params: "pH",
                              value: currentData.ph,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SmallGreen(
                              logoPath: "assets/electroconductivity.png",
                              params: "EC",
                              value: currentData.ec,
                            ),
                            SmallGreen(
                              logoPath: "assets/humidity.png",
                              params: "Humidity",
                              value: "${currentData.humid}%",
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SmallGreen(
                              logoPath: "assets/temp.png",
                              params: "Temperature",
                              value: "${currentData.temp}°C",
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        ElevatedButton(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  setState(() => _isSaving = true);
                                  await Future.delayed(const Duration(milliseconds: 400));
                                  LocationPermission permission = await Geolocator.requestPermission();
                                  if (permission == LocationPermission.denied ||
                                      permission == LocationPermission.deniedForever) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Izin lokasi belum diberikan!'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                    setState(() => _isSaving = false);
                                    return;
                                  }
                                  final position = await Geolocator.getCurrentPosition();
                                  final latlng = '${position.latitude}, ${position.longitude}';
                                  await HistoryHelper().saveData(currentData, latlng);
                                  await Future.delayed(const Duration(seconds: 1));
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            'All data saved successfully!',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(color: Colors.white),
                                          ),
                                          backgroundColor: Colors.blue,
                                          duration: const Duration(seconds: 2),
                                          behavior: SnackBarBehavior.floating,
                                          margin: EdgeInsets.only(top: 10.h, left: 16.w, right: 16.w),
                                        ),
                                      );
                                  }
                                  setState(() => _isSaving = false);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF61D576),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
                          ),
                          child: _isSaving
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'Saving...',
                                      style: GoogleFonts.inter(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Save Data',
                                  style: GoogleFonts.inter(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
