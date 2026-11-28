import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/diary_entry.dart';

class LocationCard extends StatelessWidget {
  const LocationCard({
    super.key,
    required this.position,
    required this.loading,
  });

  final Position? position;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = position;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Row(
                children: [
                  SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                  SizedBox(width: 14),
                  Text('Getting GPS location…'),
                ],
              )
            : Column(
                children: [
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Latitude',
                    value: p == null ? '—' : p.latitude.toStringAsFixed(6),
                  ),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Longitude',
                    value: p == null ? '—' : p.longitude.toStringAsFixed(6),
                  ),
                  _InfoRow(
                    icon: Icons.gps_fixed,
                    label: 'Accuracy',
                    value: p == null
                        ? '—'
                        : '± ${p.accuracy.toStringAsFixed(1)} m',
                  ),
                  _InfoRow(
                    icon: Icons.terrain_outlined,
                    label: 'Altitude',
                    value: p == null
                        ? '—'
                        : '${p.altitude.toStringAsFixed(1)} m',
                  ),
                  _InfoRow(
                    icon: Icons.schedule,
                    label: 'Timestamp',
                    value: p == null
                        ? '—'
                        : formatTimestamp(p.timestamp.toLocal()),
                  ),
                ],
              ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
