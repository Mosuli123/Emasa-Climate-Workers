import 'home.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'weather_service.dart';
import 'package:geocoding/geocoding.dart'; 
import 'login_page.dart';
import 'chatbot_page.dart';
/*
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}
*/

Future main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: const FirebaseOptions(
            apiKey: "AIzaSyDYCoMbBzk080TrGRoko6zz5o5RMy3TH-k",
            appId: "1:9689807963:web:73def979db8294dfc4937e",
            messagingSenderId: "9689807963",
            projectId: "emasa-climate-workers"));
  }
  await Firebase.initializeApp();
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EMASA CLIMATE WORKERS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 31, 211, 7)),
      ),
      home: LoginPage(),
  
      routes: {
        '/home': (context) => const HomePage(),
        '/weather': (context) => const WeatherScreen(),
      },
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService weatherService = WeatherService();
  Map<String, dynamic>? weatherData;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getWeatherForCurrentLocation();
  }

  Future<void> getWeatherForCurrentLocation() async {
    setState(() => isLoading = true);

    bool serviceEnabled;
    LocationPermission permission;

    // Check if location service is enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => isLoading = false);
      return;
    }

    // Request permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => isLoading = false);
      return;
    }

    try {
      // Get current GPS location
      final position = await Geolocator.getCurrentPosition(
        // ignore: deprecated_member_use
        desiredAccuracy: LocationAccuracy.high,
      );

      // Reverse geocode coordinates to place name
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final place = placemarks.first;
      final locationName =
          '${place.locality}, ${place.subAdministrativeArea}, ${place.administrativeArea}';

      // Fetch weather data
      final data = await weatherService.fetchWeatherByLocation(
        position.latitude,
        position.longitude,
      );

      setState(() {
        weatherData = data as Map<String, dynamic>;
        weatherData!['customLocationName'] = locationName;
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error: $e');
      }
      setState(() {
        isLoading = false;
        weatherData = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Current Location Weather')),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : weatherData != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '📍 ${(weatherData?['customLocationName'] ?? weatherData?['name']) ?? 'Unknown'}',
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${weatherData?['main']?['temp'] ?? '--'} °C',
                        style: const TextStyle(fontSize: 40),
                      ),
                      Text(
                        '${weatherData?['weather']?[0]?['description'] ?? 'No description'}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 10),
                      Text('💧 Humidity: ${weatherData?['main']?['humidity'] ?? '--'}%'),
                      Text('🌬️ Wind: ${weatherData?['wind']?['speed'] ?? '--'} m/s'),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatbotPage(weatherData: weatherData),
                            ),
                          );
                        },
                        child: const Text('🤖 Get Crop Advice'),
                      ),
                    ],
                  )
                : const Text(
                    'Could not fetch weather data.\nPlease check your internet or location settings.',
                    textAlign: TextAlign.center,
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: getWeatherForCurrentLocation,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

