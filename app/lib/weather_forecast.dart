import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/weather_service.dart';

class WeatherForecast extends StatefulWidget {
  const WeatherForecast({super.key});

  @override
  State<WeatherForecast> createState() => _WeatherForecastState();
}

class _WeatherForecastState extends State<WeatherForecast> {
  bool _loading = true;
  Map<String, dynamic>? _weather;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    try {
      final data = await WeatherService().getForecast("Jakarta");
      setState(() {
        _weather = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(411, 891),
      minTextAdapt: true,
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
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 260.w,
                    height: 80.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 20.w),
                        Text(
                          "Weather Forecast",
                          style: GoogleFonts.inter(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Image.asset(
                          "assets/logo_weather.png",
                          width: 40.w,
                          height: 40.h,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30.h),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 400),
                    width: 350.w,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: _loading
                        ? Center(
                            child: Column(
                              children: [
                                CircularProgressIndicator(color: Colors.green),
                                SizedBox(height: 15),
                                Text("Getting weather data..."),
                              ],
                            ),
                          )
                        : _weather == null
                            ? Text("Failed to load weather")
                            : _buildWeatherContent(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeatherContent() {
    final current = _weather!["current"];
    final forecast = _weather!["forecast"]["forecastday"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${current["temp_c"]}°C | ${current["condition"]["text"]}",
          style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 15),
        Text(
          "Next 3 Days:",
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 10),
        Column(
          children: forecast.map<Widget>((day) {
            return _weatherCard(
              date: day["date"],
              temp: "${day["day"]["avgtemp_c"]}°C",
              desc: day["day"]["condition"]["text"],
              icon: day["day"]["condition"]["icon"],
              humid: "${day["day"]["avghumidity"]}%",
              precip: "${day["day"]["totalprecip_mm"]} mm",
              rain: "${day["day"]["daily_chance_of_rain"]}%",
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _weatherCard({
    required String date,
    required String temp,
    required String desc,
    required String icon,
    required String humid,
    required String precip,
    required String rain,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(date, style: GoogleFonts.inter(fontSize: 15)),
              Spacer(),
              Image.network("https:$icon", width: 40),
            ],
          ),
          SizedBox(height: 6),
          Text(desc, style: GoogleFonts.inter(fontSize: 15)),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(temp, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Humidity: $humid", style: GoogleFonts.inter(fontSize: 13)),
                  Text("Precip: $precip", style: GoogleFonts.inter(fontSize: 13)),
                  Text("Chance: $rain", style: GoogleFonts.inter(fontSize: 13)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
