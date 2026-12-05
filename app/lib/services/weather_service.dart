import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "YOUR_WEATHER_API_KEY";

  Future<Map<String, dynamic>> getForecast(String city) async {
    final url = Uri.parse(
      "https://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$city&days=3&aqi=no&alerts=no",
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Failed to load weather");
    }

    return json.decode(response.body);
  }
}
