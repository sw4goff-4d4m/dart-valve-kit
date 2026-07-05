import 'dart:typed_data';
import 'dxt_decompress.dart';

enum VTFImageFormat {
  imageFormatNone(-1),
  imageFormatRGBA8888(0),
  imageFormatABGR8888(1),
  imageFormatRGB888(2),
  imageFormatBGR888(3),
  imageFormatRGB565(4),
  imageFormatI8(5),
  imageFormatIA88(6),
  imageFormatP8(7),
  imageFormatA8(8),
  imageFormatRGB888Bluescreen(9),
  imageFormatBGR888Bluescreen(10),
  imageFormatARGB8888(11),
  imageFormatBGRA8888(12),
  imageFormatDXT1(13),
  imageFormatDXT3(14),
  imageFormatDXT5(15),
  imageFormatBGRX8888(16),
  imageFormatBGR565(17),
  imageFormatBGRX5551(18),
  imageFormatBGRA4444(19),
  imageFormatDXT1OneBitAlpha(20),
  imageFormatBGRA5551(21),
  imageFormatUV88(22),
  imageFormatUVWQ8888(23),
  imageFormatRGBA16161616F(24),
  imageFormatRGBA16161616(25),
  imageFormatUVLX8888(26),
  imageFormatR32F(27),
  imageFormatRGB323232F(28),
  imageFormatRGBA32323232F(29);

  final int value;
  const VTFImageFormat(this.value);

  static VTFImageFormat fromValue(int value) {
    return VTFImageFormat.values.firstWhere(
      (f) => f.value == value,
      orElse: () => VTFImageFormat.imageFormatNone,
    );
  }
}

class VTFImageFormatInfo {
  final VTFImageFormat format;
  final int bitsPerPixel;
  final int bytesPerPixel;
  final int redBitsPerPixel;
  final int greenBitsPerPixel;
  final int blueBitsPerPixel;
  final int alphaBitsPerPixel;
  final int redIndex;
  final int greenIndex;
  final int blueIndex;
  final int alphaIndex;
  final bool isCompressed;
  final bool isSupported;

  VTFImageFormatInfo({
    required this.format,
    required this.bitsPerPixel,
    required this.bytesPerPixel,
    required this.redBitsPerPixel,
    required this.greenBitsPerPixel,
    required this.blueBitsPerPixel,
    required this.alphaBitsPerPixel,
    required this.redIndex,
    required this.greenIndex,
    required this.blueIndex,
    required this.alphaIndex,
    required this.isCompressed,
    required this.isSupported,
  });

  static VTFImageFormatInfo fromFormat(VTFImageFormat format) {
    return _imageFormats[format]!;
  }

  int getSize(int width, int height) {
    if (isCompressed) {
      int blocksX = (width + 3) ~/ 4;
      int blocksY = (height + 3) ~/ 4;

      if (blocksX < 1) blocksX = 1;
      if (blocksY < 1) blocksY = 1;

      int bytesPerBlock;
      if (format == VTFImageFormat.imageFormatDXT1 ||
          format == VTFImageFormat.imageFormatDXT1OneBitAlpha) {
        bytesPerBlock = 8;
      } else {
        bytesPerBlock = 16;
      }

      return blocksX * blocksY * bytesPerBlock;
    }
    return width * height * bytesPerPixel;
  }

  Uint8List convertToBgra32(Uint8List data, int width, int height) {
    final buffer = Uint8List(width * height * 4);

    if (format == VTFImageFormat.imageFormatNone) return buffer;

    if (format == VTFImageFormat.imageFormatBGRA8888) {
      buffer.setAll(0, data);
      return buffer;
    }

    if (isCompressed) {
      switch (format) {
        case VTFImageFormat.imageFormatDXT1:
        case VTFImageFormat.imageFormatDXT1OneBitAlpha:
          DXTDecompress.decompressDXT1(buffer, data, width, height);
          break;
        case VTFImageFormat.imageFormatDXT3:
          DXTDecompress.decompressDXT3(buffer, data, width, height);
          break;
        case VTFImageFormat.imageFormatDXT5:
          DXTDecompress.decompressDXT5(buffer, data, width, height);
          break;
        default:
          throw Exception('Unsupported format: $format');
      }
    } else {
      for (int i = 0, j = 0; i < data.length; i += bytesPerPixel, j += 4) {
        buffer[j + 0] = blueIndex >= 0 ? data[i + blueIndex] : 0;
        buffer[j + 1] = greenIndex >= 0 ? data[i + greenIndex] : 0;
        buffer[j + 2] = redIndex >= 0 ? data[i + redIndex] : 0;
        buffer[j + 3] = alphaIndex >= 0 ? data[i + alphaIndex] : 255;
      }
    }

    return buffer;
  }

  static final Map<VTFImageFormat, VTFImageFormatInfo> _imageFormats = {
    VTFImageFormat.imageFormatNone: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatNone,
      bitsPerPixel: 0,
      bytesPerPixel: 0,
      redBitsPerPixel: 0,
      greenBitsPerPixel: 0,
      blueBitsPerPixel: 0,
      alphaBitsPerPixel: 0,
      redIndex: -1,
      greenIndex: -1,
      blueIndex: -1,
      alphaIndex: -1,
      isCompressed: false,
      isSupported: false,
    ),
    VTFImageFormat.imageFormatRGBA8888: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatRGBA8888,
      bitsPerPixel: 32,
      bytesPerPixel: 4,
      redBitsPerPixel: 8,
      greenBitsPerPixel: 8,
      blueBitsPerPixel: 8,
      alphaBitsPerPixel: 8,
      redIndex: 0,
      greenIndex: 1,
      blueIndex: 2,
      alphaIndex: 3,
      isCompressed: false,
      isSupported: true,
    ),
    VTFImageFormat.imageFormatBGRA8888: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatBGRA8888,
      bitsPerPixel: 32,
      bytesPerPixel: 4,
      redBitsPerPixel: 8,
      greenBitsPerPixel: 8,
      blueBitsPerPixel: 8,
      alphaBitsPerPixel: 8,
      redIndex: 2,
      greenIndex: 1,
      blueIndex: 0,
      alphaIndex: 3,
      isCompressed: false,
      isSupported: true,
    ),
    VTFImageFormat.imageFormatRGB888: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatRGB888,
      bitsPerPixel: 24,
      bytesPerPixel: 3,
      redBitsPerPixel: 8,
      greenBitsPerPixel: 8,
      blueBitsPerPixel: 8,
      alphaBitsPerPixel: 0,
      redIndex: 0,
      greenIndex: 1,
      blueIndex: 2,
      alphaIndex: -1,
      isCompressed: false,
      isSupported: true,
    ),
    VTFImageFormat.imageFormatDXT1: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatDXT1,
      bitsPerPixel: 4,
      bytesPerPixel: 0,
      redBitsPerPixel: 0,
      greenBitsPerPixel: 0,
      blueBitsPerPixel: 0,
      alphaBitsPerPixel: 0,
      redIndex: -1,
      greenIndex: -1,
      blueIndex: -1,
      alphaIndex: -1,
      isCompressed: true,
      isSupported: true,
    ),
    VTFImageFormat.imageFormatDXT3: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatDXT3,
      bitsPerPixel: 8,
      bytesPerPixel: 0,
      redBitsPerPixel: 0,
      greenBitsPerPixel: 0,
      blueBitsPerPixel: 0,
      alphaBitsPerPixel: 8,
      redIndex: -1,
      greenIndex: -1,
      blueIndex: -1,
      alphaIndex: -1,
      isCompressed: true,
      isSupported: true,
    ),
    VTFImageFormat.imageFormatDXT5: VTFImageFormatInfo(
      format: VTFImageFormat.imageFormatDXT5,
      bitsPerPixel: 8,
      bytesPerPixel: 0,
      redBitsPerPixel: 0,
      greenBitsPerPixel: 0,
      blueBitsPerPixel: 0,
      alphaBitsPerPixel: 8,
      redIndex: -1,
      greenIndex: -1,
      blueIndex: -1,
      alphaIndex: -1,
      isCompressed: true,
      isSupported: true,
    ),
  };
}
