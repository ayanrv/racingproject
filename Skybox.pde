class Skybox {
  PApplet app;
  AssetManager assets;
  PImage[] faces = new PImage[6];
  float size = 15000;
  int renderedFaceSize = 1024;

  Skybox(PApplet app, AssetManager assets) {
    this.app = app;
    this.assets = assets;
    buildFaces();
  }

  void buildFaces() {
    if (assets.skyCross != null) {
      sliceCrossTexture();
    } else if (assets.panorama != null) {
      for (int i = 0; i < 6; i++) faces[i] = buildFaceFromPanorama(renderedFaceSize, i);
    } else {
      for (int i = 0; i < faces.length; i++) faces[i] = makeFallbackFace(renderedFaceSize, i == 3);
    }
  }

  PImage scaledFace(PImage src) {
    PImage copy = src.copy();
    copy.resize(renderedFaceSize, renderedFaceSize);
    return copy;
  }

  void sliceCrossTexture() {
    int w = assets.skyCross.width / 4;
    int h = assets.skyCross.height / 3;
    faces[0] = scaledFace(assets.skyCross.get(2 * w, h, w, h));
    faces[1] = scaledFace(assets.skyCross.get(0, h, w, h));
    faces[2] = scaledFace(assets.skyCross.get(w, 0, w, h));
    faces[3] = scaledFace(assets.skyCross.get(w, 2 * h, w, h));
    faces[4] = scaledFace(assets.skyCross.get(w, h, w, h));
    faces[5] = scaledFace(assets.skyCross.get(3 * w, h, w, h));
  }

  PImage buildFaceFromPanorama(int faceSize, int faceIndex) {
    PImage face = app.createImage(faceSize, faceSize, RGB);
    face.loadPixels();
    assets.panorama.loadPixels();
    for (int y = 0; y < faceSize; y++) {
      for (int x = 0; x < faceSize; x++) {
        float a = 2.0f * (x + 0.5f) / faceSize - 1.0f;
        float b = 2.0f * (y + 0.5f) / faceSize - 1.0f;
        PVector dir = cubeDirection(faceIndex, a, b);
        dir.normalize();
        float lon = atan2(dir.z, dir.x);
        float lat = asin(constrain(dir.y, -1, 1));
        float u = 0.5f + lon / TWO_PI;
        float v = 0.5f - lat / PI;
        int px = constrain(round(u * (assets.panorama.width - 1)), 0, assets.panorama.width - 1);
        int py = constrain(round(v * (assets.panorama.height - 1)), 0, assets.panorama.height - 1);
        face.pixels[y * faceSize + x] = assets.panorama.pixels[py * assets.panorama.width + px];
      }
    }
    face.updatePixels();
    return face;
  }

  PVector cubeDirection(int face, float a, float b) {
    switch(face) {
    case 0: return new PVector(1, -b, -a);
    case 1: return new PVector(-1, -b, a);
    case 2: return new PVector(a, 1, b);
    case 3: return new PVector(a, -1, -b);
    case 4: return new PVector(a, -b, 1);
    default: return new PVector(-a, -b, -1);
    }
  }

  PImage makeFallbackFace(int s, boolean ground) {
    PImage img = app.createImage(s, s, RGB);
    img.loadPixels();
    for (int y = 0; y < s; y++) {
      float t = y / (float)(s - 1);
      for (int x = 0; x < s; x++) {
        if (ground) img.pixels[y * s + x] = app.lerpColor(color(190, 180, 150), color(215, 205, 185), t);
        else img.pixels[y * s + x] = app.lerpColor(color(90, 140, 210), color(210, 225, 245), t);
      }
    }
    img.updatePixels();
    return img;
  }

  void render(PVector center, boolean nightMode) {
    app.pushStyle();
    app.noLights();
    app.noStroke();
    if (nightMode) app.tint(75, 85, 105);
    else app.noTint();

    float hs = size * 0.5f;
    app.pushMatrix();
    app.translate(center.x, center.y, center.z);
    drawFace(faces[4], -hs, -hs, hs, hs, -hs, hs, hs, hs, hs, -hs, hs, hs);
    drawFace(faces[5], hs, -hs, -hs, -hs, -hs, -hs, -hs, hs, -hs, hs, hs, -hs);
    drawFace(faces[0], hs, -hs, hs, hs, -hs, -hs, hs, hs, -hs, hs, hs, hs);
    drawFace(faces[1], -hs, -hs, -hs, -hs, -hs, hs, -hs, hs, hs, -hs, hs, -hs);
    drawFace(faces[2], -hs, -hs, -hs, hs, -hs, -hs, hs, -hs, hs, -hs, -hs, hs);
    drawFace(faces[3], -hs, hs, hs, hs, hs, hs, hs, hs, -hs, -hs, hs, -hs);
    app.popMatrix();
    app.popStyle();
  }

  void drawFace(PImage tex,
    float x1, float y1, float z1,
    float x2, float y2, float z2,
    float x3, float y3, float z3,
    float x4, float y4, float z4) {
    if (tex == null) return;
    app.beginShape(QUADS);
    app.texture(tex);
    app.vertex(x1, y1, z1, 0, 0);
    app.vertex(x2, y2, z2, 1, 0);
    app.vertex(x3, y3, z3, 1, 1);
    app.vertex(x4, y4, z4, 0, 1);
    app.endShape();
  }
}
