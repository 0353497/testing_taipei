import 'package:flutter/material.dart';

class MyBookingCalPage extends StatefulWidget {
  const MyBookingCalPage({super.key, required this.bookings});
  final List bookings;

  @override
  State<MyBookingCalPage> createState() => _MyBookingCalPageState();
}

class _MyBookingCalPageState extends State<MyBookingCalPage> {
  DateTime currentMonth = DateTime(2025, 10);
  DateTime? selectedDate;
  List<dynamic> selectedBookings = [];

  List<DateTime> getBookingDates() {
    List<DateTime> bookingDates = [];
    for (var booking in widget.bookings) {
      try {
        DateTime checkIn = DateTime.parse(booking["checkIn"]);
        DateTime checkOut = DateTime.parse(booking["checkOut"]);

        for (
          DateTime date = checkIn;
          date.isBefore(checkOut) || date.isAtSameMomentAs(checkOut);
          date = date.add(Duration(days: 1))
        ) {
          bookingDates.add(DateTime(date.year, date.month, date.day));
        }
      } catch (e) {
        print('Error parsing booking date: $e');
      }
    }
    return bookingDates;
  }

  List<dynamic> getBookingsForDate(DateTime date) {
    return widget.bookings.where((booking) {
      try {
        DateTime checkIn = DateTime.parse(booking["checkIn"]);
        DateTime checkOut = DateTime.parse(booking["checkOut"]);
        return (date.isAfter(checkIn) || date.isAtSameMomentAs(checkIn)) &&
            (date.isBefore(checkOut) || date.isAtSameMomentAs(checkOut));
      } catch (e) {
        return false;
      }
    }).toList();
  }

  void _selectDate(DateTime date) {
    setState(() {
      selectedDate = date;
      selectedBookings = getBookingsForDate(date);
    });
  }

  void _previousMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    });
  }

  Widget _buildCalendar() {
    final bookingDates = getBookingDates();
    final daysInMonth = DateTime(
      currentMonth.year,
      currentMonth.month + 1,
      0,
    ).day;
    final firstDayOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
    final firstWeekday = firstDayOfMonth.weekday % 7;

    List<Widget> calendarDays = [];

    const dayHeaders = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    for (String day in dayHeaders) {
      calendarDays.add(
        Container(
          padding: EdgeInsets.all(8),
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    for (int i = 0; i < firstWeekday; i++) {
      calendarDays.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(currentMonth.year, currentMonth.month, day);
      final isBookingDate = bookingDates.any(
        (bookingDate) =>
            bookingDate.year == date.year &&
            bookingDate.month == date.month &&
            bookingDate.day == date.day,
      );
      final isSelected =
          selectedDate != null &&
          selectedDate!.year == date.year &&
          selectedDate!.month == date.month &&
          selectedDate!.day == date.day;

      calendarDays.add(
        GestureDetector(
          onTap: () => _selectDate(date),
          child: Container(
            margin: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue
                  : isBookingDate
                  ? Colors.orange.shade300
                  : Colors.transparent,
              border: Border.all(
                color: isBookingDate ? Colors.orange : Colors.grey.shade300,
                width: isBookingDate ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                day.toString(),
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : isBookingDate
                      ? Colors.black
                      : Colors.black87,
                  fontWeight: isBookingDate
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: calendarDays,
    );
  }

  Widget _buildBookingDetails() {
    if (selectedBookings.isEmpty) {
      return Container(
        padding: EdgeInsets.all(16),
        child: Text(
          selectedDate != null
              ? "No bookings for ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"
              : "Select a date to view booking details",
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Booking Details for ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          ...selectedBookings
              .map(
                (booking) => Card(
                  margin: EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking["hotelName"] ?? "Hotel Name",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Guest: ${booking["firstName"]} ${booking["lastName"]}",
                        ),
                        Text("Room: ${booking["roomType"] ?? "Standard Room"}"),
                        Text("Check-in: ${booking["checkIn"]}"),
                        Text("Check-out: ${booking["checkOut"]}"),
                        Text(
                          "Adults: ${booking["adults"]}, Children: ${booking["children"]}",
                        ),
                        Text("Payment: ${booking["paymentMethod"] ?? "N/A"}"),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text("My Booking CAL"),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Month navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: Icon(Icons.arrow_back_ios),
                ),
                Text(
                  "${_getMonthName(currentMonth.month)} ${currentMonth.year}",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: Icon(Icons.arrow_forward_ios),
                ),
              ],
            ),
            SizedBox(height: 16),
            // Calendar
            _buildCalendar(),
            SizedBox(height: 24),
            // Booking details
            _buildBookingDetails(),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
