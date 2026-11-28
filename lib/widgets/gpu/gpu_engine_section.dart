import 'package:flutter/material.dart';

import '../../core/theme/gpu_theme.dart';
import '../../core/utils/gpu_formatters.dart';
import '../../controllers/gpu_controller.dart';
import 'gpu_common.dart';

class GpuEngineSection extends StatelessWidget {
  final GpuController controller;

  const GpuEngineSection({super.key, required this.controller});

  Widget _engineRow(String title, dynamic rawValue, IconData icon) {
    final value = GpuFormatters.number(rawValue);
    final available = value >= 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: GpuTheme.primary, size: 17),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: GpuTheme.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                GpuFormatters.percentage(value),
                style: const TextStyle(
                  color: GpuTheme.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GpuProgressBar(value: value, color: GpuTheme.primary),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gpu = controller.gpu;

    return GpuPanel(
      child: Column(
        children: [
          _engineRow('3D Engine', gpu['threeD'], Icons.view_in_ar_rounded),
          _engineRow('Copy Engine', gpu['copy'], Icons.copy_rounded),
          _engineRow(
            'Video Decode',
            gpu['videoDecode'],
            Icons.play_circle_outline_rounded,
          ),
          _engineRow(
            'Video Encode',
            gpu['videoEncode'],
            Icons.movie_creation_outlined,
          ),
          _engineRow('Compute', gpu['compute'], Icons.calculate_outlined),
        ],
      ),
    );
  }
}
