// Run with: dart generate_icon.dart
// Generates a simple app icon PNG for Muzica

import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

void main() async {
  // Create a 1024x1024 PNG programmatically
  // We'll create a simple gradient circle with a music note

  final size = 1024;
  final pixels = Uint8List(size * size * 4); // RGBA

  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      final index = (y * size + x) * 4;

      // Background gradient (purple to dark purple)
      final normX = x / size;
      final normY = y / size;
      final gradT = normX * 0.3 + normY * 0.7;

      final r = (0x7C + (0x5B - 0x7C) * gradT).toInt().clamp(0, 255);
      final g = (0x3A + (0x21 - 0x3A) * gradT).toInt().clamp(0, 255);
      final b = (0xED + (0xB6 - 0xED) * gradT).toInt().clamp(0, 255);

      // Rounded corners
      final cx = x - size / 2;
      final cy = y - size / 2;
      final cornerRadius = size * 0.22;
      final dx = (cx.abs() - (size / 2 - cornerRadius)).clamp(0, double.infinity);
      final dy = (cy.abs() - (size / 2 - cornerRadius)).clamp(0, double.infinity);
      final distFromCorner = sqrt(dx * dx + dy * dy);

      if (distFromCorner > cornerRadius) {
        pixels[index] = 0;
        pixels[index + 1] = 0;
        pixels[index + 2] = 0;
        pixels[index + 3] = 0;
        continue;
      }

      pixels[index] = r;
      pixels[index + 1] = g;
      pixels[index + 2] = b;
      pixels[index + 3] = 255;

      // Music note path (simplified)
      _drawMusicNote(pixels, x, y, size);
    }
  }

  // Write raw RGBA - then convert to proper PNG
  // For simplicity, write a basic BMP-like format
  // The user should replace with an actual icon
  final file = File('assets/icon/app_icon_raw.rgba');
  await file.parent.create(recursive: true);
  await file.writeAsBytes(pixels);

  print('Raw icon written. Convert to PNG using image editors.');
  print('Or create assets/icon/app_icon.png with a 1024x1024 icon manually.');
}

void _drawMusicNote(Uint8List pixels, int x, int y, int size) {
  // Draw a simplified music note in white
  final cx = size * 0.5;
  final cy = size * 0.48;
  final noteSize = size * 0.28;

  // Note head (filled circle)
  final headX = cx - noteSize * 0.15;
  final headY = cy + noteSize * 0.35;
  final headR = noteSize * 0.18;

  final dx1 = x - headX;
  final dy1 = y - headY;
  if (dx1 * dx1 / (headR * 1.3 * headR * 1.3) + dy1 * dy1 / (headR * headR) < 1) {
    final idx = (y * size + x) * 4;
    pixels[idx] = 255;
    pixels[idx + 1] = 255;
    pixels[idx + 2] = 255;
    pixels[idx + 3] = 255;
    return;
  }

  // Note stem
  final stemX = cx + noteSize * 0.03;
  final stemTop = cy - noteSize * 0.35;
  final stemBottom = headY;
  final stemW = noteSize * 0.05;

  if (x >= stemX - stemW && x <= stemX + stemW &&
      y >= stemTop && y <= stemBottom) {
    final idx = (y * size + x) * 4;
    pixels[idx] = 255;
    pixels[idx + 1] = 255;
    pixels[idx + 2] = 255;
    pixels[idx + 3] = 255;
    return;
  }

  // Note flag
  final flagStartX = stemX;
  final flagStartY = cy - noteSize * 0.35;
  final flagEndX = stemX + noteSize * 0.3;
  final flagEndY = cy - noteSize * 0.05;
  final flagW = noteSize * 0.05;

  final t = ((x - flagStartX) / (flagEndX - flagStartX)).clamp(0.0, 1.0);
  final expectedY = flagStartY + t * (flagEndY - flagStartY);

  if (x >= flagStartX && x <= flagEndX &&
      (y - expectedY).abs() <= flagW) {
    final idx = (y * size + x) * 4;
    pixels[idx] = 255;
    pixels[idx + 1] = 255;
    pixels[idx + 2] = 255;
    pixels[idx + 3] = 255;
  }
}
