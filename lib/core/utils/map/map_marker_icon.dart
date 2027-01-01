import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../styles/app_colors.dart';

const double _size = 40.0;

/// Zeichnet ein rundes Symbol für eine Markierung auf der Karte.
Future<BitmapDescriptor> createMapMarkerIcon({
  required IconData icon,
  required Color color,
  required double devicePixelRatio,
}) async {
  const center = Offset(_size / 2.0, _size / 2.0);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(devicePixelRatio);
  canvas.drawCircle(
    center,
    _size / 2.0,
    Paint()..color = color.withValues(alpha: 0.3),
  );
  canvas.drawCircle(center, 16.0, Paint()..color = AppColors.background);
  canvas.drawCircle(center, 14.0, Paint()..color = color);

  final iconPainter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        fontSize: 20.0,
        color: AppColors.onAccent,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  iconPainter.paint(canvas, center - iconPainter.size.center(Offset.zero));
  iconPainter.dispose();

  final picture = recorder.endRecording();
  final pixelSize = (_size * devicePixelRatio).ceil();
  final image = await picture.toImage(pixelSize, pixelSize);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return BitmapDescriptor.bytes(
    bytes!.buffer.asUint8List(),
    width: _size,
    height: _size,
  );
}
