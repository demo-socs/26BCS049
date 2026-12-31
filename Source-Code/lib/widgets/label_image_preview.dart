import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Displays an uploaded or captured pet food label image with interactive crop
/// controls, retake/remove actions, processing progress, and success confirmation.
class LabelImagePreview extends StatefulWidget {
  const LabelImagePreview({
    super.key,
    required this.imageBytes,
    required this.fileName,
    required this.isProcessing,
    required this.processingStatus,
    required this.uploadedSuccessfully,
    required this.onRetakeCamera,
    required this.onPickGallery,
    required this.onRemove,
  });

  final Uint8List imageBytes;
  final String fileName;
  final bool isProcessing;
  final String processingStatus;
  final bool uploadedSuccessfully;
  final VoidCallback onRetakeCamera;
  final VoidCallback onPickGallery;
  final VoidCallback onRemove;

  @override
  State<LabelImagePreview> createState() => _LabelImagePreviewState();
}

class _LabelImagePreviewState extends State<LabelImagePreview> {
  bool _isCropping = false;
  RangeValues _xRange = const RangeValues(0.0, 1.0);
  RangeValues _yRange = const RangeValues(0.0, 1.0);

  void _resetCrop() {
    setState(() {
      _xRange = const RangeValues(0.0, 1.0);
      _yRange = const RangeValues(0.0, 1.0);
    });
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cropWidthFactor = (_xRange.end - _xRange.start).clamp(0.2, 1.0);
    final cropHeightFactor = (_yRange.end - _yRange.start).clamp(0.2, 1.0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Processing status bar
          if (widget.isProcessing) ...[
            const LinearProgressIndicator(minHeight: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.processingStatus,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (widget.uploadedSuccessfully) ...[
            Container(
              color: AppTheme.safeColor.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.safeColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Uploaded successfully • ${widget.fileName} '
                      '(${_formatSize(widget.imageBytes.length)})',
                      style: const TextStyle(
                        color: AppTheme.safeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Image preview with optional crop overlay
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: colors.surfaceContainerHighest,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_isCropping)
                        Image.memory(
                          widget.imageBytes,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Center(
                            child: Text('Image preview unavailable'),
                          ),
                        )
                      else
                        ClipRect(
                          child: Align(
                            alignment: Alignment(
                              _xRange.start * 2 - 1 + cropWidthFactor,
                              _yRange.start * 2 - 1 + cropHeightFactor,
                            ),
                            widthFactor: cropWidthFactor,
                            heightFactor: cropHeightFactor,
                            child: Image.memory(
                              widget.imageBytes,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Center(
                                child: Text('Image preview unavailable'),
                              ),
                            ),
                          ),
                        ),
                      if (_isCropping)
                        Positioned(
                          left: constraints.maxWidth * _xRange.start,
                          top: constraints.maxHeight * _yRange.start,
                          width: constraints.maxWidth * cropWidthFactor,
                          height: constraints.maxHeight * cropHeightFactor,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppTheme.warmAccent,
                                width: 3,
                              ),
                              color: AppTheme.warmAccent.withValues(alpha: 0.12),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Crop controls
          if (_isCropping)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Adjust crop area around the ingredient panel',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text('Horizontal', style: Theme.of(context).textTheme.labelSmall),
                  RangeSlider(
                    values: _xRange,
                    min: 0,
                    max: 1,
                    onChanged: (values) {
                      if (values.end - values.start >= 0.2) {
                        setState(() => _xRange = values);
                      }
                    },
                  ),
                  Text('Vertical', style: Theme.of(context).textTheme.labelSmall),
                  RangeSlider(
                    values: _yRange,
                    min: 0,
                    max: 1,
                    onChanged: (values) {
                      if (values.end - values.start >= 0.2) {
                        setState(() => _yRange = values);
                      }
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _resetCrop,
                        child: const Text('Reset'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: () => setState(() => _isCropping = false),
                        icon: const Icon(Icons.check),
                        label: const Text('Apply crop'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Action bar: Crop, Retake, Gallery, Remove
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setState(() => _isCropping = !_isCropping),
                  icon: Icon(_isCropping ? Icons.close : Icons.crop),
                  label: Text(_isCropping ? 'Done' : 'Crop'),
                ),
                OutlinedButton.icon(
                  onPressed: widget.isProcessing ? null : widget.onRetakeCamera,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Retake'),
                ),
                OutlinedButton.icon(
                  onPressed: widget.isProcessing ? null : widget.onPickGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.toxicColor,
                  ),
                  onPressed: widget.isProcessing ? null : widget.onRemove,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
