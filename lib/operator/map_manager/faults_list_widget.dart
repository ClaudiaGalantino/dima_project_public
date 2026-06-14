import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FaultsListWidget extends StatefulWidget {
  const FaultsListWidget({Key? key}) : super(key: key);

  @override
  _FaultsListWidgetState createState() => _FaultsListWidgetState();
}

class _FaultsListWidgetState extends State<FaultsListWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MapProvider>(context, listen: false).fetchCoordinates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final coordinatesModels =
        Provider.of<MapProvider>(context).coordinatesModels;

    if (coordinatesModels.isEmpty) {
      return const Center(child: Text("No coordinates found."));
    }

    return Expanded(
      child: ListView.builder(
        itemCount: coordinatesModels.length,
        itemBuilder: (context, index) {
          final coord = coordinatesModels[index];
          return Card(
            child: ListTile(
              title: Text(coord.city),
              subtitle: Text(
                  'Latitude: ${coord.latitude}, Longitude: ${coord.longitude}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Delete Coordinates"),
                      content: Text.rich(
                        TextSpan(
                          text:
                              "Are you sure you want to delete the coordinates for ",
                          children: [
                            TextSpan(
                              text: capitalizeFirst(coord.city),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: " ?",
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () {
                            Provider.of<MapProvider>(context, listen: false)
                                .removeCoordinates(coord.id);
                            Navigator.of(context).pop();
                          },
                          child: const Text("Delete"),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
