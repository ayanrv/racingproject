class MiniMap {
  PApplet app;
  float x, y, w, h;

  MiniMap(PApplet app, float x, float y, float w, float h) {
    this.app = app;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }

  void render(Track track, Car player, Car opponent) {
    app.pushStyle();
    app.rectMode(CORNER);
    app.noStroke();
    app.fill(255, 120);
    app.rect(x, y, w, h, 12);

    app.fill(30, 40, 52, 120);
    app.rect(x + 6, y + 6, w - 12, h - 12, 9);

    track.renderTopView(x + 6, y + 6, w - 12, h - 12, player, opponent);

    app.fill(255, 230);
    app.textAlign(LEFT, TOP);
    app.textSize(11);
    app.text("MINIMAP", x + 12, y + 10);
    app.popStyle();
  }
}
