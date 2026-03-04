import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'weather_details_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: WeatherApp(toggleTheme: _toggleTheme),
    );
  }
}

class WeatherApp extends StatefulWidget {
  final VoidCallback toggleTheme;

  const WeatherApp({required this.toggleTheme});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  final TextEditingController _controller = TextEditingController();

  String? _city;
  String? _description;
  double? _temperature;
  String? _condition;

  double? _humidity;
  double? _windSpeed;
  double? _pressure;
  double? _feelsLike;

  bool _isLoading = false;

  List<String> _favoriteCities = [];

  final String _apiKey = 'e495740d20cb6fc461ec81eeefb0e701';

  Future<void> _fetchWeather(String city) async {
    if (city.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$_apiKey&units=metric';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          _city = data['name'];
          _description = data['weather'][0]['description'];
          _temperature = data['main']['temp'].toDouble();
          _condition = data['weather'][0]['main'].toLowerCase();
          _humidity = data['main']['humidity'].toDouble();
          _windSpeed = data['wind']['speed'].toDouble();
          _pressure = data['main']['pressure'].toDouble();
          _feelsLike = data['main']['feels_like'].toDouble();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('City not found')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching weather')),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  String _getImageForCondition(String? condition) {
    switch (condition) {
      case 'clear':
        return 'assets/clear.png';
      case 'clouds':
        return 'assets/cloud.png';
      case 'rain':
        return 'assets/rain.png';
      case 'snow':
        return 'assets/snow.png';
      case 'thunderstorm':
        return 'assets/thunderstorm.png';
      default:
        return 'assets/default.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Weather App"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: "Enter city name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () =>
                      _fetchWeather(_controller.text.trim()),
                ),
              ),
            ),
            SizedBox(height: 20),

            if (_isLoading)
              CircularProgressIndicator(),

            if (_city != null && !_isLoading)
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Image.asset(
                        _getImageForCondition(_condition),
                        height: 100,
                      ),
                      SizedBox(height: 10),
                      Text(_city!,
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      Text("${_temperature!.toStringAsFixed(1)} °C"),
                      Text(_description!),
                      SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  WeatherDetailsScreen(
                                city: _city!,
                                humidity: _humidity!,
                                windSpeed: _windSpeed!,
                                pressure: _pressure!,
                                feelsLike: _feelsLike!,
                              ),
                            ),
                          );
                        },
                        child: Text("View Details"),
                      ),

                      SizedBox(height: 10),

                      ElevatedButton.icon(
                        onPressed: () {
                          if (!_favoriteCities.contains(_city)) {
                            setState(() {
                              _favoriteCities.add(_city!);
                            });
                          }
                        },
                        icon: Icon(Icons.favorite),
                        label: Text("Add to Favorites"),
                      ),
                    ],
                  ),
                ),
              ),

            SizedBox(height: 20),

            if (_favoriteCities.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _favoriteCities.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: Icon(Icons.location_city),
                      title: Text(_favoriteCities[index]),
                      onTap: () =>
                          _fetchWeather(_favoriteCities[index]),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}