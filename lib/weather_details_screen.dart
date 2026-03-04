import 'package:flutter/material.dart';

class WeatherDetailsScreen extends StatelessWidget {
  final String city;
  final double humidity;
  final double windSpeed;
  final double pressure;
  final double feelsLike;

  const WeatherDetailsScreen({
    required this.city,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.feelsLike,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Weather Details"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(city,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                ListTile(
                  leading: Icon(Icons.water_drop),
                  title: Text("Humidity"),
                  trailing: Text("$humidity%"),
                ),
                ListTile(
                  leading: Icon(Icons.air),
                  title: Text("Wind Speed"),
                  trailing: Text("$windSpeed m/s"),
                ),
                ListTile(
                  leading: Icon(Icons.speed),
                  title: Text("Pressure"),
                  trailing: Text("$pressure hPa"),
                ),
                ListTile(
                  leading: Icon(Icons.thermostat),
                  title: Text("Feels Like"),
                  trailing: Text("$feelsLike °C"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}