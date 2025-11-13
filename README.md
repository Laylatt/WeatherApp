# Project 6: Weather App
Trần Thị Mỹ Linh - 22GIT - 22IT155
## **Goal**
Fetch and display live weather data.

## **Description**
This Flutter project is a **real-time weather forecast app** that displays current weather information based on the user’s **geolocation**.  
It demonstrates the use of APIs, JSON parsing, and asynchronous UI rendering using `FutureBuilder`.

## **Technical Requirements**
- Flutter packages:
  - `geolocator` – to get the user's current location (latitude & longitude)
  - `http` – to make API requests for live weather data
- `FutureBuilder` – to handle asynchronous UI updates
- JSON parsing – to convert API data into readable UI components

## **Features**
- Automatically detects user location using GPS
- Fetches live weather data from an API (e.g., OpenWeatherMap)
- Displays temperature, weather condition, and city name
- Handles loading and error states gracefully
- Clean, responsive UI design

## struture
weather_app/
│
├─ lib/
│  ├─ main.dart           # Entry point
│  ├─ weather_service.dart # Handles API calls
│  ├─ location_service.dart # Handles geolocation
│  └─ weather_screen.dart  # UI layout
│
└─ pub
