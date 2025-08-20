import 'package:flutter/material.dart';
import 'package:map_location_update/screens/location_screen.dart';

void main() {

  runApp(MyApp());
  
}
class MyApp  extends StatelessWidget{
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
  
    return MaterialApp(home: LocationScreen(),
    debugShowCheckedModeBanner: false,);
  }
  
}