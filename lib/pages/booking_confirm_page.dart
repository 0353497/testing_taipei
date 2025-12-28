import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:testing_taipei/pages/my_bookings_page.dart';

class BookingConfirmPage extends StatefulWidget {
  const BookingConfirmPage({super.key, this.hotel, this.hotelRoom});
  final dynamic hotel;
  final dynamic hotelRoom;

  @override
  State<BookingConfirmPage> createState() => _BookingConfirmPageState();
}

class _BookingConfirmPageState extends State<BookingConfirmPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _checkInController = TextEditingController();
  final _checkOutController = TextEditingController();

  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _adults = 1;
  int _children = 0;
  String _travelPurpose = 'sightseeing';
  String _paymentMethod = 'cash';

  int get _numberOfRooms {
    int totalGuests = _adults + _children;
    int maxGuestsPerRoom = widget.hotelRoom["room_total_number_of_guests"] ?? 2;
    return (totalGuests / maxGuestsPerRoom).ceil();
  }

  double get _totalPrice {
    double basePrice = double.parse(
      widget.hotelRoom["room_price_for_one_night"].toString(),
    );
    double businessSurcharge = _travelPurpose == 'business' ? 150.0 : 0.0;
    int nights = _checkInDate != null && _checkOutDate != null
        ? _checkOutDate!.difference(_checkInDate!).inDays
        : 1;
    return (basePrice * _numberOfRooms * nights) + businessSurcharge;
  }

  String? _validateName(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < 1 || value.length > 15) {
      return '$fieldName must be between 1 and 15 characters';
    }
    if (!RegExp(r'^[a-zA-Z]+$').hasMatch(value)) {
      return '$fieldName can only contain letters';
    }
    return null;
  }

  DateTime? _parseDate(String dateStr) {
    dateStr = dateStr.trim();
    List<String> formats = ['dd/MM/yy', 'yyyy-MM-dd', 'MMM dd \'yy'];
    for (String format in formats) {
      try {
        return DateFormat(format).parse(dateStr);
      } catch (e) {
        continue;
      }
    }
    return null;
  }

  String _formatDisplayDate(DateTime date) {
    return DateFormat('E, MMM dd, yyyy').format(date);
  }

  String? _validateDate(String? value, bool isCheckOut) {
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }
    DateTime? date = _parseDate(value);
    if (date == null) {
      return 'Invalid date format. Use: 10/09/24, 2024-09-10, or Sep 10 \'24';
    }
    if (isCheckOut && _checkInDate != null) {
      if (!date.isAfter(_checkInDate!)) {
        return 'Check-out date must be after check-in date';
      }
    }
    return null;
  }

  void _updateAdults(int newValue) {
    if (newValue >= 1 && newValue <= 5) {
      setState(() {
        _adults = newValue;
        int maxChildren = _adults * 2;
        if (_children > maxChildren) {
          _children = maxChildren;
        }
      });
    }
  }

  void _updateChildren(int newValue) {
    int maxChildren = _adults * 2;
    if (newValue >= 0 && newValue <= maxChildren) {
      setState(() {
        _children = newValue;
      });
    }
  }

  void _showBookingConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        key: Key('booking_confirmation_dialog'),
        title: Text('Confirm Booking'),
        content: Text('Are you going to book this room?'),
        actions: [
          TextButton(
            key: Key('dialog_no_button'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text('No'),
          ),
          TextButton(
            key: Key('dialog_yes_button'),
            onPressed: () {
              Navigator.of(context).pop();
              _saveBookingAndNavigate();
            },
            child: Text('Yes'),
          ),
        ],
      ),
    );
  }

  void _saveBookingAndNavigate() {
    Map<String, dynamic> bookingData = {
      'firstName': _firstNameController.text,
      'lastName': _lastNameController.text,
      'checkIn': _checkInDate!.toIso8601String(),
      'checkOut': _checkOutDate!.toIso8601String(),
      'adults': _adults,
      'children': _children,
      'rooms': _numberOfRooms,
      'travelPurpose': _travelPurpose,
      'paymentMethod': _paymentMethod,
      'totalPrice': _totalPrice,
      'hotel': widget.hotel,
      'room': widget.hotelRoom,
      'bookingDate': DateTime.now().toIso8601String(),
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: Duration(seconds: 1),
        content: Text('Booking saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MyBookingsPage(bookings: [bookingData, bookingData, bookingData]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text("Booking confirm"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("You are going to reserve:"),
            Center(child: Text(widget.hotel["hotel_name"])),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.hotelRoom["room_type"]),
                    SizedBox(
                      width: 300,
                      height: 100,
                      child: Text(
                        overflow: TextOverflow.ellipsis,
                        maxLines: 3,
                        "Bed: ${widget.hotelRoom["room_bed_type"]} Total Number of guests: ${widget.hotelRoom["room_total_number_of_guests"]}",
                      ),
                    ),
                  ],
                ),
                Text("€${widget.hotelRoom["room_price_for_one_night"]}"),
              ],
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              decoration: InputDecoration(
                                labelText: 'First Name',
                                border: OutlineInputBorder(),
                                counterText:
                                    '${_firstNameController.text.length}/15',
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z]'),
                                ),
                                LengthLimitingTextInputFormatter(15),
                              ],
                              validator: (value) =>
                                  _validateName(value, 'First Name'),
                              onChanged: (value) => setState(() {}),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              decoration: InputDecoration(
                                labelText: 'Last Name',
                                border: OutlineInputBorder(),
                                counterText:
                                    '${_lastNameController.text.length}/15',
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z]'),
                                ),
                                LengthLimitingTextInputFormatter(15),
                              ],
                              validator: (value) =>
                                  _validateName(value, 'Last Name'),
                              onChanged: (value) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _checkInController,
                              decoration: InputDecoration(
                                labelText: 'Check-in Date',
                                border: OutlineInputBorder(),
                                hintText:
                                    '10/09/24, 2024-09-10, or Sep 10 \'24',
                              ),
                              validator: (value) => _validateDate(value, false),
                              onChanged: (value) {
                                DateTime? parsedDate = _parseDate(value);
                                if (parsedDate != null) {
                                  setState(() {
                                    _checkInDate = parsedDate;
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _checkOutController,
                              decoration: InputDecoration(
                                labelText: 'Check-out Date',
                                border: OutlineInputBorder(),
                                hintText:
                                    '10/09/24, 2024-09-10, or Sep 10 \'24',
                              ),
                              validator: (value) => _validateDate(value, true),
                              onChanged: (value) {
                                DateTime? parsedDate = _parseDate(value);
                                if (parsedDate != null) {
                                  setState(() {
                                    _checkOutDate = parsedDate;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Room Type'),
                            Flexible(
                              child: Text(widget.hotelRoom["room_type"]),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Adults'),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: _adults > 1
                                                ? () =>
                                                      _updateAdults(_adults - 1)
                                                : null,
                                            icon: Icon(Icons.remove),
                                          ),
                                          Text('$_adults'),
                                          IconButton(
                                            onPressed: _adults < 5
                                                ? () =>
                                                      _updateAdults(_adults + 1)
                                                : null,
                                            icon: Icon(Icons.add),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'Range: 1-5',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Children'),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: _children > 0
                                                ? () => _updateChildren(
                                                    _children - 1,
                                                  )
                                                : null,
                                            icon: Icon(Icons.remove),
                                          ),
                                          Text('$_children'),
                                          IconButton(
                                            onPressed: _children < (_adults * 2)
                                                ? () => _updateChildren(
                                                    _children + 1,
                                                  )
                                                : null,
                                            icon: Icon(Icons.add),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'Max: ${_adults * 2}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                          color: Colors.grey[100],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Rooms (Auto-calculated)'),
                            Text('$_numberOfRooms'),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Travel for business?',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ListTile(
                        title: Text('For sightseeing'),
                        leading: Radio<String>(
                          value: 'sightseeing',
                          groupValue: _travelPurpose,
                          onChanged: (value) =>
                              setState(() => _travelPurpose = value!),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      ListTile(
                        title: Text('+ €150 For business with a meeting room'),
                        leading: Radio<String>(
                          value: 'business',
                          groupValue: _travelPurpose,
                          onChanged: (value) =>
                              setState(() => _travelPurpose = value!),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Which way to pay?',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ListTile(
                        title: Text('Cash'),
                        leading: Radio<String>(
                          value: 'cash',
                          groupValue: _paymentMethod,
                          onChanged: (value) =>
                              setState(() => _paymentMethod = value!),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      ListTile(
                        title: Text('Credit card'),
                        leading: Radio<String>(
                          value: 'credit',
                          groupValue: _paymentMethod,
                          onChanged: (value) =>
                              setState(() => _paymentMethod = value!),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      ListTile(
                        title: Text('E-Pay'),
                        leading: Radio<String>(
                          value: 'epay',
                          groupValue: _paymentMethod,
                          onChanged: (value) =>
                              setState(() => _paymentMethod = value!),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SizedBox(height: 24),
                      Container(
                        padding: EdgeInsets.all(16),

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.euro, size: 24),
                            SizedBox(width: 8),
                            Text(
                              _totalPrice.toStringAsFixed(2),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              if (_adults + _children == 0 ||
                                  (_adults == 0 && _children > 0)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Cannot have children only. At least 1 adult is required.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              _showBookingConfirmationDialog();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            'Book now',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _checkInController.dispose();
    _checkOutController.dispose();
    super.dispose();
  }
}
