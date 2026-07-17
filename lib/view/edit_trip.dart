import 'package:flutter/material.dart';
import '../entity/trip.dart';
import '../service/database_helper.dart';

class EditTripScreen extends StatefulWidget {
  final HE180442Trip trip;
  
  const EditTripScreen({Key? key, required this.trip}) : super(key: key);

  @override
  State<EditTripScreen> createState() => _EditTripScreenState();
}

class _EditTripScreenState extends State<EditTripScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _tripNoController;
  late TextEditingController _tripNameController;
  late TextEditingController _priceController;
  
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _tripNoController = TextEditingController(text: widget.trip.tripNo);
    _tripNameController = TextEditingController(text: widget.trip.tripName);
    _priceController = TextEditingController(text: widget.trip.price.toString());
    _selectedType = widget.trip.type;
  }

  void _updateTrip() async {
    if (_formKey.currentState!.validate()) {
      final updatedTrip = HE180442Trip(
        tripID: widget.trip.tripID,
        tripName: _tripNameController.text.trim(),
        tripNo: _tripNoController.text.trim(),
        type: _selectedType,
        price: double.parse(_priceController.text.trim()),
      );

      try {
        await DatabaseHelper.instance.update(updatedTrip);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Trip updated successfully')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _tripNoController.dispose();
    _tripNameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Trip'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back), 
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _tripNoController,
                maxLength: 10,
                decoration: const InputDecoration(labelText: 'Trip No'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Trip No is required';
                  }
                  if (!RegExp(r'^T[A-Z0-9]*$').hasMatch(value)) {
                    return 'Must start with T, followed by uppercase letters or numbers';
                  }
                  if (value.length != 10) {
                     return 'Must be exactly 10 characters';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _tripNameController,
                maxLength: 50,
                decoration: const InputDecoration(labelText: 'Trip Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Trip Name is required';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Type'),
                items: ['Long', 'Short', 'Carpooling'].map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedType = newValue!;
                  });
                },
              ),
              TextFormField(
                controller: _priceController,
                maxLength: 5,
                decoration: const InputDecoration(labelText: 'Price (\$)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Price is required';
                  }
                  final price = double.tryParse(value);
                  if (price == null) {
                    return 'Invalid decimal number';
                  }
                  if (price <= 0 || price >= 1000) {
                    return 'Price must be > 0 and < 1000';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateTrip,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
