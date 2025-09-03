class CropAdvisor {
  String getCropRecommendation(String userInput, Map<String, dynamic>? weatherData) {
    final input = userInput.toLowerCase();
    final soilType = _extractSoilType(input);
    
    if (weatherData == null) {
      return "I need weather data to give you accurate recommendations. Please check your location settings.";
    }

    final temp = weatherData['main']?['temp'] ?? 0;
    final humidity = weatherData['main']?['humidity'] ?? 0;
    final description = weatherData['weather']?[0]?['description'] ?? '';

    return _generateRecommendation(soilType, temp, humidity, description);
  }

  String _extractSoilType(String input) {
    if (input.contains('clay')) return 'clay';
    if (input.contains('sandy')) return 'sandy';
    if (input.contains('loamy')) return 'loamy';
    return 'unknown';
  }

  String _generateRecommendation(String soilType, double temp, int humidity, String weather) {
    final crops = <String>[];
    
    // Temperature-based recommendations
    if (temp > 25) {
      crops.addAll(['Rice', 'Cotton', 'Sugarcane', 'Maize']);
    } else if (temp > 15) {
      crops.addAll(['Wheat', 'Barley', 'Potato', 'Tomato']);
    } else {
      crops.addAll(['Cabbage', 'Carrot', 'Peas']);
    }

    // Soil-specific filtering
    switch (soilType) {
      case 'clay':
        crops.retainWhere((crop) => ['Rice', 'Wheat', 'Cotton'].contains(crop));
        break;
      case 'sandy':
        crops.retainWhere((crop) => ['Potato', 'Carrot', 'Peas', 'Barley'].contains(crop));
        break;
      case 'loamy':
        // Loamy soil is good for most crops
        break;
      default:
        return "Please specify your soil type (clay, sandy, or loamy) for better recommendations.";
    }

    // Weather adjustments
    if (weather.contains('rain') && humidity > 70) {
      crops.removeWhere((crop) => ['Potato', 'Tomato'].contains(crop));
    }

    if (crops.isEmpty) {
      return "Based on current conditions, consider greenhouse farming or wait for better weather.";
    }

    return "🌾 Recommended crops for your $soilType soil:\n\n${crops.map((crop) => "• $crop").join('\n')}\n\n📊 Current conditions:\n• Temperature: ${temp.toInt()}°C\n• Humidity: $humidity%\n• Weather: $weather";
  }
}