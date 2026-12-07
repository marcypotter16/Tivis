int currentPaletteIdx = 0;
int currentPresetIdx = 0;
Palette currentPalette;
PatternPreset currentPreset;

void updateTheme() {
  currentPalette = palettes[currentPaletteIdx];
  PatternPreset[] allPresets = getPresets(currentPalette);
  currentPreset = allPresets[currentPresetIdx];
  slideshowTiling = new Tiling(GRID_SIZE, GRID_SIZE, currentPreset);

  println("Pattern: " + currentPreset.name + " | Palette: " + currentPalette.name);
}
