import 'package:flutter/material.dart';

class MyBookingCalPage extends StatefulWidget {
  const MyBookingCalPage({super.key, required this.bookings});
  final List bookings;

  @override
  State<MyBookingCalPage> createState() => _MyBookingCalPageState();
}

class _MyBookingCalPageState extends State<MyBookingCalPage> {
  DateTime? selectedDate;

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      selectableDayPredicate: (day) {
        return !widget.bookings.any((booking) {
          final checkIn = DateTime.parse(booking["checkIn"]);
          final checkOut = DateTime.parse(booking["checkOut"]);
          return checkIn.isAfter(day) && checkOut.isBefore(day);
        });
      },
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2500),
    );
    if (picked != null && picked != selectedDate) {
      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _selectDate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text("My Booking CAL"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              selectedDate != null
                  ? "Selected Date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
                  : "No date selected",
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _selectDate, child: Text("Select Date")),
          ],
        ),
      ),
    );
  }
}
