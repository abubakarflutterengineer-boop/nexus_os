import 'package:flutter/material.dart';

import '../../core/theme/gpu_theme.dart';
import 'gpu_common.dart';

class GpuStatusBanner extends StatelessWidget {
  final bool detected;
  final bool loading;
  final bool refreshing;
  final String? error;

  const GpuStatusBanner({
    super.key,
    required this.detected,
    required this.loading,
    required this.refreshing,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: GpuTheme.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: GpuTheme.border),
          ),
          child: Row(
            children: [
              Icon(
                detected
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                color: detected ? GpuTheme.primary : GpuTheme.bronze,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  detected
                      ? 'Graphics adapter detected'
                      : loading
                      ? 'Detecting graphics adapter...'
                      : 'No supported graphics adapter detected',
                  style: const TextStyle(
                    color: GpuTheme.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (refreshing)
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: GpuTheme.primary,
                  ),
                ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          GpuPanel(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: GpuTheme.danger,
                  size: 17,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'GPU monitoring error: $error',
                    style: const TextStyle(
                      color: GpuTheme.danger,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
