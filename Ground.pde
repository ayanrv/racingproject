class Ground {
  PApplet app;
  AssetManager assets;
  float tileSize = 900;
  int radiusTiles = 9;
  float yLevel = 0;

  Ground(PApplet app, AssetManager assets) {
    this.app = app;
    this.assets = assets;
  }

  void setLevel(float y) {
    yLevel = y;
  }

  void render(PVector around, boolean nightMode) {
    float originX = floor(around.x / tileSize) * tileSize;
    float originZ = floor(around.z / tileSize) * tileSize;

    app.pushStyle();
    app.noStroke();
    if (nightMode) app.tint(85, 90, 100);
    else app.noTint();

    for (int gz = -radiusTiles; gz <= radiusTiles; gz++) {
      for (int gx = -radiusTiles; gx <= radiusTiles; gx++) {
        float x0 = originX + gx * tileSize;
        float z0 = originZ + gz * tileSize;
        float x1 = x0 + tileSize;
        float z1 = z0 + tileSize;
        app.beginShape(QUADS);
        app.texture(assets.sandTexture);
        app.normal(0, -1, 0);
        app.vertex(x0, yLevel, z0, 0, 0);
        app.vertex(x1, yLevel, z0, 1, 0);
        app.vertex(x1, yLevel, z1, 1, 1);
        app.vertex(x0, yLevel, z1, 0, 1);
        app.endShape();
      }
    }
    app.popStyle();
  }
}
