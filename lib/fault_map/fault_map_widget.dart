import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:provider/provider.dart';

class FaultMapWidget extends StatefulWidget {
  final bool isOperator;
  FaultMapWidget({super.key, required this.isOperator});

  @override
  _FaultMapWidgetState createState() => _FaultMapWidgetState();
}

class _FaultMapWidgetState extends State<FaultMapWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MapProvider>(context, listen: false).fetchCoordinates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coordinatesProvider = Provider.of<MapProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('')),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 16.0),
              decoration: BoxDecoration(
                border:
                    Border.all(color: theme.colorScheme.primary, width: 2.0),
                borderRadius: BorderRadius.circular(9.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9.0),
                child: FaultMap(damage: coordinatesProvider.coordinates),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22.0),
            child: Consumer<MapProvider>(
              builder: (context, mapProvider, child) {
                bool isOperator = widget.isOperator;
                if (!isOperator) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NewTicketWidget(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0F9BB7),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        "No flag? Ask for help!",
                        style: TextStyle(
                          fontSize: 16,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  );
                }
                return SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FaultMap extends StatelessWidget {
  final List<LatLng> damage;

  const FaultMap({super.key, required this.damage});

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(42.0, 12.5),
        initialZoom: 5.0,
        minZoom: 3.0, // Imposta un limite minimo
        maxZoom: 18.0, // Imposta un limite massimo
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          tileProvider: CancellableNetworkTileProvider(),
        ),
        MarkerLayer(
          markers: damage
              .map((damage) => Marker(
                    point: damage,
                    width: 30,
                    height: 30,
                    child:
                        Icon(Icons.location_pin, color: Colors.red, size: 40),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
