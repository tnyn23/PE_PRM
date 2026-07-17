class HE180442Trip {
  int? tripID;
  String tripName;
  String tripNo;
  String type;
  double price;

  HE180442Trip({
    this.tripID,
    required this.tripName,
    required this.tripNo,
    required this.type,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'Trip_ID': tripID,
      'Trip_Name': tripName,
      'Trip_No': tripNo,
      'Type': type,
      'Price': price,
    };
  }

  factory HE180442Trip.fromMap(Map<String, dynamic> map) {
    return HE180442Trip(
      tripID: map['Trip_ID'] as int?,
      tripName: map['Trip_Name'] as String,
      tripNo: map['Trip_No'] as String,
      type: map['Type'] as String,
      price: (map['Price'] as num).toDouble(),
    );
  }
}
