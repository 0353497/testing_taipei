import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:testing_taipei/pages/my_booking_cal_page.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key, required this.bookings});
  final List<dynamic> bookings;

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text("My Bookings"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("List of my bookings"),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        //filter date
                      },
                      icon: Icon(Icons.calendar_month),
                    ),
                    IconButton(onPressed: () {}, icon: Icon(Icons.money)),
                  ],
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: widget.bookings.length,
                itemBuilder: (context, index) {
                  final booking = widget.bookings[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Center(child: Text("${index + 1}")),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${booking["firstName"]} ${booking["lastName"]} \n ${booking["hotel"]["hotel_name"]}",
                                ),
                                Text(
                                  "${_formatDate(booking["checkIn"])} to ${_formatDate(booking["checkOut"])}",
                                ),
                                Text(
                                  "${booking["adults"]} Adults, ${booking["children"]} Children, ${booking["rooms"]} Room(s)",
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "${booking["travelPurpose"]}   ${booking["paymentMethod"]}",
                                    ),
                                    Text("€${booking["totalPrice"]}"),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyBookingCalPage(bookings: widget.bookings),
                  ),
                );
              },
              child: Text("My Booking CAL"),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(dateString) {
    if (dateString == null) return '';

    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('EEE, MMM d, y').format(date);
    } catch (e) {
      return dateString.toString();
    }
  }
}
