import 'package:flutter/material.dart';
import 'package:weather/weather.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/consts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WeatherFactory weatherFactory = WeatherFactory(OPENWEATHER_API_KEY);
  final TextEditingController locationController =
      TextEditingController(text: "Kemayoran");
  Weather? currentWeather;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchWeather(locationController.text);
  }

  Future<void> fetchWeather(String city) async {
    setState(() => isLoading = true);
    try {
      final weather = await weatherFactory.currentWeatherByCityName(city);
      setState(() {
        currentWeather = weather;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memuat cuaca: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        title: const Text("Weather App"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          
          Image.asset(
            "assets/images/weather_bg.png",
            fit: BoxFit.cover,
          ),

          
          Container(color: Colors.black.withOpacity(0.3)),

          
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 100, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: locationController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Masukkan kota",
                          labelStyle: const TextStyle(color: Colors.white),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Colors.white70),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => fetchWeather(locationController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                      ),
                      child: const Text("Cari"),
                    )
                  ],
                ),
              ),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : currentWeather == null
                        ? const Center(
                            child: Text(
                              "Belum ada data cuaca",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : weatherUI(),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 245, 245, 245),
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget weatherUI() {
    final w = currentWeather!;
    final now = w.date ?? DateTime.now();
    return SingleChildScrollView(
      child: Column(
        children: [
          Text(
            w.areaName ?? "",
            style: const TextStyle(fontSize: 20, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            DateFormat("h:mm a").format(now),
            style: const TextStyle(fontSize: 35, color: Colors.white),
          ),
          Text(
            "${DateFormat('EEEE').format(now)}, ${DateFormat("d MMM y").format(now)}",
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 20),
          Image.network(
            "http://openweathermap.org/img/wn/${w.weatherIcon}@4x.png",
            height: 150,
          ),
          Text(
            w.weatherDescription ?? "",
            style: const TextStyle(fontSize: 20, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            "${w.temperature?.celsius?.toStringAsFixed(0)}° C",
            style: const TextStyle(fontSize: 60, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.deepPurpleAccent.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  "Max: ${w.tempMax?.celsius?.toStringAsFixed(0)}° C",
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  "Min: ${w.tempMin?.celsius?.toStringAsFixed(0)}° C",
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  "Wind: ${w.windSpeed?.toStringAsFixed(0)} m/s",
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  "Humidity: ${w.humidity?.toStringAsFixed(0)}%",
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
