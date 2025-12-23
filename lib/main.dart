import 'package:flutter/material.dart';
import 'package:testing_taipei/pages/booking_details_page.dart';
import 'package:testing_taipei/pages/my_bookings_page.dart';
import 'package:testing_taipei/services/jsonreader.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List hotels;
  List originalList = [];
  List filteredHotels = [];
  final TextEditingController searchController = TextEditingController();
  bool showFilter = false;
  double filteredRating = 0;
  double filteredDistance = 10.0;
  bool isDataLoaded = false;

  @override
  void initState() {
    super.initState();
    searchController.addListener(_onSearchChanged);
    _loadHotels();
  }

  void _loadHotels() async {
    try {
      final data = await Jsonreader.readHotels();
      setState(() {
        originalList = data;
        hotels = data;
        filteredHotels = data;
        isDataLoaded = true;
      });
    } catch (e) {
      print('Error loading hotels: $e');
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _applyFilters();
  }

  void _applyFilters() {
    if (!isDataLoaded || originalList.isEmpty) return;

    String searchText = searchController.text.toLowerCase();

    setState(() {
      filteredHotels = originalList.where((hotel) {
        bool matchesSearch =
            searchText.isEmpty ||
            hotel["hotel_name"].toString().toLowerCase().contains(searchText);

        bool matchesRating =
            !showFilter || hotel["hotel_rating"] >= filteredRating;

        bool matchesDistance =
            !showFilter || hotel["hotel_to_ski_distance"] <= filteredDistance;

        return matchesSearch && matchesRating && matchesDistance;
      }).toList();
    });

    print(filteredHotels.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("The Alps' Hotel🇫🇷"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MyBookingsPage(bookings: []),
                ),
              );
            },
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: SearchBar(
                    controller: searchController,
                    hintText: "Search a hotel name",
                    textInputAction: TextInputAction.search,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      showFilter = !showFilter;
                    });
                  },
                  icon: Icon(
                    showFilter ? Icons.filter_list_off : Icons.filter_list,
                  ),
                ),
              ],
            ),
          ),
          if (showFilter)
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        "Rating: ",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ...List.generate(5, (index) => _buildRatingStar(index)),
                      const SizedBox(width: 10),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        "Distance: ",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: filteredDistance,
                          min: 0.1,
                          max: 10.0,
                          divisions: 99,
                          label: filteredDistance.toStringAsFixed(1),
                          onChanged: (value) {
                            setState(() {
                              filteredDistance = value;
                            });
                            _applyFilters();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: !isDataLoaded
                ? const Center(child: CircularProgressIndicator())
                : filteredHotels.isEmpty
                ? const Center(child: Text("No hotels found"))
                : ListView.builder(
                    itemCount: filteredHotels.length,
                    itemBuilder: (context, index) {
                      final hotel = filteredHotels[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.asset(
                              "assets/${hotel["hotel_cover_image"]}",
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.hotel),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            hotel["hotel_name"].toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    hotel["hotel_rating"].toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  ..._buildHotelRatingStars(
                                    hotel["hotel_rating"].toDouble(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${hotel["hotel_to_ski_distance"]}km from Alps' ski lift",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            onPressed:
                                (hotel["hotel_id"] == 1000 ||
                                    hotel["hotel_id"] == 1008)
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            BookingDetailsPage(hotel: hotel),
                                      ),
                                    );
                                  }
                                : null,
                            child: const Text("Book"),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStar(int starIndex) {
    return InkWell(
      onTap: () {
        setState(() {
          double newRating = (starIndex + 1).toDouble();
          if (filteredRating == newRating) {
            filteredRating = newRating - 0.5;
          } else if (filteredRating == newRating - 0.5) {
            filteredRating = 0;
          } else {
            filteredRating = newRating;
          }
        });
        _applyFilters();
      },
      child: Icon(
        _getStarIcon(starIndex),
        size: 32,
        color: _getStarColor(starIndex),
      ),
    );
  }

  IconData _getStarIcon(int starIndex) {
    double starValue = starIndex + 1;
    if (filteredRating >= starValue) {
      return Icons.star;
    } else if (filteredRating >= starValue - 0.5) {
      return Icons.star_half;
    } else {
      return Icons.star_border;
    }
  }

  Color _getStarColor(int starIndex) {
    double starValue = starIndex + 1;
    if (filteredRating >= starValue - 0.5) {
      return Colors.amber;
    } else {
      return Colors.grey;
    }
  }

  List<Widget> _buildHotelRatingStars(double rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      IconData iconData;
      Color color;

      if (rating >= i + 1) {
        iconData = Icons.star;
        color = Colors.amber;
      } else if (rating >= i + 0.5) {
        iconData = Icons.star_half;
        color = Colors.amber;
      } else {
        iconData = Icons.star_border;
        color = Colors.grey;
      }

      stars.add(Icon(iconData, size: 16, color: color));
    }
    return stars;
  }
}
