import 'dart:io';

import 'package:image/image.dart';

void main() {
  final file = File('assets/icons/Icon.png');
  if (!file.existsSync()) {
    stderr.writeln('Icon file not found: ${file.path}');
    exit(1);
  }
  final bytes = file.readAsBytesSync();
  final image = decodeImage(bytes);
  if (image == null) {
    stderr.writeln('Failed to decode image.');
    exit(1);
  }
  stdout.writeln('Image size: ${image.width} x ${image.height}');

  final bounds = findOpaqueBounds(image);
  if (bounds != null) {
    stdout.writeln(
        'Opaque bounds: ${bounds.left},${bounds.top} -> ${bounds.right},${bounds.bottom}');
    stdout.writeln('Opaque size: ${bounds.width} x ${bounds.height}');
    stdout.writeln(
        'Padding left: ${bounds.left}, top: ${bounds.top}, right: ${image.width - bounds.right - 1}, bottom: ${image.height - bounds.bottom - 1}');
    stdout.writeln(
        'Opaque ratio: ${(bounds.width * bounds.height) / (image.width * image.height)}');
  } else {
    stdout.writeln('No opaque pixels found.');
  }
}

Rectangle? findOpaqueBounds(Image image) {
  final width = image.width;
  final height = image.height;
  int? left, top, right, bottom;

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final pixel = image.getPixel(x, y);
      final a = getAlpha(pixel);
      if (a > 0) {
        left = left == null ? x : min(left, x);
        right = right == null ? x : max(right, x);
        top = top == null ? y : min(top, y);
        bottom = bottom == null ? y : max(bottom, y);
      }
    }
  }

  if (left == null || top == null || right == null || bottom == null) {
    return null;
  }
  return Rectangle(left, top, right - left + 1, bottom - top + 1);
}

class Rectangle {
  final int left;
  final int top;
  final int width;
  final int height;
  int get right => left + width - 1;
  int get bottom => top + height - 1;
  Rectangle(this.left, this.top, this.width, this.height);
  @override
  String toString() => 'Rectangle($left, $top, $width, $height)';
}

int min(int a, int b) => a < b ? a : b;
int max(int a, int b) => a > b ? a : b;

int getAlpha(dynamic pixel) {
  if (pixel is int) {
    return (pixel >> 24) & 0xFF;
  } else {
    return (pixel.a as int);
  }
}
