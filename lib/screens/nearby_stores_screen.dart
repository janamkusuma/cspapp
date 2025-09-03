import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';


class NearbyStoresScreen extends StatefulWidget {
  @override
  _NearbyStoresScreenState createState() => _NearbyStoresScreenState();
}

class _NearbyStoresScreenState extends State<NearbyStoresScreen> {
  GoogleMapController? mapController;

  final List<Map<String, dynamic>> stores = [
    {

      "name": "EcoMart",
      "address": "123 Green Street",
      "lat": 17.385044,
      "lng": 78.486671,
    },
    {
      "name": "Nature's Basket",
      "address": "456 Eco Avenue",
      "lat": 17.387140,
      "lng": 78.491684,
    },
    {
      "name": "Planet Store",
      "address": "789 Reuse Road",
      "lat": 17.389200,
      "lng": 78.482600,
    },
  ];

  final LatLng _center = const LatLng(17.385044, 78.486671);

  Set<Marker> _createMarkers() {
    return stores.map((store) {
      return Marker(
        markerId: MarkerId(store["name"]),
        position: LatLng(store["lat"], store["lng"]),
        infoWindow: InfoWindow(
          title: store["name"],
          snippet: store["address"],
        ),
      );
    }).toSet();
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }
  Future<void> _openMaps(double lat, double lng) async {
    // Try opening Google Maps in the external app/browser
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');

    // launchUrl returns bool — true if it launched successfully
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    // Fallback to geo: scheme (opens native maps apps) if needed
    if (!ok) {
      final geo = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
      await launchUrl(geo, mode: LaunchMode.externalApplication);
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Nearby Stores"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // Google Map
          Container(
            height: 250,
            margin: EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(blurRadius: 4, color: Colors.black26)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(
                  target: _center,
                  zoom: 14.0,
                ),
                markers: _createMarkers(),
                zoomControlsEnabled: false, // optional: hide +/- buttons
              ),
            ),
          ),


          // Store List
          Expanded(
            child: ListView.builder(
              itemCount: stores.length,
              itemBuilder: (context, index) {
                final store = stores[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: Icon(Icons.store, color: Colors.green),
                    title: Text(store["name"]),
                    subtitle: Text(store["address"]),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      _openMaps(store["lat"], store["lng"]);
                    },

                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
