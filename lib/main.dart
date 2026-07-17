import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'view/trip_list.dart';

void main() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const Tripmgtapp());
}

class Tripmgtapp extends StatelessWidget {
  const Tripmgtapp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trip Management App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TripListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
