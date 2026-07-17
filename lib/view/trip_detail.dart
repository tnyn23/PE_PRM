import 'package:flutter/material.dart';
import '../entity/trip.dart';

class TripDetailScreen extends StatelessWidget {
  final HE180442Trip trip;
  
  const TripDetailScreen({Key? key, required this.trip}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Detail'), 
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: TextEditingController(text: trip.tripNo),
              decoration: const InputDecoration(labelText: 'Trip No'),
              readOnly: true,
            ),
            TextField(
              controller: TextEditingController(text: trip.tripName),
              decoration: const InputDecoration(labelText: 'Trip Name'),
              readOnly: true,
            ),
            TextField(
              controller: TextEditingController(text: trip.type),
              decoration: const InputDecoration(labelText: 'Type'),
              readOnly: true,
            ),
            TextField(
              controller: TextEditingController(text: trip.price.toString()),
              decoration: const InputDecoration(labelText: 'Price (\$)'),
              readOnly: true,
            ),
          ],
        ),
      ),
    );
  }
}
