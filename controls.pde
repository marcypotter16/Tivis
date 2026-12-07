int currentPaletteIdx = 0;
int currentPresetIdx = 0;
Palette currentPalette;
PatternPreset currentPreset;

void updateTheme() {
  currentPalette = palettes[currentPaletteIdx];
  PatternPreset[] allPresets = getPresets(currentPalette);
  currentPreset = allPresets[currentPresetIdx];
  slideshowTiling = new Tiling(GRID_SIZE, GRID_SIZE, currentPreset);

  if (presetTitleLabel != null) presetTitleLabel.text = currentPreset.name;
  if (paletteTitleLabel != null) paletteTitleLabel.text = currentPalette.name;

  println("Pattern: " + currentPreset.name + " | Palette: " + currentPalette.name);
}
