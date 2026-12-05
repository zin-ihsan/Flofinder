import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

class MapViewScreen extends StatefulWidget {
  final double latitude;
  final double longitude;

  const MapViewScreen({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  GoogleMapController? _controller;
  String? _address;
  bool _isLoadingAddress = true;

  @override
  void initState() {
    super.initState();
    _getAddressFromLatLng();
  }

  Future<void> _getAddressFromLatLng() async {
    try {
      final placemarks =
          await placemarkFromCoordinates(widget.latitude, widget.longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _address =
              "${place.street ?? ''}, ${place.subLocality ?? ''}, ${place.locality ?? ''}, ${place.country ?? ''}";
          _isLoadingAddress = false;
        });
      }
    } catch (e) {
      setState(() {
        _address = "Alamat tidak ditemukan";
        _isLoadingAddress = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final LatLng point = LatLng(widget.latitude, widget.longitude);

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
                      onPressed: () => Navigator.pop(context),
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
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Location View",
                        style: GoogleFonts.inter(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 28,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 40.h),
                child: Container(
                  width: 350.w,
                  height: 580.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          height: 330.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20.r),
                            child: GoogleMap(
                              onMapCreated: (controller) =>
                                  _controller = controller,
                              initialCameraPosition: CameraPosition(
                                target: point,
                                zoom: 16,
                              ),
                              markers: {
                                Marker(
                                  markerId:
                                      const MarkerId('selected_location'),
                                  position: point,
                                  icon:
                                      BitmapDescriptor.defaultMarkerWithHue(
                                          BitmapDescriptor.hueRed),
                                  infoWindow: InfoWindow(
                                    title: "Selected Location",
                                    snippet: _isLoadingAddress
                                        ? "Loading address..."
                                        : _address ??
                                            "Alamat tidak ditemukan",
                                  ),
                                ),
                              },
                              zoomControlsEnabled: true,
                              myLocationEnabled: true,
                              myLocationButtonEnabled: true,
                              compassEnabled: true,
                            ),
                          ),
                        ),
                        SizedBox(height: 25.h),
                        const Text(
                          "Selected Location",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_isLoadingAddress)
                          const CircularProgressIndicator(
                            color: Color(0xFF61D576),
                            strokeWidth: 2,
                          )
                        else
                          Text(
                            _address ?? "Alamat tidak ditemukan",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        SizedBox(height: 10.h),
                        Text(
                          "Lat: ${widget.latitude.toStringAsFixed(6)} | Lng: ${widget.longitude.toStringAsFixed(6)}",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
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
