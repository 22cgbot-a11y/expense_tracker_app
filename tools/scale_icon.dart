#!/usr/bin/env dart

/// Scale up icon content to fill more of the canvas
library scale_icon;

import 'dart:io';
import 'package:image/image.dart';

void main() {
  const sourcePath = 'assets/icons/Icon.png';
  final file = File(sourcePath);
  if (!file.existsSync()) {
    stderr.writeln('Icon file not found: $sourcePath');
    exit(1);
  }

  final image = decodeImage(file.readAsBytesSync());
  if (image == null) {
    stderr.writeln('Failed to decode image.');
    exit(1);
  }

  stdout.writeln('Original: ${image.width}x${image.height}');

  // Find opaque bounds
  final bounds = findOpaqueBounds(image);
  if (bounds == null) {
    stderr.writeln('No opaque content found.');
    exit(1);
  }

  stdout.writeln(
      'Opaque: ${bounds.width}x${bounds.height} at (${bounds.left},${bounds.top})');

  // Crop transparent padding
  final cropped =
      copyCrop(image, bounds.left, bounds.top, bounds.width, bounds.height);

  // Scale to 90% of 1024 while maintaining aspect
  const targetSize = 922; // 90% of 1024
  final scale = targetSize / max(cropped.width, cropped.height);
  final scaledW = (cropped.width * scale).toInt();
  final scaledH = (cropped.height * scale).toInt();

  final scaled = copyResize(cropped, width: scaledW, height: scaledH);

  // Center on 1024x1024 canvas
  final canvas = Image(1024, 1024);
  final x = (1024 - scaledW) ~/ 2;
  final y = (1024 - scaledH) ~/ 2;

  drawImage(canvas, scaled, dstX: x, dstY: y);

  file.writeAsBytesSync(encodePng(canvas));
  stdout.writeln(
      '✓ Saved to $sourcePath (scaled to ${(scale * 100).toStringAsFixed(0)}%)');
}

class Rect {
  int left, top, width, height;
  Rect(this.left, this.top, this.width, this.height);
  int get right => left + width - 1;
  int get bottom => top + height - 1;
}

Rect? findOpaqueBounds(Image img) {
  int? l, t, r, b;
  for (int y = 0; y < img.height; y++) {
    for (int x = 0; x < img.width; x++) {
      final p = img.getPixel(x, y);
      final a = (p >> 24) & 0xFF;
      if (a > 0) {
        l = l == null ? x : (x < l ? x : l);
        r = r == null ? x : (x > r ? x : r);
        t = t == null ? y : (y < t ? y : t);
        b = b == null ? y : (y > b ? y : b);
      }
    }
  }
  if (l == null || t == null || r == null || b == null) return null;
  return Rect(l, t, r - l + 1, b - t + 1);
}

int max(int a, int b) => a > b ? a : b;
