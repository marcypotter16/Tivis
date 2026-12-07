int RS = 20;
float sq3 = sqrt(3);
float sq32 = sq3 / 2.0;
int GRID_SIZE = 16;
color bgColor = 0;
boolean isCentered = true; // Toggle centering on/off
boolean isRotated = false;

Tiling slideshowTiling;
Tiling constructTiling = new Tiling(GRID_SIZE, GRID_SIZE);

UIManager cum;
UIManager sum;
UIManager um;

enum AppState {
  SLIDESHOW, CONSTRUCT;
}

AppState appState = AppState.SLIDESHOW;

void keyPressed() {
  // 1. Mode toggle (runs first so the new state applies immediately)
  if (key == 'r' || key == 'R') {
    appState = (appState == AppState.SLIDESHOW) ? AppState.CONSTRUCT : AppState.SLIDESHOW;
    um = (appState == AppState.SLIDESHOW) ? sum : cum;
    applyTiling((appState == AppState.SLIDESHOW) ? slideshowTiling : constructTiling);
    return;
  }

  // 2. Global controls (work in both modes)
  if (key == 't' || key == 'T') {
    isRotated = !isRotated;
  }

  if (key == 's' || key == 'S') {
    String prefix = (appState == AppState.SLIDESHOW)
      ? currentPreset.name.replace(" ", "_") + "_" + currentPalette.name
      : "construct_" + currentPalette.name;
    String filename = "exports/" + prefix + "_####.png";
    saveFrame(filename);
    println("Immagine salvata in: " + filename);
  }

  if (key == 'p' || key == 'P') {
    Tiling activeTiling = (appState == AppState.SLIDESHOW) ? slideshowTiling : constructTiling;
    String title = (appState == AppState.SLIDESHOW) ? currentPreset.name : "Custom Design";
    String recipe = generateFabricRecipe(activeTiling, title);

    println("\n" + recipe + "\n");

    String baseName = "exports/" + title.replace(" ", "_") + "_" + currentPalette.name + "_" + nf(frameCount, 4);
    saveStrings(baseName + ".txt", split(recipe, '\n'));
    saveFrame(baseName + ".png");
    println("Saved recipe and preview to: " + baseName + ".txt / .png");
  }

  // 3. Mode-specific controls
  if (appState == AppState.SLIDESHOW) {
    int numPresets = getPresets(palettes[0]).length;
    boolean themeChanged = false;

    if (keyCode == RIGHT) { currentPresetIdx = (currentPresetIdx + 1) % numPresets; themeChanged = true; }
    if (keyCode == LEFT)  { currentPresetIdx = Math.floorMod(currentPresetIdx - 1, numPresets); themeChanged = true; }
    if (keyCode == UP)    { currentPaletteIdx = (currentPaletteIdx + 1) % palettes.length; themeChanged = true; }
    if (keyCode == DOWN)  { currentPaletteIdx = Math.floorMod(currentPaletteIdx - 1, palettes.length); themeChanged = true; }

    if (themeChanged) {
      updateTheme();
      applyTiling(slideshowTiling);
    }
  }
}


void mousePressed() {
  um.handleClick();
  if (appState == AppState.CONSTRUCT) {
    handleClickRhombuses();
  }
}


class Point {
  public float x;
  public float y;
  public Point(float nx, float ny) { x = nx; y = ny; } 
}

Point[][] pointCloud = new Point[GRID_SIZE][GRID_SIZE];
Point basePoint = new Point(30, 10);

void setup() {
  size(800, 600);
  updateTheme();
  
  if (isCentered) {
    float totalWidth = (GRID_SIZE - 1) * RS * 1.5 + (2 * RS);
    float totalHeight = (GRID_SIZE - 1) * RS * sq3 + (2 * RS * sq32) + (GRID_SIZE > 1 ? RS * sq32 : 0);
    
    // Add RS on X and RS * sq32 on Y because basePoint is the center of the top-left cube
    basePoint.x = (width - totalWidth) / 2.0 + RS;
    basePoint.y = (height - totalHeight) / 2.0 + RS * sq32;
  }

  for (int j = 0; j < GRID_SIZE; j++) {
    for (int i = 0; i < GRID_SIZE; i++) {
      float yOffset = (i % 2 == 1) ? RS * sq32 : 0;
      pointCloud[i][j] = new Point(
        basePoint.x + i * RS * 1.5,
        basePoint.y + j * RS * sq3 + yOffset
      );
    }
  }
  cum = ConstructUI();
  sum = SlideshowUI();
  um  = sum;
  initRhombuses();
}

void draw() {
  background(currentPalette.bg);
  pushMatrix();
  if (isRotated) {
    translate(width / 2.0, height / 2.0);
    rotate(-PI / 6); // Use HALF_PI (90°) or -PI / 6 (-30°) for upright isometric cubes
    translate(-width / 2.0, -height / 2.0);
  }

  drawRhombuses();
  um.render();
  popMatrix();
}
