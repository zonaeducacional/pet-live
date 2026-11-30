import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

typedef Framing = ({double zoom, double x, double y});
typedef Crop = ({int x, int y, int size});
typedef PreparedPhoto = ({Uint8List bytes, int width, int height});

PreparedPhoto normalizePhoto(Uint8List bytes) {
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null || info.width * info.height > 32000000) {
    throw const FormatException('Unsupported image dimensions');
  }
  final decoded = decoder?.decodeFrame(0);
  if (decoded == null) throw const FormatException('Unsupported image');
  var photo = img.bakeOrientation(decoded);
  if (math.max(photo.width, photo.height) > 1024) {
    photo = img.copyResize(
      photo,
      width: photo.width >= photo.height ? 1024 : null,
      height: photo.width < photo.height ? 1024 : null,
      interpolation: img.Interpolation.average,
    );
  }
  return (
    bytes: img.encodePng(photo),
    width: photo.width,
    height: photo.height,
  );
}

Crop cropFor(int width, int height, Framing frame) {
  final size = math.max(1, (math.min(width, height) / frame.zoom).round());
  return (
    x: ((width - size) * frame.x).round(),
    y: ((height - size) * frame.y).round(),
    size: size,
  );
}

Uint8List drawPet(({PreparedPhoto photo, Framing frame}) input) {
  final source = img.decodePng(input.photo.bytes)!;
  final crop = cropFor(source.width, source.height, input.frame);
  final cut = img.copyCrop(
    source,
    x: crop.x,
    y: crop.y,
    width: crop.size,
    height: crop.size,
  );
  final image = img.copyResize(
    cut,
    width: 512,
    height: 512,
    interpolation: img.Interpolation.average,
  );
  final softened = img.gaussianBlur(img.Image.from(image), radius: 2);
  final result = img.Image(width: 512, height: 512, numChannels: 3);

  double luminance(img.Pixel p) => .299 * p.r + .587 * p.g + .114 * p.b;
  for (var y = 0; y < 512; y++) {
    for (var x = 0; x < 512; x++) {
      final px = image.getPixel(x, y);
      final soft = softened.getPixel(x, y);
      final dx =
          luminance(image.getPixel(math.min(x + 1, 511), y)) -
          luminance(image.getPixel(math.max(x - 1, 0), y));
      final dy =
          luminance(image.getPixel(x, math.min(y + 1, 511))) -
          luminance(image.getPixel(x, math.max(y - 1, 0)));
      final edge = ((dx.abs() + dy.abs() - 15) * .55).clamp(0, 53);
      final grain = (x * 73 ^ y * 179 ^ x * y * 37) % 7 - 3;
      int ink(num sharp, num smooth, int paper) {
        final color = sharp * .38 + smooth * .62;
        final opaque = (color / 22).round() * 22 - edge + grain;
        final alpha = px.aNormalized;
        return ((opaque * .93 + paper * .07) * alpha + paper * (1 - alpha))
            .round()
            .clamp(0, 255);
      }

      result.setPixelRgb(
        x,
        y,
        ink(px.r, soft.r, 251),
        ink(px.g, soft.g, 238),
        ink(px.b, soft.b, 218),
      );
    }
  }
  return img.encodePng(result);
}
