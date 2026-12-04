import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';

/// Opens the adjust dialog. Returns the cropped PNG bytes, or null if cancelled.
Future<Uint8List?> showImageAdjustDialog(
  BuildContext context,
  Uint8List imageBytes,
) {
  return showDialog<Uint8List>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ImageAdjustDialog(imageBytes: imageBytes),
  );
}

/// Writes the cropped PNG bytes to a temp file and returns it.
/// The register screen uploads a File, so the crop has to exist on disk.
Future<File> saveCroppedToTemp(Uint8List bytes) async {
  final file = File(
    '${Directory.systemTemp.path}/profile_${DateTime.now().millisecondsSinceEpoch}.png',
  );
  return file.writeAsBytes(bytes, flush: true);
}

class ImageAdjustDialog extends StatefulWidget {
  final Uint8List imageBytes;
  final int outputSize; // final cropped image size in px (square)
  final Color accent;

  const ImageAdjustDialog({
    super.key,
    required this.imageBytes,
    this.outputSize = 600,
    this.accent = AppColors.tealB // swap with your app's primary color
  });

  @override
  State<ImageAdjustDialog> createState() => _ImageAdjustDialogState();
}

class _ImageAdjustDialogState extends State<ImageAdjustDialog> {
  static const double _minZoom = 1.0;
  static const double _maxZoom = 4.0;

  ui.Image? _image;
  double _zoom = 1.0;
  Offset _offset = Offset.zero;

  double _cropSize = 260; // set by LayoutBuilder

  // gesture start values
  double _startZoom = 1.0;
  Offset _startOffset = Offset.zero;
  Offset _startFocal = Offset.zero;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    final codec = await ui.instantiateImageCodec(widget.imageBytes);
    final frame = await codec.getNextFrame();
    if (mounted) setState(() => _image = frame.image);
  }

  /// Scale that makes the image just cover the crop square at zoom = 1.
  double get _baseScale {
    final img = _image!;
    return _cropSize / (img.width < img.height ? img.width : img.height);
  }

  Offset _clamp(Offset o, double zoom) {
    final img = _image!;
    final s = _baseScale * zoom;
    final maxDx = ((img.width * s) - _cropSize) / 2;
    final maxDy = ((img.height * s) - _cropSize) / 2;
    return Offset(
      o.dx.clamp(-maxDx, maxDx).toDouble(),
      o.dy.clamp(-maxDy, maxDy).toDouble(),
    );
  }

  void _setZoom(double z) {
    final zoom = z.clamp(_minZoom, _maxZoom).toDouble();
    setState(() {
      _zoom = zoom;
      _offset = _clamp(_offset, zoom);
    });
  }




  Future<void> _crop() async {
    if (_image == null) return;
    setState(() => _saving = true);

    final img = _image!;
    final s = _baseScale * _zoom;

    // Crop square centre, in image pixel coordinates
    final center = Offset(img.width / 2, img.height / 2) - _offset / s;
    final side = _cropSize / s;
    final src = Rect.fromCenter(center: center, width: side, height: side);

    final out = widget.outputSize.toDouble();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(
      img,
      src,
      Rect.fromLTWH(0, 0, out, out),
      Paint()..filterQuality = FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final result = await picture.toImage(out.toInt(), out.toInt());
    final data = await result.toByteData(format: ui.ImageByteFormat.png);

    if (!mounted) return;
    Navigator.pop(context, data!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Adjust your profile photo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Drag the photo to move it. Pinch, scroll or use the slider to zoom.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: 16),
            _buildEditor(),
            const SizedBox(height: 12),
            _buildSlider(),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return LayoutBuilder(
      builder: (context, c) {
        _cropSize = (c.maxWidth * 0.75).clamp(180.0, 300.0);
        final height = _cropSize + 48;

        if (_image == null) {
          return Container(
            height: height,
            color: Colors.black,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(color: Colors.white),
          );
        }

        return Listener(
          // mouse wheel zoom (web / desktop)
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) {
              _setZoom(_zoom - e.scrollDelta.dy / 400);
            }
          },
          child: GestureDetector(
            onScaleStart: (d) {
              _startZoom = _zoom;
              _startOffset = _offset;
              _startFocal = d.focalPoint;
            },
            onScaleUpdate: (d) {
              final zoom =
                  (_startZoom * d.scale).clamp(_minZoom, _maxZoom).toDouble();
              setState(() {
                _zoom = zoom;
                _offset =
                    _clamp(_startOffset + (d.focalPoint - _startFocal), zoom);
              });
            },
            child: ClipRect(
              child: CustomPaint(
                size: Size(c.maxWidth, height),
                painter: _CropPainter(
                  image: _image!,
                  scale: _baseScale * _zoom,
                  offset: _offset,
                  cropSize: _cropSize,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _roundBtn(Icons.remove, () => _setZoom(_zoom - 0.2)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: widget.accent,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: widget.accent,
                trackHeight: 6,
              ),
              child: Slider(
                min: _minZoom,
                max: _maxZoom,
                value: _zoom,
                onChanged: _image == null ? null : _setZoom,
              ),
            ),
          ),
          _roundBtn(Icons.add, () => _setZoom(_zoom + 0.2)),
        ],
      ),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(110, 46),
              foregroundColor: Colors.black87,
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: (_saving || _image == null) ? null : _crop,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 46),
              backgroundColor: widget.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6)),
            ),
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Use photo'),
          ),
        ],
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  final ui.Image image;
  final double scale;
  final Offset offset;
  final double cropSize;

  _CropPainter({
    required this.image,
    required this.scale,
    required this.offset,
    required this.cropSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);

    final center = size.center(Offset.zero);

    // image
    final dst = Rect.fromCenter(
      center: center + offset,
      width: image.width * scale,
      height: image.height * scale,
    );
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      dst,
      Paint()..filterQuality = FilterQuality.high,
    );

    // dim outside the crop frame
    final cropRect = Rect.fromCenter(
        center: center, width: cropSize, height: cropSize);
    final overlay = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRect(cropRect),
    );
    canvas.drawPath(overlay, Paint()..color = Colors.black54);

    // frame border
    canvas.drawRect(
      cropRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _CropPainter old) =>
      old.scale != scale ||
      old.offset != offset ||
      old.image != image ||
      old.cropSize != cropSize;
}