import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pet_virtual/imaging.dart';

void main() {
  test('The framing stays in bounds at both extremes', () {
    expect(cropFor(1200, 600, (zoom: 1, x: .5, y: .5)), (
      x: 300,
      y: 0,
      size: 600,
    ));
    expect(cropFor(600, 1200, (zoom: 3, x: 1, y: 1)), (
      x: 400,
      y: 1000,
      size: 200,
    ));
  });

  test('Invalid images are rejected', () {
    expect(
      () => normalizePhoto(Uint8List.fromList([0, 1, 2])),
      throwsFormatException,
    );
  });

  test('The illustration uses the selected part of the photo', () {
    final photo = img.Image(width: 100, height: 50);
    img.fillRect(
      photo,
      x1: 0,
      y1: 0,
      x2: 49,
      y2: 49,
      color: img.ColorRgb8(230, 42, 26),
    );
    img.fillRect(
      photo,
      x1: 50,
      y1: 0,
      x2: 99,
      y2: 49,
      color: img.ColorRgb8(20, 78, 230),
    );
    final normalized = normalizePhoto(img.encodePng(photo));
    final png = drawPet((photo: normalized, frame: (zoom: 1, x: 1, y: .5)));
    final art = img.decodePng(png)!;
    expect((art.width, art.height), (512, 512));
    final center = art.getPixel(255, 255);
    expect(center.b, greaterThan(center.r + 100));
  });
}
