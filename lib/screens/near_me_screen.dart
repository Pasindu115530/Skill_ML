import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:skill_finder/components/custom_button.dart';
import 'package:skill_finder/utils/categories.dart';
import 'package:skill_finder/utils/custom_colors.dart';
import 'package:skill_finder/models/service_provider_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:skill_finder/screens/profile_screen.dart';
import 'package:skill_finder/components/custom_bottom_nav_bar.dart';

class NearMeScreen extends StatefulWidget {
  const NearMeScreen({super.key});

  @override
  State<NearMeScreen> createState() => _NearMeScreenState();
}

class _NearMeScreenState extends State<NearMeScreen> {
  String? selectedCategory;
  Position? currentPosition;
  List<Map<String, dynamic>> searchResults = [];
  bool isLoading = false;

  // Change this to your backend URL. 
  // For Android Emulator, use 10.0.2.2. For iOS/Web/Physical Device, use your computer's IP.
  final String backendUrl = "https://skill-ml-1.onrender.com/recommend"; 

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled.')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied.')),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions are permanently denied.')),
        );
      }
      return;
    }

    setState(() => isLoading = true);
    try {
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        currentPosition = position;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  Future<void> _findNearMe() async {
    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category first.')),
      );
      return;
    }

    if (currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please get your live location first.')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "latitude": currentPosition!.latitude,
          "longitude": currentPosition!.longitude,
          "category": selectedCategory,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          searchResults = List<Map<String, dynamic>>.from(data['results']);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error from backend: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to connect to backend: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Find Skilled Professionals Near You', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) Navigator.pop(context); // Home
          // Add other navigation logic as needed
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Choose Category",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: Categories.categories.length,
                itemBuilder: (context, index) {
                  final cat = Categories.categories[index];
                  final isSelected = selectedCategory == cat.type;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat.type),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isSelected ? CustomColors.primaryColor : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: isSelected ? CustomColors.primaryColor : Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Text(
                          cat.type,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: _getCurrentLocation,
                    buttonColor: Colors.grey.shade200,
                    text: currentPosition == null ? "Get Live Location" : "Location Updated",
                    textSize: 14,
                  ),
                ),
                if (currentPosition != null) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.check_circle, color: Colors.green),
                ]
              ],
            ),
            if (currentPosition != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  "Lat: ${currentPosition!.latitude.toStringAsFixed(4)}, Lng: ${currentPosition!.longitude.toStringAsFixed(4)}",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
            const SizedBox(height: 20),
            CustomButton(
              onTap: _findNearMe,
              buttonColor: CustomColors.primaryColor,
              text: "Find Professionals Near Me",
              textSize: 16,
            ),
            const SizedBox(height: 30),
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (searchResults.isNotEmpty) ...[
              const Text(
                "Top Recommendations",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final result = searchResults[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(15),
                      leading: CircleAvatar(
                        radius: 30,
                        backgroundColor: CustomColors.primaryColor.withOpacity(0.1),
                        child: Text(
                          result['name'][0],
                          style: TextStyle(color: CustomColors.primaryColor, fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ),
                      title: Text(
                        result['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result['category']),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 14, color: Colors.redAccent),
                              Text(" ${result['distance_km'].toStringAsFixed(2)} km away", style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          Text(result['score'].toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      onTap: () async {
                        // Fetch full provider details from Firestore using the ID
                        final doc = await FirebaseFirestore.instance
                            .collection('Providers_data')
                            .doc(result['id'].toString())
                            .get();
                        
                        if (doc.exists && mounted) {
                          final provider = ServiceProviderModel.fromMap(doc.id, doc.data()!);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ProfileScreen(provider: provider)),
                          );
                        } else if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Provider details not found in database.')),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ] else if (searchResults.isEmpty && !isLoading)
              Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
                    const SizedBox(height: 10),
                    Text("No results yet. Try searching!", style: TextStyle(color: Colors.grey.shade400)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
