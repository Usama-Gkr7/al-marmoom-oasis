import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:oasis_core/oasis_core.dart';

/// The largest file an admin can pick; it is shrunk before upload, so phone photos are fine.
const photoPickMaxBytes = 25 * 1024 * 1024;

/// The longest side of an uploaded dish photo: sharp on a tablet, a fraction of a phone photo's size.
const photoMaxSide = 1400;

/// Shrinks a picked photo for the menu: turned upright, at most [photoMaxSide] on its longest side,
/// saved as a JPEG. A phone photo of several MB becomes a few hundred KB, so guests' menus load fast.
/// Throws a [ValidationFailure] when the file is not an image.
({Uint8List bytes, String fileName}) shrinkPhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const ValidationFailure('This file is not a photo. Use a JPEG, PNG or WebP.');
  var photo = img.bakeOrientation(decoded);
  final longest = photo.width > photo.height ? photo.width : photo.height;
  if (longest > photoMaxSide) {
    photo = photo.width >= photo.height
        ? img.copyResize(photo, width: photoMaxSide, interpolation: img.Interpolation.average)
        : img.copyResize(photo, height: photoMaxSide, interpolation: img.Interpolation.average);
  }
  // JPEG has no transparency: put PNG cut-outs on white, as the menu shows them on white cards.
  if (photo.hasAlpha) {
    final flat = img.Image(width: photo.width, height: photo.height)..clear(img.ColorRgb8(255, 255, 255));
    photo = img.compositeImage(flat, photo);
  }
  return (bytes: img.encodeJpg(photo, quality: 82), fileName: 'photo.jpg');
}
