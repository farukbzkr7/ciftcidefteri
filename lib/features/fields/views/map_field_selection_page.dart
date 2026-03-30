import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapFieldSelectionPage extends StatefulWidget {
  final List<Map<String, double>> initialCoordinates;

  const MapFieldSelectionPage({
    super.key,
    this.initialCoordinates = const [],
  });

  @override
  State<MapFieldSelectionPage> createState() => _MapFieldSelectionPageState();
}

class _MapFieldSelectionPageState extends State<MapFieldSelectionPage> {
  GoogleMapController? _mapController;
  MapType _currentMapType = MapType.satellite;
  List<LatLng> _points = [];
  Set<Marker> _markers = {};
  Set<Polygon> _polygons = {};
  static const LatLng _initialPosition = LatLng(39.9334, 32.8597); // Ankara

  @override
  void initState() {
    super.initState();
    // Başlangıç koordinatlarını yükle
    if (widget.initialCoordinates.isNotEmpty) {
      _points = widget.initialCoordinates
          .map((coord) => LatLng(coord['lat']!, coord['lng']!))
          .toList();
      _updateMarkersAndPolygon();
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    debugPrint('Google Maps controller oluşturuldu');
    
    // Harita tile'larının yüklenmesi için kısa bir gecikme
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _mapController != null) {
        debugPrint('Harita başlatıldı');
        
        // Eğer noktalar varsa, kamerayı onlara göre ayarla
        if (_points.isNotEmpty) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(_points.first, 15),
          );
        } else {
          _mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(_initialPosition, 15),
          );
        }
      }
    });
  }

  void _onMapTap(LatLng position) {
    setState(() {
      _points.add(position);
      _updateMarkersAndPolygon();
    });
  }

  void _updateMarkersAndPolygon() {
    _markers.clear();
    _polygons.clear();

    // Marker'ları ekle
    for (int i = 0; i < _points.length; i++) {
      _markers.add(
        Marker(
          markerId: MarkerId('point_$i'),
          position: _points[i],
          infoWindow: InfoWindow(title: 'Nokta ${i + 1}'),
        ),
      );
    }

    // En az 3 nokta varsa polygon oluştur
    if (_points.length >= 3) {
      _polygons.add(
        Polygon(
          polygonId: const PolygonId('field_polygon'),
          points: _points,
          strokeColor: Colors.green,
          strokeWidth: 3,
          fillColor: Colors.green.withOpacity(0.2),
        ),
      );
    }
  }

  void _clearSelection() {
    setState(() {
      _points.clear();
      _markers.clear();
      _polygons.clear();
    });
  }

  void _removeLastPoint() {
    if (_points.isNotEmpty) {
      setState(() {
        _points.removeLast();
        _updateMarkersAndPolygon();
      });
    }
  }

  void _confirmSelection() {
    if (_points.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('En az 3 nokta seçmelisiniz'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Koordinatları Map formatına çevir
    final coordinates = _points
        .map((point) => {'lat': point.latitude, 'lng': point.longitude})
        .toList();

    Navigator.pop(context, coordinates);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Tarla Konumu Seç',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: Icon(_currentMapType == MapType.satellite 
                ? Icons.map 
                : Icons.satellite),
            onPressed: () {
              setState(() {
                _currentMapType = _currentMapType == MapType.satellite
                    ? MapType.normal
                    : MapType.satellite;
              });
            },
            tooltip: 'Harita tipini değiştir',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _points.isNotEmpty ? _points.first : _initialPosition,
              zoom: 15,
            ),
            mapType: _currentMapType,
            onMapCreated: _onMapCreated,
            onTap: _onMapTap,
            markers: _markers,
            polygons: _polygons,
            zoomControlsEnabled: true,
            compassEnabled: true,
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
            myLocationEnabled: false,
            liteModeEnabled: false,
          ),
          // Alt bilgi paneli
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Haritaya tıklayarak nokta ekleyin (En az 3 nokta)',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Seçilen nokta sayısı: ${_points.length}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: _points.length >= 3 ? Colors.green : Colors.orange,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (_points.isNotEmpty)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: ElevatedButton.icon(
                                onPressed: _removeLastPoint,
                                icon: const Icon(Icons.undo, size: 20),
                                label: const Text('Geri Al'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                ),
                              ),
                            ),
                          ),
                        if (_points.isNotEmpty)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              child: ElevatedButton.icon(
                                onPressed: _clearSelection,
                                icon: const Icon(Icons.clear, size: 20),
                                label: const Text('Temizle'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: 8.w),
                            child: ElevatedButton.icon(
                              onPressed: _points.length >= 3 ? _confirmSelection : null,
                              icon: const Icon(Icons.check, size: 20),
                              label: const Text('Onayla'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _points.length >= 3
                                    ? Colors.green
                                    : Colors.grey,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.grey,
                                disabledForegroundColor: Colors.white70,
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
