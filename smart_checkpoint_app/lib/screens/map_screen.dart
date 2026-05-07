import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/app_user.dart';
import '../models/checkpoint.dart';
import '../services/auth_service.dart';
import '../services/checkpoint_service.dart';
import '../widgets/checkpoint_bottom_sheet.dart';
import 'login_screen.dart';

/// Main map screen displaying all checkpoints as color-coded markers
class MapScreen extends StatefulWidget {
  final AppUser user;

  const MapScreen({super.key, required this.user});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final CheckpointService _cpService = CheckpointService();
  final AuthService _authService = AuthService();
  GoogleMapController? _mapController;

  // Default map center: West Bank / Ramallah area
  static const CameraPosition _initialPos = CameraPosition(
    target: LatLng(31.9038, 35.2034),
    zoom: 9.5,
  );

  /// Returns a colored marker icon based on entrance status
  BitmapDescriptor _markerIcon(Checkpoint cp) {
    switch (cp.entranceStatus) {
      case CheckpointStatus.open:
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen);
      case CheckpointStatus.closed:
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed);
      case CheckpointStatus.crowded:
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueYellow);
    }
  }

  /// Long-press on map: admin can place a new checkpoint
  void _onLongPress(LatLng pos) {
    if (!widget.user.isAdmin) return;
    _showAddDialog(pos);
  }

  /// Dialog to name and confirm a new checkpoint at [pos]
  void _showAddDialog(LatLng pos) {
    final TextEditingController nameCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Add Checkpoint'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pin_drop,
                        size: 16, color: Colors.blue),
                    const SizedBox(width: 6),
                    Text(
                      '${pos.latitude.toStringAsFixed(5)},  '
                      '${pos.longitude.toStringAsFixed(5)}',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.blue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Checkpoint Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await _cpService.addCheckpoint(Checkpoint(
                id: '',
                name: nameCtrl.text.trim(),
                lat: pos.latitude,
                lng: pos.longitude,
                entranceStatus: CheckpointStatus.open,
                exitStatus: CheckpointStatus.open,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A237E),
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  /// Opens the bottom sheet for a tapped checkpoint marker
  void _showSheet(Checkpoint cp) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CheckpointBottomSheet(
        checkpoint: cp,
        isAdmin: widget.user.isAdmin,
        service: _cpService,
      ),
    );
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  /// Shows the legend explaining marker colors
  void _showLegend() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Map Legend'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _legendRow('🟢', 'Green marker', 'Entrance is Open'),
            _legendRow('🟡', 'Yellow marker', 'Entrance is Crowded'),
            _legendRow('🔴', 'Red marker', 'Entrance is Closed'),
            const Divider(height: 20),
            const Text(
              'Tap any marker to view details and update status.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _legendRow(String emoji, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── AppBar ─────────────────────────────────────────────────────────
      appBar: AppBar(
        title: const Text(
          'Smart Checkpoint',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Legend button
          IconButton(
            onPressed: _showLegend,
            icon: const Icon(Icons.info_outline),
            tooltip: 'Legend',
          ),
          // Role badge + sign out
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.user.isAdmin
                        ? Colors.amber
                        : Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.user.isAdmin ? '⭐ Admin' : '👤 User',
                    style: TextStyle(
                      color: widget.user.isAdmin
                          ? Colors.black
                          : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout),
                  tooltip: 'Sign Out',
                ),
              ],
            ),
          ),
        ],
      ),

      // ── Map Body ───────────────────────────────────────────────────────
      body: StreamBuilder<List<Checkpoint>>(
        stream: _cpService.checkpointsStream(),
        builder: (ctx, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final checkpoints = snapshot.data ?? [];

          // Build markers from checkpoints
          final Set<Marker> markers = checkpoints.map((cp) {
            return Marker(
              markerId: MarkerId(cp.id),
              position: LatLng(cp.lat, cp.lng),
              icon: _markerIcon(cp),
              infoWindow: InfoWindow(
                title: cp.name,
                snippet:
                    'Entrance: ${cp.entranceStatus.emoji}  |  Exit: ${cp.exitStatus.emoji}',
              ),
              onTap: () => _showSheet(cp),
            );
          }).toSet();

          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: _initialPos,
                onMapCreated: (controller) => _mapController = controller,
                markers: markers,
                onLongPress:
                    widget.user.isAdmin ? _onLongPress : null,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
                mapToolbarEnabled: false,
              ),

              // Admin hint banner
              if (widget.user.isAdmin)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A237E).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.touch_app,
                            color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Long-press on the map to add a checkpoint',
                            style: TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Checkpoint count badge
              Positioned(
                bottom: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on,
                          size: 16, color: Color(0xFF1A237E)),
                      const SizedBox(width: 4),
                      Text(
                        '${checkpoints.length} checkpoint${checkpoints.length != 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),

      // ── FAB (Admin only) ───────────────────────────────────────────────
      floatingActionButton: widget.user.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(_initialPos.target),
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Add Checkpoint'),
              backgroundColor: const Color(0xFF1A237E),
              foregroundColor: Colors.white,
            )
          : null,
    );
  }
}
