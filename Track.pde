class TrackSample {
  PVector center;
  PVector tangent;
  PVector side;
  float progress;
  float distance;

  TrackSample(PVector center, PVector tangent, PVector side, float progress, float distance) {
    this.center = center;
    this.tangent = tangent;
    this.side = side;
    this.progress = progress;
    this.distance = distance;
  }
}

class Track {
  PApplet app;
  AssetManager assets;

  ArrayList<PVector> anchors = new ArrayList<PVector>();
  ArrayList<BezierSegment> segments = new ArrayList<BezierSegment>();
  ArrayList<TrackSample> samples = new ArrayList<TrackSample>();

  PShape roadShape;
  PShape curbShape;
  PShape markingShape;

  float roadWidth = 140;
  float curbWidth = 16;
  int samplesPerSegment = 56;
  float totalLength = 0;
  float groundY = 42;

  Track(PApplet app, AssetManager assets) {
    this.app = app;
    this.assets = assets;
  }

  void buildDefaultTrack() {
    anchors.clear();
    // Flat, longer and more interesting circuit without self-overlap.
    anchors.add(new PVector(-1600, 0, -120));
    anchors.add(new PVector(-1400, 0, 520));
    anchors.add(new PVector(-920, 0, 920));
    anchors.add(new PVector(-240, 0, 1080));
    anchors.add(new PVector(520, 0, 980));
    anchors.add(new PVector(1180, 0, 650));
    anchors.add(new PVector(1540, 0, 110));
    anchors.add(new PVector(1440, 0, -520));
    anchors.add(new PVector(980, 0, -940));
    anchors.add(new PVector(280, 0, -1180));
    anchors.add(new PVector(-520, 0, -1120));
    anchors.add(new PVector(-1180, 0, -800));
    anchors.add(new PVector(-1540, 0, -420));
  }

  void buildGeometry() {
    buildBezierSegments();
    sampleTrack();
    buildShapes();
  }

  void buildBezierSegments() {
    segments.clear();
    int n = anchors.size();
    for (int i = 0; i < n; i++) {
      PVector p0 = anchors.get((i - 1 + n) % n);
      PVector p1 = anchors.get(i);
      PVector p2 = anchors.get((i + 1) % n);
      PVector p3 = anchors.get((i + 2) % n);

      PVector c1 = PVector.add(p1, PVector.mult(PVector.sub(p2, p0), 1.0f / 6.0f));
      PVector c2 = PVector.sub(p2, PVector.mult(PVector.sub(p3, p1), 1.0f / 6.0f));
      segments.add(new BezierSegment(p1, c1, c2, p2));
    }
  }

  void sampleTrack() {
    samples.clear();
    totalLength = 0;
    PVector previous = null;

    for (int s = 0; s < segments.size(); s++) {
      BezierSegment seg = segments.get(s);
      for (int i = 0; i < samplesPerSegment; i++) {
        if (s > 0 && i == 0) continue;
        float t = i / (float)samplesPerSegment;
        PVector center = cubicPoint(seg.p0, seg.p1, seg.p2, seg.p3, t);
        center.y = 0;
        PVector tangent = cubicTangent(seg.p0, seg.p1, seg.p2, seg.p3, t);
        tangent.y = 0;
        tangent.normalize();
        PVector side = new PVector(-tangent.z, 0, tangent.x);
        side.normalize();

        if (previous != null) totalLength += PVector.dist(previous, center);
        previous = center.copy();
        samples.add(new TrackSample(center, tangent, side, s + t, totalLength));
      }
    }

    BezierSegment last = segments.get(segments.size() - 1);
    PVector endPoint = last.p3.copy();
    endPoint.y = 0;
    PVector endTan = cubicTangent(last.p0, last.p1, last.p2, last.p3, 1.0f);
    endTan.y = 0;
    endTan.normalize();
    PVector endSide = new PVector(-endTan.z, 0, endTan.x);
    endSide.normalize();
    totalLength += PVector.dist(previous, endPoint);
    samples.add(new TrackSample(endPoint, endTan, endSide, segments.size(), totalLength));
  }

  void buildShapes() {
    roadShape = app.createShape();
    roadShape.beginShape(QUADS);
    roadShape.noStroke();
    roadShape.textureMode(NORMAL);
    roadShape.texture(assets.roadTexture);

    curbShape = app.createShape();
    curbShape.beginShape(QUADS);
    curbShape.noStroke();

    markingShape = app.createShape();
    markingShape.beginShape(QUADS);
    markingShape.noStroke();
    markingShape.fill(248, 248, 246);

    float roadY = -1.4f;
    float curbY = -1.9f;
    float markY = -2.3f;

    for (int i = 0; i < samples.size() - 1; i++) {
      TrackSample a = samples.get(i);
      TrackSample b = samples.get(i + 1);
      buildRoadQuad(a, b, roadY);
      buildCurbQuad(a, b, -1, curbY, i);
      buildCurbQuad(a, b, 1, curbY, i);
      buildEdgeLineQuad(a, b, -1, markY);
      buildEdgeLineQuad(a, b, 1, markY);
      buildCenterDashQuad(a, b, markY);
    }

    roadShape.endShape();
    curbShape.endShape();
    markingShape.endShape();
  }

  void buildRoadQuad(TrackSample a, TrackSample b, float yOffset) {
    PVector aL = PVector.add(a.center, PVector.mult(a.side, -roadWidth * 0.5f));
    PVector aR = PVector.add(a.center, PVector.mult(a.side, roadWidth * 0.5f));
    PVector bL = PVector.add(b.center, PVector.mult(b.side, -roadWidth * 0.5f));
    PVector bR = PVector.add(b.center, PVector.mult(b.side, roadWidth * 0.5f));

    float v0 = a.distance / 220.0f;
    float v1 = b.distance / 220.0f;
    roadShape.normal(0, -1, 0);
    roadShape.vertex(aL.x, aL.y + yOffset, aL.z, 0, v0);
    roadShape.vertex(aR.x, aR.y + yOffset, aR.z, 1, v0);
    roadShape.vertex(bR.x, bR.y + yOffset, bR.z, 1, v1);
    roadShape.vertex(bL.x, bL.y + yOffset, bL.z, 0, v1);
  }

  void buildCurbQuad(TrackSample a, TrackSample b, int sideSign, float yOffset, int index) {
    boolean red = ((index / 3) % 2 == 0);
    if (red) curbShape.fill(220, 36, 30);
    else curbShape.fill(245, 245, 245);

    float inner = roadWidth * 0.5f * sideSign;
    float outer = (roadWidth * 0.5f + curbWidth) * sideSign;

    PVector a0 = PVector.add(a.center, PVector.mult(a.side, inner));
    PVector a1 = PVector.add(a.center, PVector.mult(a.side, outer));
    PVector b0 = PVector.add(b.center, PVector.mult(b.side, inner));
    PVector b1 = PVector.add(b.center, PVector.mult(b.side, outer));

    curbShape.normal(0, -1, 0);
    curbShape.vertex(a0.x, a0.y + yOffset, a0.z);
    curbShape.vertex(a1.x, a1.y + yOffset, a1.z);
    curbShape.vertex(b1.x, b1.y + yOffset, b1.z);
    curbShape.vertex(b0.x, b0.y + yOffset, b0.z);
  }

  void buildEdgeLineQuad(TrackSample a, TrackSample b, int sideSign, float yOffset) {
    float outer = roadWidth * 0.5f - 6;
    float inner = outer - 2.2f;

    PVector a0 = PVector.add(a.center, PVector.mult(a.side, inner * sideSign));
    PVector a1 = PVector.add(a.center, PVector.mult(a.side, outer * sideSign));
    PVector b0 = PVector.add(b.center, PVector.mult(b.side, inner * sideSign));
    PVector b1 = PVector.add(b.center, PVector.mult(b.side, outer * sideSign));

    markingShape.normal(0, -1, 0);
    markingShape.vertex(a0.x, a0.y + yOffset, a0.z);
    markingShape.vertex(a1.x, a1.y + yOffset, a1.z);
    markingShape.vertex(b1.x, b1.y + yOffset, b1.z);
    markingShape.vertex(b0.x, b0.y + yOffset, b0.z);
  }

  void buildCenterDashQuad(TrackSample a, TrackSample b, float yOffset) {
    float dashLen = 18;
    float gapLen = 30;
    float cycle = dashLen + gapLen;
    if ((a.distance % cycle) > dashLen) return;

    float half = 3.0f;
    PVector a0 = PVector.add(a.center, PVector.mult(a.side, -half));
    PVector a1 = PVector.add(a.center, PVector.mult(a.side, half));
    PVector b0 = PVector.add(b.center, PVector.mult(b.side, -half));
    PVector b1 = PVector.add(b.center, PVector.mult(b.side, half));

    markingShape.normal(0, -1, 0);
    markingShape.vertex(a0.x, a0.y + yOffset, a0.z);
    markingShape.vertex(a1.x, a1.y + yOffset, a1.z);
    markingShape.vertex(b1.x, b1.y + yOffset, b1.z);
    markingShape.vertex(b0.x, b0.y + yOffset, b0.z);
  }

  PVector getPointFromProgress(float progress) {
    progress = wrapProgress(progress, segments.size());
    int segmentIndex = floor(progress);
    float t = progress - segmentIndex;
    BezierSegment seg = segments.get(segmentIndex);
    PVector p = cubicPoint(seg.p0, seg.p1, seg.p2, seg.p3, t);
    p.y = 0;
    return p;
  }

  PVector getTangentFromProgress(float progress) {
    progress = wrapProgress(progress, segments.size());
    int segmentIndex = floor(progress);
    float t = progress - segmentIndex;
    BezierSegment seg = segments.get(segmentIndex);
    PVector tangent = cubicTangent(seg.p0, seg.p1, seg.p2, seg.p3, t);
    tangent.y = 0;
    tangent.normalize();
    return tangent;
  }

  PVector getSideFromProgress(float progress) {
    PVector tangent = getTangentFromProgress(progress);
    PVector side = new PVector(-tangent.z, 0, tangent.x);
    side.normalize();
    return side;
  }

  PVector getRoadPoint(float progress, float laneNormalized) {
    float lane = constrain(laneNormalized, -1, 1);
    PVector center = getPointFromProgress(progress);
    PVector side = getSideFromProgress(progress);
    float offset = lane * (roadWidth * 0.5f - 16);
    return PVector.add(center, PVector.mult(side, offset));
  }

  float getGroundY() {
    return groundY;
  }

  void renderRoad(boolean nightMode) {
    app.shape(roadShape);
  }

  void renderCurbs() {
    app.shape(curbShape);
  }

  void renderMarkings() {
    app.shape(markingShape);
  }

  void renderTopView(float x, float y, float w, float h, Car player, Car opponent) {
    app.pushStyle();

    float minX = Float.MAX_VALUE;
    float maxX = -Float.MAX_VALUE;
    float minZ = Float.MAX_VALUE;
    float maxZ = -Float.MAX_VALUE;
    for (TrackSample s : samples) {
      minX = min(minX, s.center.x);
      maxX = max(maxX, s.center.x);
      minZ = min(minZ, s.center.z);
      maxZ = max(maxZ, s.center.z);
    }

    float pad = 10;
    float scaleX = (w - 2 * pad) / (maxX - minX);
    float scaleZ = (h - 2 * pad) / (maxZ - minZ);
    float scale = min(scaleX, scaleZ);
    float ox = x + pad + (w - 2 * pad - (maxX - minX) * scale) * 0.5f;
    float oy = y + pad + (h - 2 * pad - (maxZ - minZ) * scale) * 0.5f;

    app.noFill();
    app.stroke(255, 220);
    app.strokeWeight(4);
    app.beginShape();
    for (TrackSample s : samples) {
      float sx = ox + (s.center.x - minX) * scale;
      float sy = oy + (s.center.z - minZ) * scale;
      app.vertex(sx, sy);
    }
    app.endShape(CLOSE);

    drawMiniMapCar(player, ox, oy, minX, minZ, scale, color(60, 235, 110));
    drawMiniMapCar(opponent, ox, oy, minX, minZ, scale, color(235, 70, 70));
    app.popStyle();
  }

  void drawMiniMapCar(Car car, float ox, float oy, float minX, float minZ, float scale, int c) {
    PVector p = getRoadPoint(car.trackPosition.x, car.trackPosition.y);
    float sx = ox + (p.x - minX) * scale;
    float sy = oy + (p.z - minZ) * scale;
    app.noStroke();
    app.fill(255, 220);
    app.ellipse(sx, sy, 9, 9);
    app.fill(c);
    app.ellipse(sx, sy, 6, 6);
  }
}
