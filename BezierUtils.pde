class BezierSegment {
  PVector p0, p1, p2, p3;

  BezierSegment(PVector p0, PVector p1, PVector p2, PVector p3) {
    this.p0 = p0.copy();
    this.p1 = p1.copy();
    this.p2 = p2.copy();
    this.p3 = p3.copy();
  }
}

PVector cubicPoint(PVector p0, PVector p1, PVector p2, PVector p3, float t) {
  float u = 1.0f - t;
  float b0 = u * u * u;
  float b1 = 3.0f * u * u * t;
  float b2 = 3.0f * u * t * t;
  float b3 = t * t * t;

  return new PVector(
    b0 * p0.x + b1 * p1.x + b2 * p2.x + b3 * p3.x,
    b0 * p0.y + b1 * p1.y + b2 * p2.y + b3 * p3.y,
    b0 * p0.z + b1 * p1.z + b2 * p2.z + b3 * p3.z
  );
}

PVector cubicTangent(PVector p0, PVector p1, PVector p2, PVector p3, float t) {
  float u = 1.0f - t;
  PVector tangent = new PVector(
    3.0f * u * u * (p1.x - p0.x) + 6.0f * u * t * (p2.x - p1.x) + 3.0f * t * t * (p3.x - p2.x),
    3.0f * u * u * (p1.y - p0.y) + 6.0f * u * t * (p2.y - p1.y) + 3.0f * t * t * (p3.y - p2.y),
    3.0f * u * u * (p1.z - p0.z) + 6.0f * u * t * (p2.z - p1.z) + 3.0f * t * t * (p3.z - p2.z)
  );

  if (tangent.magSq() < 0.000001f) {
    return new PVector(0, 0, 1);
  }
  tangent.normalize();
  return tangent;
}

float wrapProgress(float progress, int segmentCount) {
  float maxValue = (float)segmentCount;
  while (progress < 0) progress += maxValue;
  while (progress >= maxValue) progress -= maxValue;
  return progress;
}
