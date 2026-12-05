import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SmartPrediction extends StatefulWidget {
  final String predictionData;
  const SmartPrediction({super.key, required this.predictionData});

  @override
  State<SmartPrediction> createState() => _SmartPredictionState();
}

class _SmartPredictionState extends State<SmartPrediction> {
  bool _isLoading = true;
  String _displayedPrediction = "";

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _isLoading = false;
        _displayedPrediction = widget.predictionData.isNotEmpty
            ? widget.predictionData
            : "No prediction data available";
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(411, 891),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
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
                          icon: Icon(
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
                      width: 250.w,
                      height: 80.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 20.w),
                          Text(
                            "Smart Prediction",
                            style: GoogleFonts.inter(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Image.asset(
                            "assets/smart_prediction.png",
                            width: 40.w,
                            height: 40.h,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 500),
                    width: 350.w,
                    height: 200.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        )
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 40.w,
                                height: 40.h,
                                child: CircularProgressIndicator(
                                  color: Colors.green,
                                  strokeWidth: 4,
                                ),
                              ),
                              SizedBox(height: 15.h),
                              Text(
                                "Analyzing data...",
                                style: GoogleFonts.inter(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            _displayedPrediction,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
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
