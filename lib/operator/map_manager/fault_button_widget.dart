import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:flutter/material.dart';

class FaultButtonWidget extends StatelessWidget {
  final TextEditingController searchController;
  final MapProvider mapProvider;

  const FaultButtonWidget({
    Key? key,
    required this.searchController,
    required this.mapProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return ElevatedButton(
      onPressed: () {
        if (searchController.text.isNotEmpty) {
          if (mapProvider.doesCityExist(searchController.text)) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text("City already exists"),
                content: Text.rich(
                  TextSpan(
                    text: "The city ",
                    children: [
                      TextSpan(
                        text:
                            mapProvider.capitalizeFirst(searchController.text),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: " already exists in the system.",
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text("Ok"),
                  ),
                ],
              ),
            );
            return;
          } else if (mapProvider.isCityInList(searchController.text)) {
            mapProvider.getCoordinatesFromCity(searchController.text);
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text("Coordinates succefully added"),
                content: Text.rich(
                  TextSpan(
                    text: "Coordinates for ",
                    children: [
                      TextSpan(
                        text:
                            mapProvider.capitalizeFirst(searchController.text),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: " have been successfully added.",
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text("Ok"),
                  ),
                ],
              ),
            );
          } else {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text("City not found"),
                content: Text("Please enter only Italian cities name."),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text("Ok"),
                  ),
                ],
              ),
            );
          }
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        foregroundColor: theme.colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.add),
          SizedBox(width: 8),
          Text("Add new fault"),
        ],
      ),
    );
  }
}
