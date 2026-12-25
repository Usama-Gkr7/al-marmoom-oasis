import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:oasis_app/features/admin/data/photo_shrink.dart';
import 'package:oasis_core/oasis_core.dart';

void main() {
  test('a large phone photo becomes a small JPEG at most 1,400 px on its longest side', () {
    final big = img.Image(width: 4000, height: 3000)..clear(img.ColorRgb8(200, 120, 40));
    final png = Uint8List.fromList(img.encodePng(big));
    final small = shrinkPhoto(png);
    final out = img.decodeJpg(small.bytes)!;
    expect(small.fileName, 'photo.jpg');
    expect(out.width, 1400);
    expect(out.height, 1050);
    expect(small.bytes.length, lessThan(adminPhotoMaxBytes));
  });

  test('a small photo keeps its size', () {
    final photo = img.Image(width: 800, height: 600);
    final small = shrinkPhoto(Uint8List.fromList(img.encodeJpg(photo)));
    expect(img.decodeJpg(small.bytes)!.width, 800);
  });

  test('a file that is not an image is refused', () {
    expect(() => shrinkPhoto(Uint8List.fromList([1, 2, 3, 4])), throwsA(isA<ValidationFailure>()));
  });
}
