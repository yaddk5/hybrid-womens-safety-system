// lib/screens/map/view_map.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../utils/app_theme.dart';

class ViewMapScreen extends StatefulWidget {
  const ViewMapScreen({super.key});

  @override
  State<ViewMapScreen> createState() => _ViewMapScreenState();
}

class _ViewMapScreenState extends State<ViewMapScreen> {
  final _searchController = TextEditingController();
  final _mapController = MapController();
  String _activeFilter = 'All';

  static const List<Map<String, dynamic>> _markers = [
    {
      'name': 'Sami Abdulrahman Park',
      'type': 'safe',
      'rating': 4.5,
      'reports': 12,
      'description': 'Well-lit, family-friendly area',
      'lat': 36.1875,
      'lng': 44.0050,
    },
    {
      'name': 'Ankawa Market',
      'type': 'unsafe',
      'rating': 2.0,
      'reports': 8,
      'description': 'Harassment reported at night',
      'lat': 36.2200,
      'lng': 43.9950,
    },
    {
      'name': 'Italian Village Mall',
      'type': 'safe',
      'rating': 4.8,
      'reports': 24,
      'description': 'Security guards present, very safe',
      'lat': 36.1800,
      'lng': 43.9800,
    },
    {
      'name': 'Gulan Street',
      'type': 'unsafe',
      'rating': 2.5,
      'reports': 5,
      'description': 'Poor lighting on side streets',
      'lat': 36.1850,
      'lng': 44.0150,
    },
    {
      'name': 'Family Mall',
      'type': 'safe',
      'rating': 4.2,
      'reports': 18,
      'description': 'Busy, safe during daytime',
      'lat': 36.1920,
      'lng': 44.0200,
    },
    {
      'name': 'Old Bazaar Area',
      'type': 'unsafe',
      'rating': 1.8,
      'reports': 15,
      'description': 'Multiple incidents reported',
      'lat': 36.1912,
      'lng': 44.0091,
    },
  ];

  List<Map<String, dynamic>> get _filteredMarkers {
    final query = _searchController.text.toLowerCase();
    return _markers.where((m) {
      final matchesSearch = query.isEmpty ||
          (m['name'] as String).toLowerCase().contains(query);
      final matchesFilter = _activeFilter == 'All' ||
          (_activeFilter == 'Safe' && m['type'] == 'safe') ||
          (_activeFilter == 'Unsafe' && m['type'] == 'unsafe');
      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _showMarkerDetail(BuildContext context, Map<String, dynamic> marker) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: marker['type'] == 'safe'
                        ? AppColors.safe.withValues(alpha: 0.15)
                        : AppColors.sos.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    marker['type'] == 'safe'
                        ? Icons.shield_outlined
                        : Icons.warning_amber_outlined,
                    color: marker['type'] == 'safe'
                        ? AppColors.safe
                        : AppColors.sos,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(marker['name'],
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(marker['description'],
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text('${marker['rating']}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(width: 16),
                const Icon(Icons.report_outlined,
                    color: AppColors.textSecondary, size: 16),
                const SizedBox(width: 4),
                Text('${marker['reports']} reports',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showLegend(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Map Legend',
                style:
                TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            SizedBox(height: 16),
            _LegendRow(
                color: AppColors.safe,
                label: 'Safe Zone',
                desc: 'Rated 4–5 stars by community'),
            SizedBox(height: 10),
            _LegendRow(
                color: AppColors.sos,
                label: 'Unsafe Zone',
                desc: 'Rated 1–2 stars or incident reports'),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Safety Map'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.layers_outlined),
            onPressed: () => _showLegend(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search a place in Erbil…',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                  const BorderSide(color: AppColors.sos, width: 2),
                ),
                filled: true,
                fillColor: AppColors.white,
              ),
            ),
          ),

          // Filter chips
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: ['All', 'Safe', 'Unsafe'].map((filter) {
                final isActive = _activeFilter == filter;
                Color chipColor = AppColors.cardBox;
                if (filter == 'Safe') chipColor = AppColors.safe;
                if (filter == 'Unsafe') chipColor = AppColors.sos;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _activeFilter = filter),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: isActive ? chipColor : AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: isActive ? chipColor : AppColors.border),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? AppColors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Real map
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: LatLng(36.1901, 44.0091),
                    initialZoom: 13.0,
                    minZoom: 10,
                    maxZoom: 18,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.graduation_app',
                    ),

                    // Safe markers
                    MarkerLayer(
                      markers: _filteredMarkers
                          .where((m) => m['type'] == 'safe')
                          .map((m) => Marker(
                        point: LatLng(m['lat'], m['lng']),
                        width: 36,
                        height: 36,
                        child: GestureDetector(
                          onTap: () =>
                              _showMarkerDetail(context, m),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.safe,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.safe
                                      .withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                            child: const Icon(Icons.check,
                                color: Colors.white, size: 18),
                          ),
                        ),
                      ))
                          .toList(),
                    ),

                    // Unsafe markers
                    MarkerLayer(
                      markers: _filteredMarkers
                          .where((m) => m['type'] == 'unsafe')
                          .map((m) => Marker(
                        point: LatLng(m['lat'], m['lng']),
                        width: 36,
                        height: 36,
                        child: GestureDetector(
                          onTap: () =>
                              _showMarkerDetail(context, m),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.sos,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.sos
                                      .withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                            child: const Icon(
                                Icons.warning_rounded,
                                color: Colors.white,
                                size: 18),
                          ),
                        ),
                      ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Location list
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    children: [
                      const Text('Nearby Locations',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const Spacer(),
                      Text('${_filteredMarkers.length} found',
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding:
                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: _filteredMarkers.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (_, i) =>
                        _LocationListTile(marker: _filteredMarkers[i]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Legend Row ────────────────────────────────────────────────────────────────
class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String desc;

  const _LegendRow(
      {required this.color, required this.label, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
            Text(desc,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ],
    );
  }
}

// ── Location List Tile ────────────────────────────────────────────────────────
class _LocationListTile extends StatelessWidget {
  final Map<String, dynamic> marker;

  const _LocationListTile({required this.marker});

  @override
  Widget build(BuildContext context) {
    final isSafe = marker['type'] == 'safe';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: (isSafe ? AppColors.safe : AppColors.sos)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isSafe ? Icons.shield_outlined : Icons.warning_amber_outlined,
              color: isSafe ? AppColors.safe : AppColors.sos,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(marker['name'],
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text(marker['description'],
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 14),
                  const SizedBox(width: 2),
                  Text('${marker['rating']}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
              Text('${marker['reports']} reports',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textLight)),
            ],
          ),
        ],
      ),
    );
  }
}