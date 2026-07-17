import 'package:flutter/material.dart';
import '../entity/trip.dart';
import '../service/database_helper.dart';
import 'create_trip.dart';
import 'edit_trip.dart';
import 'trip_detail.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({Key? key}) : super(key: key);

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  late Future<List<HE180442Trip>> trips;

  @override
  void initState() {
    super.initState();
    refreshTrips();
  }

  void refreshTrips() {
    setState(() {
      trips = DatabaseHelper.instance.readAllTrips();
    });
  }

  Future<void> _deleteTrip(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text('Are you sure you want to delete?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.delete(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delete successful')),
        );
      }
      refreshTrips();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip List'),
      ),
      body: FutureBuilder<List<HE180442Trip>>(
        future: trips,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No trips available'));
          }

          final items = snapshot.data!;
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('#')),
                  DataColumn(label: Text('No')),
                  DataColumn(label: Text('Trip Name')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Avg Price (\$)')),
                  DataColumn(label: Text('Action')),
                ],
                rows: items.asMap().entries.map((entry) {
                  int index = entry.key;
                  HE180442Trip trip = entry.value;
                  return DataRow(cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TripDetailScreen(trip: trip),
                            ),
                          );
                        },
                        child: Text(
                          trip.tripNo,
                          style: const TextStyle(
                            decoration: TextDecoration.underline,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ),
                    DataCell(Text(trip.tripName)),
                    DataCell(Text(trip.type)),
                    DataCell(Text(trip.price.toString())),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () => _deleteTrip(trip.tripID!),
                            child: const Text('Delete', style: TextStyle(color: Colors.blue)),
                          ),
                          const Text(' | '),
                          InkWell(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditTripScreen(trip: trip),
                                ),
                              );
                              refreshTrips();
                            },
                            child: const Text('Edit', style: TextStyle(color: Colors.blue)),
                          ),
                        ],
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateTripScreen(),
            ),
          );
          refreshTrips();
        },
        label: const Text('Add New Trip'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
