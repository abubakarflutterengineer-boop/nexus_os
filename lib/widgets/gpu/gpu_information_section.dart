import 'package:flutter/material.dart';

import '../../core/theme/gpu_theme.dart';
import '../../controllers/gpu_controller.dart';
import 'gpu_common.dart';

class GpuInformationSection extends StatelessWidget {
  final GpuController controller;

  const GpuInformationSection({super.key, required this.controller});

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: GpuTheme.muted, fontSize: 11),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: GpuTheme.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gpu = controller.gpu;

    final name = gpu['name']?.toString() ?? 'N/A';
    final manufacturer = gpu['manufacturer']?.toString() ?? 'N/A';
    final vendorId = gpu['vendorId']?.toString() ?? 'N/A';
    final deviceId = gpu['deviceId']?.toString() ?? 'N/A';

    return GpuPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.developer_board_rounded,
                color: GpuTheme.primary,
                size: 25,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GpuTheme.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      manufacturer,
                      style: const TextStyle(
                        color: GpuTheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: GpuTheme.border, height: 1),
          const SizedBox(height: 16),
          _infoRow(
            'Adapter status',
            controller.gpuAvailable ? 'Detected' : 'Not detected',
          ),
          _infoRow('Vendor ID', vendorId),
          _infoRow('Device ID', deviceId),
          _infoRow(
            'Utilization counters',
            controller.utilizationAvailable ? 'Available' : 'Unavailable',
          ),
          _infoRow(
            'Memory counters',
            controller.memoryAvailable ? 'Available' : 'Unavailable',
          ),
        ],
      ),
    );
  }
}
