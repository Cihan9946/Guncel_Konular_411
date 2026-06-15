import 'package:vector_math/vector_math_64.dart';

/// İstasyondaki balıkların düzlem anchor'ına göre yerleşim ofsetleri (metre).
class ArFishPlacement {
  ArFishPlacement._();

  /// ARCore/ARKit sahnesinde model ölçeği (platform çarpanından sonra).
  static const double modelScale = 0.14;

  /// Balık indeksine göre anchor merkezinden ofset (x: sağ, y: yukarı, z: öne).
  static Vector3 offsetFor(int index, int total) {
    if (total <= 1) return Vector3.zero();
    const spacing = 0.2;
    final start = -(total - 1) * spacing / 2;
    return Vector3(start + index * spacing, 0.03, 0);
  }
}
