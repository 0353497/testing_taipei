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
  DateTime? _selectedMonth;
  bool _sortByPriceAscending = true;

  List<dynamic> get _filteredAndSortedBookings {
    List<dynamic> result = List.from(widget.bookings);

    if (_selectedMonth != null) {
      result = result.where((booking) {
        if (booking["checkIn"] == null) return false;
        try {
          DateTime checkInDate = DateTime.parse(booking["checkIn"]);
          return checkInDate.year == _selectedMonth!.year &&
              checkInDate.month == _selectedMonth!.month;
        } catch (e) {
          return false;
        }
      }).toList();
    }

    result.sort((a, b) {
      double priceA = double.tryParse(a["totalPrice"]?.toString() ?? "0") ?? 0;
      double priceB = double.tryParse(b["totalPrice"]?.toString() ?? "0") ?? 0;
      return _sortByPriceAscending
          ? priceA.compareTo(priceB)
          : priceB.compareTo(priceA);
    });

    return result;
  }

  Future<void> _selectMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: 'Select Month',
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
    }
  }

  void _togglePriceSort() {
    setState(() {
      _sortByPriceAscending = !_sortByPriceAscending;
    });
  }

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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("List of my bookings"),
                      if (_selectedMonth != null)
                        Row(
                          children: [
                            Text(
                              "Filtered: ${DateFormat('MMM yyyy').format(_selectedMonth!)}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.clear, size: 16),
                              onPressed: () {
                                setState(() {
                                  _selectedMonth = null;
                                });
                              },
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints(),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _selectMonth,
                      icon: Icon(Icons.calendar_month),
                      tooltip: 'Filter by month',
                    ),
                    IconButton(
                      onPressed: _togglePriceSort,
                      icon: Icon(Icons.attach_money),
                      tooltip: 'Sort by price',
                    ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredAndSortedBookings.length,
                itemBuilder: (context, index) {
                  final booking = _filteredAndSortedBookings[index];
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
                final allBookings = List.from(widget.bookings);
                final newBooking = Map.from(widget.bookings.first);
                newBooking["checkIn"] = DateTime(2025, 12, 15).toString();
                allBookings[0] = newBooking;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyBookingCalPage(bookings: allBookings),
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
