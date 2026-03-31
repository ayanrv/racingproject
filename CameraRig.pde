class CameraRig {
  PApplet app;
  PVector eye = new PVector();
  PVector target = new PVector();

  float eyeHeight = 26.0f;
  float backOffset = 12.0f;
  float lookAhead = 2.2f;
  float targetLift = 7.0f;

  CameraRig(PApplet app) {
    this.app = app;
  }

  void applyFirstPerson(Car player, Track track) {
    PVector base = player.worldPosition.copy();
    PVector forward = track.getTangentFromProgress(player.trackPosition.x);
    forward.normalize();

    eye = PVector.sub(base, PVector.mult(forward, backOffset));
    eye.y -= eyeHeight;

    target = track.getRoadPoint(player.trackPosition.x + lookAhead, player.trackPosition.y * 0.05f);
    target.y -= targetLift;

    app.camera(eye.x, eye.y, eye.z,
      target.x, target.y, target.z,
      0, 1, 0);
  }
}
