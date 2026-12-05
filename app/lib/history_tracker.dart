import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'helpers/history_helper.dart';
import 'helpers/thingsboard_helper.dart';
import 'map_view_screen.dart';

class HistoryTracker extends StatefulWidget {
  const HistoryTracker({super.key});

  @override
  State<HistoryTracker> createState() => _HistoryTrackerState();
}

class _HistoryTrackerState extends State<HistoryTracker> {
  List<Map<String, dynamic>> _historyData = [];
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final helper = HistoryHelper();
    final data = helper.getAllHistory();
    setState(() => _historyData = data.reversed.toList());
  }

  void _showTopSnack(String message, Color color, {int seconds = 2}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          backgroundColor: color,
          duration: Duration(seconds: seconds),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(top: 10.h, left: 16.w, right: 16.w),
        ),
      );
  }

  Future<void> _sendToCloud() async {
    if (_isSending) return;
    setState(() => _isSending = true);

    final helper = ThingsboardHelper();

    try {
      _showTopSnack('Connecting ...', Colors.blue.shade600);
      final connected = await helper.connectToCloud();
      if (!connected) throw Exception('Failed to connect to ThingsBoard');

      for (final item in _historyData) {
        final latlng = (item['latlng'] ?? '').toString();
        final parts = latlng.split(',');
        if (parts.length < 2) continue;

        final latitude = double.tryParse(parts[0].trim()) ?? 0.0;
        final longitude = double.tryParse(parts[1].trim()) ?? 0.0;
        final payload = {
          "longitude": longitude,
          "latitude": latitude,
          "N": double.tryParse(item['nit'].toString()) ?? 0,
          "P": double.tryParse(item['pho'].toString()) ?? 0,
          "K": double.tryParse(item['pot'].toString()) ?? 0,
          "pH": double.tryParse(item['ph'].toString()) ?? 0,
          "Humidity": double.tryParse(item['humid'].toString()) ?? 0,
          "Temperature": double.tryParse(item['temp'].toString()) ?? 0,
          "EC": double.tryParse(item['ec'].toString()) ?? 0,
        };

        final sent = await helper.sendToCloud(payload);
        if (!sent) throw Exception("Failed to send some data");
        await Future.delayed(const Duration(milliseconds: 250));
      }

      helper.disconnectFromCloud();
      _showTopSnack('All data sent successfully!', Colors.green.shade600, seconds: 3);
    } catch (e) {
      _showTopSnack('Send failed: $e', Colors.red.shade600, seconds: 3);
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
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
                    IconButton(
                      onPressed: _loadHistory,
                      icon: const Icon(Icons.refresh, color: Colors.black),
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
                      SizedBox(width: 20.w),
                      Text(
                        "History Tracker",
                        style: GoogleFonts.inter(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Image.asset(
                        "assets/tracker.png",
                        width: 60.w,
                        height: 60.h,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _historyData.isEmpty
                    ? Center(
                        child: Text(
                          'There is no data',
                          style: GoogleFonts.inter(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.only(top: 20.h, bottom: 100.h),
                        children: [
                          ..._historyData.map(
                            (d) => Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 10.h,
                              ),
                              child: HistoryItem(
                                latlng: d['latlng'] ?? '-',
                                n: 'N\n${d['nit']} mg/kg',
                                p: 'P\n${d['pho']} mg/kg',
                                k: 'K\n${d['pot']} mg/kg',
                                temp: 'Temp\n${d['temp']} °C',
                                ph: 'pH\n${d['ph']}',
                                hum: 'Hum\n${d['humid']}%',
                                ec: 'Ec\n${d['ec']} µS/cm',
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(16.w),
        child: ElevatedButton.icon(
          onPressed: _isSending ? null : _sendToCloud,
          icon: _isSending
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.cloud),
          label: Text(
            _isSending ? 'Sending...' : 'Save To Cloud',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF61D576),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 14.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30.r),
            ),
          ),
        ),
      ),
    );
  }
}

class HistoryItem extends StatelessWidget {
  final String latlng, n, p, k, temp, ph, hum, ec;

  const HistoryItem({
    super.key,
    required this.latlng,
    required this.n,
    required this.p,
    required this.k,
    required this.temp,
    required this.ph,
    required this.hum,
    required this.ec,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
              decoration: BoxDecoration(
                color: const Color(0xFF61D576),
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_pin, color: Colors.red),
                  SizedBox(width: 5.w),
                  Text(
                    latlng,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2,
              mainAxisSpacing: 4.h,
              crossAxisSpacing: 4.w,
              children: [
                _tableCell(n),
                _tableCell(p),
                _tableCell(k),
                _tableCell(temp),
                _tableCell(ph),
                _tableCell(hum),
                const SizedBox(),
                _tableCell(ec),
                const SizedBox(),
              ],
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () {
                final parts = latlng.split(',');
                if (parts.length == 2) {
                  final lat = double.tryParse(parts[0].trim()) ?? 0.0;
                  final lng = double.tryParse(parts[1].trim()) ?? 0.0;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          MapViewScreen(latitude: lat, longitude: lng),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Invalid coordinates format.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF61D576),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              child: Text(
                'View Location',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tableCell(String text) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
      ),
    );
  }
}
