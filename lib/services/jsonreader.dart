import 'dart:convert';

import 'package:flutter/services.dart';

class Jsonreader {
  static Future<List> readHotels() async {
    final json = await rootBundle.loadString("assets/hotels.json");
    final data = await jsonDecode(json);
    return data;
  }

  static Future<dynamic> readHotel(int hotelId) async {
    final json = await rootBundle.loadString(
      "assets/hotels_details.$hotelId.json",
    );
    final data = await jsonDecode(json);
    return data;
  }
}
