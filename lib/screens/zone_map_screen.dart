import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as flutter_map;
import 'package:latlong2/latlong.dart' as latlong;
import 'package:provider/provider.dart';
import 'package:gmda_hr/ui/ui.dart';
import 'package:gmda_hr/controllers/controllers.dart';

class ZoneMapScreen extends StatelessWidget {
  const ZoneMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ZoneController(context)..fetchZones(),
      child: const _ZoneMapScreenContent(),
    );
  }
}

class _ZoneMapScreenContent extends StatefulWidget {
  const _ZoneMapScreenContent();

  @override
  State<_ZoneMapScreenContent> createState() => _ZoneMapScreenContentState();
}

class _ZoneMapScreenContentState extends State<_ZoneMapScreenContent> {
  final flutter_map.MapController _mapController = flutter_map.MapController();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ZoneController>();
    final colorScheme = Theme.of(context).colorScheme;

    // Dynamically center the map when current location is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.currentLocation != null) {
        _mapController.move(
            latlong.LatLng(controller.currentLocation!.latitude,
                controller.currentLocation!.longitude),
            19 // Maintain the original zoom level
            );
      }
    });

    return ApiHandleUiWidget(
      apiCallStatus: controller.apiStatus,
      successWidget: Scaffold(
        appBar: AppBar(
          title: const Text('Zone Map'),
          centerTitle: true,
          backgroundColor: colorScheme.primaryContainer,
        ),
        body: Stack(
          children: [
            flutter_map.FlutterMap(
              mapController: _mapController,
              options: const flutter_map.MapOptions(
                initialCenter: latlong.LatLng(26.184189, 91.769204),
                initialZoom: 19,
                minZoom: 15,
                maxZoom: 30,
              ),
              children: [
                flutter_map.TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.asseb.hrms'
                ),
                const flutter_map.RichAttributionWidget(
                  attributions: [
                    flutter_map.TextSourceAttribution(
                      'OpenStreetMap contributors',
                    ),
                  ],
                ),
                flutter_map.PolygonLayer(
                  polygons: controller.zones
                      .map((zone) => flutter_map.Polygon(
                            points: zone.coordinates
                                .map((coord) =>
                                    latlong.LatLng(coord.lat, coord.lng))
                                .toList(),
                            color: colorScheme.primary.withOpacity(0.2), // withValues(alpha: 0.2),
                            borderColor: colorScheme.primary,
                            borderStrokeWidth: 2,
                          ))
                      .toList(),
                ),
                if (controller.currentLocation != null)
                  flutter_map.MarkerLayer(
                    markers: [
                      flutter_map.Marker(
                        point: latlong.LatLng(
                          controller.currentLocation!.latitude,
                          controller.currentLocation!.longitude,
                        ),
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on,
                            color: colorScheme.primary,
                            size: 30,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (controller.currentLocation == null)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Fetching your location...',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            if (controller.currentZone == null &&
                controller.noZoneRequired != "yes")
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.currentLocation == null
                            ? 'Fetching your location...'
                            : 'Distance to Closest Zone: ${controller.distanceToClosestZone?.toStringAsFixed(2) ?? 'Calculating...'} km',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            if ((controller.currentZone != null ||
                    controller.noZoneRequired == "yes") &&
                controller.currentLocation != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on,
                          color: colorScheme.primary,
                          size: 40,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.noZoneRequired == "yes"
                              ? 'Current Location: ${controller.currentLocationName ?? 'Unknown'}'
                              : 'Current Zone: ${controller.currentZone!.name}',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                        // if (controller.noZoneRequired == "no" &&
                        //     controller.distanceToClosestZone != null)
                        //   Padding(
                        //     padding: const EdgeInsets.only(top: 8.0),
                        //     child: Text(
                        //       'Distance to Closest Zone: ${controller.distanceToClosestZone?.toStringAsFixed(2)} km',
                        //       style: Theme.of(context).textTheme.bodyMedium,
                        //       textAlign: TextAlign.center,
                        //     ),
                        //   ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () async {
                            final result =
                                await controller.submitAttendance(context);
                            // if (result.success) {
                            //   showCustomSnackBar(context, result.message, true);
                            // } else {
                            //   showCustomSnackBar(
                            //       context, result.message, false);
                            // }
                            if (result.success) {
                                  showCustomSnackBar(context, result.message, true);
                                } else {
                                  showCustomSnackBar(context, result.message, false);
                                }
                          },
                          child: const Text('Submit Attendance'),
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
}
