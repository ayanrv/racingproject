class Car {
  PApplet app;
  PShape model;
  boolean isPlayer;

  PVector trackPosition = new PVector();
  float speed = 0.02f;
  float targetLane = 0;
  float laneResponse = 0.08f;
  float acceleration = 0.00055f;
  float brakeAcceleration = 0.00070f;
  float drag = 0.00025f;
  float maxSpeed = 0.055f;
  float minSpeed = 0.0f;

  PVector worldPosition = new PVector();
  PVector forward = new PVector(0, 0, 1);
  PVector side = new PVector(1, 0, 0);

  Car(PApplet app, PShape model, boolean isPlayer) {
    this.app = app;
    this.model = model;
    this.isPlayer = isPlayer;
  }

  void handleInput(boolean forwardKey, boolean backwardKey, boolean leftKey, boolean rightKey) {
    if (!isPlayer) return;

    if (forwardKey) speed += acceleration;
    if (backwardKey) speed -= brakeAcceleration;
    if (!forwardKey && !backwardKey) speed = max(minSpeed, speed - drag);
    speed = constrain(speed, minSpeed, maxSpeed);

    if (leftKey) targetLane -= 0.04f;
    if (rightKey) targetLane += 0.04f;
    targetLane = constrain(targetLane, -0.82f, 0.82f);
  }

  void update(Track track) {
    trackPosition.x = wrapProgress(trackPosition.x + speed, track.segments.size());
    trackPosition.y = lerp(trackPosition.y, targetLane, laneResponse);
    worldPosition = track.getRoadPoint(trackPosition.x, trackPosition.y);
    forward = track.getTangentFromProgress(trackPosition.x);
    side = track.getSideFromProgress(trackPosition.x);
  }

  void updateAI(Track track) {
    targetLane = -0.22f;
    trackPosition.x = wrapProgress(trackPosition.x + speed, track.segments.size());
    trackPosition.y = lerp(trackPosition.y, targetLane, 0.02f);
    worldPosition = track.getRoadPoint(trackPosition.x, trackPosition.y);
    forward = track.getTangentFromProgress(trackPosition.x);
    side = track.getSideFromProgress(trackPosition.x);
  }

  void render(Track track, int bodyColor, boolean nightMode) {
    app.pushMatrix();
    app.translate(worldPosition.x, worldPosition.y - 4, worldPosition.z);
    float yaw = atan2(forward.x, forward.z);
    app.rotateY(yaw);

    if (model != null) {
      app.pushStyle();
      app.fill(bodyColor);
      app.specular(nightMode ? 70 : 160, nightMode ? 70 : 160, nightMode ? 70 : 160);
      app.shininess(6.0f);
      app.scale(17, -17, 17);
      app.shape(model);
      app.popStyle();
    } else {
      drawFallbackCar(bodyColor);
    }
    app.popMatrix();
  }

  void drawFallbackCar(int bodyColor) {
    app.pushStyle();
    app.fill(bodyColor);
    app.box(30, 12, 58);
    app.translate(0, -10, -4);
    app.box(24, 10, 28);
    app.popStyle();
  }

  void applyHeadlights(Track track, int lightColor) {
    PVector nose = PVector.add(worldPosition, PVector.mult(forward, 20));
    nose.y -= 7;
    PVector dir = PVector.add(PVector.mult(forward, 0.95f), new PVector(0, 0.12f, 0));
    dir.normalize();
    app.spotLight(red(lightColor), green(lightColor), blue(lightColor),
      nose.x, nose.y, nose.z,
      dir.x, dir.y, dir.z,
      PI / 4.0f, 18);
  }
}
