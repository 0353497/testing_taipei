import 'package:flutter/material.dart';
import 'package:testing_taipei/pages/booking_confirm_page.dart';
import 'package:testing_taipei/services/jsonreader.dart';

class BookingDetailsPage extends StatefulWidget {
  const BookingDetailsPage({super.key, this.hotel});
  final dynamic hotel;

  @override
  State<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends State<BookingDetailsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Booking"), automaticallyImplyLeading: true),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Text(
              widget.hotel["hotel_name"],
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    tabs: [
                      Tab(key: Key("guestRevies"), text: "Guest reviews"),
                      Tab(key: Key("roomSelection"), text: "Room Selection"),
                    ],
                  ),
                  Expanded(
                    child: FutureBuilder(
                      future: Jsonreader.readHotel(widget.hotel["hotel_id"]),
                      builder: (context, asyncSnapshot) {
                        if (asyncSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(child: CircularProgressIndicator());
                        }

                        if (asyncSnapshot.hasError) {
                          return Center(
                            child: Text("Error loading hotel details"),
                          );
                        }

                        final hotelDetails = asyncSnapshot.data;

                        return TabBarView(
                          children: [
                            _buildGuestReviewsTab(hotelDetails),
                            _buildRoomSelectionTab(hotelDetails),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestReviewsTab(dynamic hotelDetails) {
    final guestReviews = hotelDetails['guest_reviews'];
    final ratingsCategories = guestReviews['ratings_categories'] as List;
    final reviewsObjects = guestReviews['reviews_objects'] as List;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Text(widget.hotel["hotel_name"])),
          Text(
            "Ratings",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          ...ratingsCategories.map((rating) {
            final category = rating.keys.first;
            final score = rating.values.first;
            return _buildRatingItem(category, score);
          }).toList(),

          SizedBox(height: 32),

          Text(
            "Reviews",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Container(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: reviewsObjects.length,
              itemBuilder: (context, index) {
                final review = reviewsObjects[index];
                return _buildReviewCard(review);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingItem(String category, double score) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(category, style: TextStyle(fontSize: 16)),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: score / 10.0,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          ),
          SizedBox(width: 16),
          Text(
            score.toString(),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(dynamic review) {
    return Container(
      width: 280,
      margin: EdgeInsets.only(right: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    review['username'][0].toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review['username'],
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  Text(review['country']),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          Expanded(
            child: Text(
              review['review_text'],
              style: TextStyle(fontSize: 14),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomSelectionTab(dynamic hotelDetails) {
    final rooms = hotelDetails['rooms'] as List;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Text(widget.hotel["hotel_name"])),
          Text(
            "Rooms",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          ...rooms.map((room) => _buildRoomCard(room)).toList(),
        ],
      ),
    );
  }

  Widget _buildRoomCard(dynamic room) {
    final features = (room['room_features'] as List).join(', ');

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        key: room["room_type"] == "Great family Room" ? Key("tapRoom") : null,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  BookingConfirmPage(hotel: widget.hotel, hotelRoom: room),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              room['room_type'],
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              "Bed: ${room['room_bed_type']}",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              "Total number of guests: ${room['room_total_number_of_guests']}",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              features,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.euro, size: 18),
                Text(
                  "${room['room_price_for_one_night']}",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
