import 'dart:async';
import 'package:dima_project/generic/custom_appbar.dart';
import 'package:dima_project/models/coordinates_model.dart';
import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:dima_project/operator/map_manager/fault_button_widget.dart';
import 'package:dima_project/operator/map_manager/faults_list_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:dima_project/util/italian_cities.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MapManagement extends StatefulWidget {
  @override
  _MapManagementState createState() => _MapManagementState();
}

class _MapManagementState extends State<MapManagement> {
  SearchController searchController = SearchController();
  Timer? _debounce;
  late CoordinatesModel faults;

  String searchQuery = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MapProvider>(context, listen: false).fetchCoordinates();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    final screenSizeProvider = Provider.of<ScreenSizeProvider>(context);

    return Consumer<MapProvider>(
      builder: (context, mapProvider, child) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'Map Management',
          ),
          body: screenSizeProvider.width > 1200
              ? Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              Container(
                                  width: screenSizeProvider.width * 0.4,
                                  height: screenSizeProvider.height * 0.73,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: theme.colorScheme.primary,
                                        width: 2.0),
                                    borderRadius: BorderRadius.circular(10.0),
                                    color:
                                        theme.colorScheme.primary.withAlpha(51),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10.0),
                                    child: FaultMap(
                                      damage: mapProvider.coordinates,
                                    ),
                                  )),
                            ],
                          ),
                        ),
                        const SizedBox(width: 30),
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _buildSearchCity(theme),
                              const SizedBox(height: 20),
                              // Button to manually trigger the search
                              FaultButtonWidget(
                                  searchController: searchController,
                                  mapProvider: mapProvider),
                              const SizedBox(height: 30),

                              FaultsListWidget(),

                              // Show a loading indicator while fetching coordinates
                              if (mapProvider.isLoading)
                                CircularProgressIndicator(),
                              if (!mapProvider.isLoading &&
                                  mapProvider.coordinates.isEmpty)
                                Text('No coordinates found.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: _buildSearchCity(theme),
                    ),
                    const SizedBox(height: 20),

                    // Button to manually trigger the search
                    FaultButtonWidget(
                        searchController: searchController,
                        mapProvider: mapProvider),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FaultMapWidget(
                              isOperator: true,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.map),
                          SizedBox(width: 8),
                          Text("Service status map"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    FaultsListWidget(),

                    // Show a loading indicator while fetching coordinates
                    if (mapProvider.isLoading) CircularProgressIndicator(),
                    if (!mapProvider.isLoading &&
                        mapProvider.coordinates.isEmpty)
                      Text('No coordinates found.'),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSearchCity(ThemeData theme) {
    return SearchAnchor(
        viewConstraints: BoxConstraints(
          maxHeight: 350,
        ),
        isFullScreen: false,
        builder: (BuildContext context, SearchController controller) {
          searchController = controller;
          return SearchBar(
            controller: controller,
            padding: const WidgetStatePropertyAll<EdgeInsets>(
              EdgeInsets.symmetric(horizontal: 16.0),
            ),
            onTap: () {
              controller.openView();
            },
            onChanged: (_) {
              controller.openView();
            },
            leading: const Icon(Icons.search),
          );
        },
        suggestionsBuilder:
            (BuildContext context, SearchController controller) {
          searchController = controller;
          if (searchController.text.isNotEmpty) {
            return italian_cities
                .where((city) => city
                    .toLowerCase()
                    .contains(searchController.text.toLowerCase()))
                .map((city) {
              return ListTile(
                title: Text(
                  city,
                ),
                onTap: () {
                  searchController.text = city;
                  searchController.closeView(city);
                },
              );
            }).toList();
          }
          return const <ListTile>[];
        });
  }
}
