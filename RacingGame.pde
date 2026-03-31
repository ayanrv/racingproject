import java.awt.Dimension;
import java.awt.Toolkit;

AssetManager assets;
Track track;
Car playerCar;
Car opponentCar;
CameraRig cameraRig;
Skybox skybox;
Ground ground;
MiniMap miniMap;

boolean keyForward = false;
boolean keyBackward = false;
boolean keyLeft = false;
boolean keyRight = false;
boolean debugView = false;
boolean nightMode = false;
boolean showHelp = false;

void settings() {
  size(1280, 720, P3D);
  smooth(8);
}

void setup() {
  surface.setTitle("IGSD Racing Project First Person Racer");
  centerWindow();
  textureMode(NORMAL);
  hint(ENABLE_TEXTURE_MIPMAPS);
  noiseDetail(4, 0.5f);

  assets = new AssetManager(this);
  assets.loadAll();

  track = new Track(this, assets);
  track.buildDefaultTrack();
  track.buildGeometry();

  playerCar = new Car(this, assets.carShape, true);
  playerCar.trackPosition = new PVector(1.45f, 0.0f, 0.0f);
  playerCar.speed = 0.028f;

  opponentCar = new Car(this, assets.carShape, false);
  opponentCar.trackPosition = new PVector(7.35f, -0.22f, 0.0f);
  opponentCar.speed = 0.022f;

  cameraRig = new CameraRig(this);
  skybox = new Skybox(this, assets);
  ground = new Ground(this, assets);
  ground.setLevel(track.getGroundY());
  miniMap = new MiniMap(this, 30, 26, 158, 122);
}

void draw() {
  updateGame();
  renderScene();
  renderOverlay();
}

void updateGame() {
  playerCar.handleInput(keyForward, keyBackward, keyLeft, keyRight);
  playerCar.update(track);
  opponentCar.updateAI(track);
}

void renderScene() {
  background(nightMode ? color(10, 12, 16) : color(190, 214, 240));
  perspective(PI / 2.95f, (float)width / height, 1.0f, 60000.0f);

  if (debugView) {
    applyDebugCamera();
  } else {
    cameraRig.applyFirstPerson(playerCar, track);
  }

  skybox.render(cameraRig.eye, nightMode);
  applyWorldLights();
  ground.render(playerCar.worldPosition, nightMode);
  track.renderRoad(nightMode);
  track.renderCurbs();
  track.renderMarkings();
  drawCars();
}

void drawCars() {
  if (debugView) {
    playerCar.render(track, color(210, 40, 40), nightMode);
  }
  opponentCar.render(track, color(220, 55, 55), nightMode);
}

void applyWorldLights() {
  ambientLight(nightMode ? 40 : 138, nightMode ? 42 : 138, nightMode ? 48 : 138);
  if (nightMode) {
    directionalLight(24, 28, 40, -0.25f, -1.0f, -0.1f);
    playerCar.applyHeadlights(track, color(255, 245, 210));
    opponentCar.applyHeadlights(track, color(255, 235, 190));
  } else {
    directionalLight(230, 220, 205, -0.35f, -1.0f, -0.18f);
    directionalLight(90, 110, 130, 0.30f, -0.25f, 0.26f);
  }
}

void applyDebugCamera() {
  PVector center = track.getPointFromProgress(playerCar.trackPosition.x);
  camera(center.x + 880, track.getGroundY() - 520, center.z + 1180,
    center.x, center.y, center.z,
    0, 1, 0);
}

void renderOverlay() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();
  miniMap.render(track, playerCar, opponentCar);

  fill(255, 230);
  textAlign(RIGHT, TOP);
  textSize(12);
  text(String.format("speed: %.2f", playerCar.speed), width - 34, 30);

  if (showHelp) {
    fill(255, 180);
    textAlign(LEFT, BOTTOM);
    textSize(12);
    text("W/S or ↑/↓  speed\nA/D or ←/→  lane\nN  night mode\nV  debug camera\nH  hide help", 32, height - 26);
  }

  hint(ENABLE_DEPTH_TEST);
}

void keyPressed() {
  if (key == 'w' || keyCode == UP) keyForward = true;
  if (key == 's' || keyCode == DOWN) keyBackward = true;
  if (key == 'a' || keyCode == LEFT) keyLeft = true;
  if (key == 'd' || keyCode == RIGHT) keyRight = true;

  if (key == 'n' || key == 'N') nightMode = !nightMode;
  if (key == 'v' || key == 'V') debugView = !debugView;
  if (key == 'h' || key == 'H') showHelp = !showHelp;
}

void keyReleased() {
  if (key == 'w' || keyCode == UP) keyForward = false;
  if (key == 's' || keyCode == DOWN) keyBackward = false;
  if (key == 'a' || keyCode == LEFT) keyLeft = false;
  if (key == 'd' || keyCode == RIGHT) keyRight = false;
}

void centerWindow() {
  Dimension dim = Toolkit.getDefaultToolkit().getScreenSize();
  surface.setLocation((dim.width - width) / 2, (dim.height - height) / 2);
}
