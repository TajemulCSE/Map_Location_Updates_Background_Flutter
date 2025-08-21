import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreen();
}

class _LocationScreen extends State<LocationScreen> {
  //String _location = "your location is";
  Timer? _time;
  List<String> _locationHistory = [];

  @override
  void initState() {
    _loadLocationHistory();
    _getLocation();

    //update afer 1 min

    _time = Timer.periodic(Duration(minutes: 1), (timer) {
      _getLocation();
    });
  }

  Future<void> _getLocation() async {
    bool locationServiceEnabled;
    LocationPermission locationPermission;

    locationServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!locationServiceEnabled) {
      setState(() {
        _locationHistory.add("Location service desabled");
        return;
      });
    }
    locationPermission = await Geolocator.checkPermission();

    if (locationPermission == LocationPermission.denied) {
      //if denied it will again request for persmission from user
      locationPermission = await Geolocator.requestPermission();
      if (locationPermission == LocationPermission.denied) {
        setState(() {
          _locationHistory.add("Location service are disabled");

          print("Service Enabled: $locationServiceEnabled");
          print("Permission: $locationPermission");

          return;
        });
      }
    }

    if (locationPermission == LocationPermission.deniedForever) {
      setState(() {
        _locationHistory.add("Location permission denied permantly");
        return;
      });
    }

    // to get location
    Position userPosition = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.high),
    );
    setState(() {
      _locationHistory.add(
        "Lat: ${userPosition.latitude}, Lng:${userPosition.longitude}",
      );
      _saveLocationHistory();
    });
  }

  Future<void> _loadLocationHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _locationHistory = prefs.getStringList('locations') ?? [];
    });
  }

  Future<void> _saveLocationHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setStringList('locations', _locationHistory);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Location updates ")),
      body: ListView.builder(
        itemCount: _locationHistory.length,
        itemBuilder: (context, index) {
          return Text("${index + 1}.${_locationHistory[index]}");
        },
      ),
    );
  }
}
