RhombusV[][] rhombusesV = new RhombusV[GRID_SIZE][GRID_SIZE];
RhombusL[][] rhombusesL = new RhombusL[GRID_SIZE][GRID_SIZE];
RhombusR[][] rhombusesR = new RhombusR[GRID_SIZE][GRID_SIZE];
ArrayList<Rhombus> allRhombuses = new ArrayList<Rhombus>();
int highlightedStripIdx = -1; // if negative nothing happens
color highlightedStripColor = color(255, 0, 0);

void initRhombuses() {
  for (int i = 0; i < GRID_SIZE; i++) {
    for (int j = 0; j < GRID_SIZE; j++) {
      Point p = pointCloud[i][j];
      int horizIdx = (j * 2 + (i % 2)) % slideshowTiling.horizColors.length;
      int skewRightIdx = Math.floorMod(j + (3 * i + 1) / 2, slideshowTiling.skewRightColors.length);
      int skewLeftIdx = Math.floorMod(j - (3 * i) / 2, slideshowTiling.skewLeftColors.length);

      rhombusesL[i][j] = new RhombusL(p, horizIdx);
      rhombusesR[i][j] = new RhombusR(p, skewRightIdx);
      rhombusesV[i][j] = new RhombusV(p, skewLeftIdx);
      allRhombuses.add(rhombusesL[i][j]);
      allRhombuses.add(rhombusesR[i][j]);
      allRhombuses.add(rhombusesV[i][j]);
    }
  }
  applyTiling(slideshowTiling);
}

void applyTiling(Tiling t) {
  for (int i = 0; i < GRID_SIZE; i++) {
    for (int j = 0; j < GRID_SIZE; j++) {
      rhombusesL[i][j].col = t.horizColors[rhombusesL[i][j].stripIndex];
      rhombusesR[i][j].col = t.skewRightColors[rhombusesR[i][j].stripIndex];
      rhombusesV[i][j].col = t.skewLeftColors[rhombusesV[i][j].stripIndex];
    }
  }
}

enum RhombusOrientation {
  VERT,
  LEFT,
  RIGHT
}

abstract class Rhombus {
  RhombusOrientation orientation;
  Point anchorPoint;
  color col;
  int stripIndex;

  Rhombus(RhombusOrientation o, Point anchor, int stripIdx) {
    orientation = o;
    anchorPoint = anchor;
    stripIndex = stripIdx;
  }

  abstract void draw();
  abstract boolean checkCollisionMouse();

  // Transforms screen mouseX/mouseY into canvas space (handling isRotated)
  PVector getTransformedMouse() {
    float mx = mouseX;
    float my = mouseY;
    if (isRotated) {
      float cx = width / 2.0;
      float cy = height / 2.0;
      // Inverse of rotate(HALF_PI) around (cx, cy)
      float dx = mx - cx;
      float dy = my - cy;
      mx = cx + dy;
      my = cy - dx;
    }
    return new PVector(mx, my);
  }

  // Checks if transformed mouse lies inside parallelogram (anchor, anchor+u, anchor+u+v, anchor+v)
  boolean pointInParallelogram(float ux, float uy, float vx, float vy) {
    PVector m = getTransformedMouse();
    float dx = m.x - anchorPoint.x;
    float dy = m.y - anchorPoint.y;

    float det = ux * vy - uy * vx;
    if (det == 0) return false;

    float a = (dx * vy - dy * vx) / det;
    float b = (ux * dy - uy * dx) / det;

    return (a >= 0 && a <= 1 && b >= 0 && b <= 1);
  }
}


class RhombusV extends Rhombus {
  RhombusV(Point anchor, int stripIdx) {
    super(RhombusOrientation.VERT, anchor, stripIdx);
  }
  void draw() { drawRhombusV(anchorPoint.x, anchorPoint.y, col); }

  boolean checkCollisionMouse() {
    return pointInParallelogram(RS / 2.0, RS * sq32, RS / 2.0, -RS * sq32);
  }
}

class RhombusL extends Rhombus {
  RhombusL(Point anchor, int stripIdx) {
    super(RhombusOrientation.LEFT, anchor, stripIdx);
  }
  void draw() { drawRhombusL(anchorPoint.x, anchorPoint.y, col); }

  boolean checkCollisionMouse() {
    return pointInParallelogram(-RS, 0, RS / 2.0, RS * sq32);
  }
}

class RhombusR extends Rhombus {
  RhombusR(Point anchor, int stripIdx) {
    super(RhombusOrientation.RIGHT, anchor, stripIdx);
  }
  void draw() { drawRhombusR(anchorPoint.x, anchorPoint.y, col); }

  boolean checkCollisionMouse() {
    return pointInParallelogram(-RS, 0, RS / 2.0, -RS * sq32);
  }
}


void drawRhombusV(float x, float y, color c) {
  fill(c);
  beginShape();
  vertex(x, y);
  vertex(x + RS / 2.0, y + RS * sq32);
  vertex(x + RS, y);
  vertex(x + RS / 2.0, y - RS * sq32);
  endShape(CLOSE);
}

void drawRhombusL(float x, float y, color c) {
  fill(c);
  beginShape();
  vertex(x, y);
  vertex(x - RS, y);
  float botY = y + RS * sq32;
  vertex(x - RS / 2.0, botY);
  vertex(x + RS / 2.0, botY);
  endShape(CLOSE);
}

void drawRhombusR(float x, float y, color c) {
  fill(c);
  beginShape();
  vertex(x, y);
  vertex(x - RS, y);
  float botY = y - RS * sq32;
  vertex(x - RS / 2.0, botY);
  vertex(x + RS / 2.0, botY);
  endShape(CLOSE);
}

void drawRhombuses() {
  for (int i = 0; i < GRID_SIZE; i++) {
    for (int j = 0; j < GRID_SIZE; j++) {
      rhombusesL[i][j].draw();
      rhombusesV[i][j].draw();
      rhombusesR[i][j].draw();
    }
  }
}

void handleClickRhombuses() {
  for (Rhombus r : allRhombuses) {
    if (r != null && r.checkCollisionMouse()) {
      Tiling t = constructTiling;
      color currentCol = 0;

      switch (r.orientation) {
        case VERT:  currentCol = t.skewLeftColors[r.stripIndex]; break;
        case LEFT:  currentCol = t.horizColors[r.stripIndex]; break;
        case RIGHT: currentCol = t.skewRightColors[r.stripIndex]; break;
      }

      if (currentCol != highlightedStripColor) {
        saveUndoState();
        switch (r.orientation) {
          case VERT:  t.skewLeftColors[r.stripIndex] = highlightedStripColor; break;
          case LEFT:  t.horizColors[r.stripIndex] = highlightedStripColor; break;
          case RIGHT: t.skewRightColors[r.stripIndex] = highlightedStripColor; break;
        }
        applyTiling(constructTiling);
      }
      break;
    }
  }
}
