import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';

class ImageProcessor {
  /// Processes image bytes into a high-contrast black & white stencil bytes.
  static Future<Uint8List> processImageBytes({
    required Uint8List inputBytes,
    required double threshold, // 0.0 to 1.0 (maps to 0-255)
    required bool invert,
    required bool smooth,
  }) async {
    final codec = await ui.instantiateImageCodec(inputBytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;

    final width = image.width;
    final height = image.height;

    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    
    // Draw original image onto canvas
    canvas.drawImage(image, Offset.zero, Paint());
    final picture = pictureRecorder.endRecording();
    final imgWithPaint = await picture.toImage(width, height);
    final byteData = await imgWithPaint.toByteData(format: ui.ImageByteFormat.rawRgba);
    
    if (byteData == null) return inputBytes;

    final buffer = byteData.buffer.asUint8List();
    final int threshValue = (threshold * 255).toInt();

    for (int i = 0; i < buffer.length; i += 4) {
      int r = buffer[i];
      int g = buffer[i + 1];
      int b = buffer[i + 2];
      int a = buffer[i + 3];

      if (a < 50) {
        // Transparent becomes white background
        buffer[i] = 255;
        buffer[i + 1] = 255;
        buffer[i + 2] = 255;
        buffer[i + 3] = 255;
        continue;
      }

      // Grayscale using luminance formula
      int gray = (0.299 * r + 0.587 * g + 0.114 * b).toInt();

      int finalVal = gray >= threshValue ? 255 : 0;
      if (invert) {
        finalVal = 255 - finalVal;
      }

      buffer[i] = finalVal;
      buffer[i + 1] = finalVal;
      buffer[i + 2] = finalVal;
      buffer[i + 3] = 255;
    }

    final descriptor = ui.ImageDescriptor.raw(
      await ui.ImmutableBuffer.fromUint8List(buffer),
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );

    final nextCodec = await descriptor.instantiateCodec(targetWidth: width, targetHeight: height);
    final nextFrame = await nextCodec.getNextFrame();
    final processedImage = nextFrame.image;

    final pngByteData = await processedImage.toByteData(format: ui.ImageByteFormat.png);
    return pngByteData!.buffer.asUint8List();
  }

  /// Generates an image from a decorative text or geometric pattern for scroll saw
  static Future<Uint8List> generatePatternCanvas({
    required String text,
    required String shapeType, // 'text', 'islamic_star', 'geometric_frame', 'floral_arabesque'
    required int width,
    required int height,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));
    
    // Background White
    final bgPaint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), bgPaint);

    // Ink Black for lines
    final strokePaint = Paint()
      ..color = const Color(0xFF000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = const Color(0xFF000000)
      ..style = PaintingStyle.fill;

    double cx = width / 2;
    double cy = height / 2;

    if (shapeType == 'text' || text.isNotEmpty) {
      // Draw decorative frame
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(40, 40, width - 80.0, height - 80.0),
          const Radius.circular(24),
        ),
        strokePaint,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(56, 56, width - 112.0, height - 112.0),
          const Radius.circular(16),
        ),
        strokePaint..strokeWidth = 3.0,
      );

      // Draw Text
      final textSpan = TextSpan(
        text: text.isEmpty ? 'ورشة الأركت' : text,
        style: const TextStyle(
          color: Color(0xFF000000),
          fontSize: 42,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
      );
      textPainter.layout(maxWidth: width - 160.0);
      textPainter.paint(
        canvas,
        Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
      );
    } else if (shapeType == 'islamic_star') {
      // Draw 8-point Islamic Star / Geometry
      double radius = width * 0.35;
      Path starPath = Path();
      for (int i = 0; i < 8; i++) {
        double angle = (i * 3.14159 / 4);
        double x = cx + radius * (i.isEven ? 1.0 : 0.6) * cosAngle(angle);
        double y = cy + radius * (i.isEven ? 1.0 : 0.6) * sinAngle(angle);
        if (i == 0) {
          starPath.moveTo(x, y);
        } else {
          starPath.lineTo(x, y);
        }
      }
      starPath.close();
      canvas.drawPath(starPath, strokePaint..strokeWidth = 8.0);

      // Outer circle
      canvas.drawCircle(Offset(cx, cy), radius * 1.1, strokePaint..strokeWidth = 4.0);
      canvas.drawCircle(Offset(cx, cy), radius * 0.4, fillPaint);
    } else {
      // Geometric Arabesque frame
      canvas.drawRect(Rect.fromLTWH(60, 60, width - 120.0, height - 120.0), strokePaint..strokeWidth = 6.0);
      canvas.drawRect(Rect.fromLTWH(80, 80, width - 160.0, height - 160.0), strokePaint..strokeWidth = 3.0);
      
      // Corners
      canvas.drawCircle(const Offset(60, 60), 25, fillPaint);
      canvas.drawCircle(Offset(width - 60.0, 60), 25, fillPaint);
      canvas.drawCircle(Offset(60, height - 60.0), 25, fillPaint);
      canvas.drawCircle(Offset(width - 60.0, height - 60.0), 25, fillPaint);
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(width, height);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static double cosAngle(double rad) => _cos(rad);
  static double sinAngle(double rad) => _sin(rad);

  static double _cos(double rad) {
    // simple approximation or dart math
    return 1.0 - (rad * rad) / 2.0 + (rad * rad * rad * rad) / 24.0;
  }

  static double _sin(double rad) {
    return rad - (rad * rad * rad) / 6.0 + (rad * rad * rad * rad * rad) / 120.0;
  }
}
