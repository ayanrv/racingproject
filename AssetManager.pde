class AssetManager {
  PApplet app;
  PShape carShape;
  PImage panorama;
  PImage skyCross;
  PImage roadTexture;
  PImage sandTexture;
  PImage dashboardTexture;

  AssetManager(PApplet app) {
    this.app = app;
  }

  void loadAll() {
    // The uploaded desert image is a cubemap cross, not an equirectangular panorama.
    // Use it first so the skybox looks closer to the PDF desert preview.
    skyCross = app.loadImage("desert.png");
    if (skyCross == null) {
      skyCross = app.loadImage("cube.jpeg");
    }

    // Only use panorama mode if we explicitly have a 2:1 equirectangular image.
    panorama = null;

    roadTexture = createRoadTexture(1024, 256);
    sandTexture = createSandTexture(512, 512);
    dashboardTexture = createDashboardTexture(512, 256);
    loadCarShape();
  }

  void loadCarShape() {
    try {
      carShape = app.loadShape("Car.obj");
      if (carShape != null) {
        carShape.disableStyle();
      }
    }
    catch(Exception e) {
      println("Car.obj could not be loaded. Using fallback box. " + e.getMessage());
      carShape = null;
    }
  }

  PImage createRoadTexture(int w, int h) {
    PImage img = app.createImage(w, h, RGB);
    img.loadPixels();
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        float n = app.noise(x * 0.045f, y * 0.075f);
        float n2 = app.noise(200 + x * 0.14f, 80 + y * 0.16f);
        float shade = 24 + 20 * n + 14 * n2;
        img.pixels[y * w + x] = app.color(shade, shade, shade + 4);
      }
    }
    img.updatePixels();
    return img;
  }

  PImage createSandTexture(int w, int h) {
    PImage img = app.createImage(w, h, RGB);
    img.loadPixels();
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        float n1 = app.noise(x * 0.018f, y * 0.018f);
        float n2 = app.noise(100 + x * 0.09f, 200 + y * 0.09f);
        float ripples = 0.5f + 0.5f * sin((x * 0.08f + y * 0.02f));
        float shade = 188 + 28 * n1 + 18 * n2 + 8 * ripples;
        float r = shade;
        float g = shade - 12;
        float b = shade - 34;
        img.pixels[y * w + x] = app.color(r, g, b);
      }
    }
    img.updatePixels();
    return img;
  }

  PImage createDashboardTexture(int w, int h) {
    PImage img = app.createImage(w, h, ARGB);
    img.loadPixels();
    for (int y = 0; y < h; y++) {
      float vy = y / (float)(h - 1);
      for (int x = 0; x < w; x++) {
        float vx = x / (float)(w - 1);
        int c = app.color(0, 0, 0, 0);
        float curve = 0.12f + 0.32f * pow(abs(vx - 0.5f) * 2.0f, 1.8f);
        if (vy > 0.62f + curve) {
          float highlight = 30 * (1.0f - abs(vx - 0.5f) * 1.6f);
          c = app.color(28 + highlight, 30 + highlight, 36 + highlight, 220);
        }
        img.pixels[y * w + x] = c;
      }
    }
    img.updatePixels();
    return img;
  }
}
