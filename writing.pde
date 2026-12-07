String colorToLabel(color c) {
  if (c == currentPalette.A)  return "Colore A";
  if (c == currentPalette.B)  return "Colore B";
  if (c == currentPalette.C)  return "Colore C";
  if (c == currentPalette.bg) return "Sfondo";
  if (c == color(255))        return "Bianco";
  return "#" + hex(c, 6);
}

String summarizeStripOrder(color[] orderedStrips) {
  int n = orderedStrips.length;
  int period = n;

  for (int p = 1; p <= n / 2; p++) {
    boolean matches = true;
    for (int i = 0; i < n; i++) {
      if (orderedStrips[i] != orderedStrips[i % p]) {
        matches = false;
        break;
      }
    }
    if (matches) {
      period = p;
      break;
    }
  }

  StringBuilder sb = new StringBuilder();
  if (period < n) {
    sb.append("Ripeti [");
    for (int i = 0; i < period; i++) {
      sb.append(colorToLabel(orderedStrips[i]));
      if (i < period - 1) sb.append(" -> ");
    }
    sb.append("]  (Sequenza completa: ");
  }

  int limit = min(n, 24);
  for (int i = 0; i < limit; i++) {
    sb.append(colorToLabel(orderedStrips[i]));
    if (i < limit - 1) sb.append(", ");
  }
  if (n > limit) sb.append(", ...");
  if (period < n) sb.append(")");

  return sb.toString();
}

String generateFabricRecipe(Tiling t, String title) {
  // 1. Strisce orizzontali: dall'angolo in alto a sinistra verso il basso
  color[] orderedHoriz = new color[t.gridHeight * 2];
  for (int idx = 0; idx < orderedHoriz.length; idx++) {
    orderedHoriz[idx] = t.horizColors[idx % t.horizColors.length];
  }

  // 2. Strisce oblique '/': dall'angolo in alto a sinistra verso il basso a destra
  int maxSR = (t.gridHeight - 1) + (3 * (t.gridWidth - 1) + 1) / 2;
  color[] orderedSkewRight = new color[maxSR + 1];
  for (int s = 0; s <= maxSR; s++) {
    orderedSkewRight[s] = t.skewRightColors[Math.floorMod(s, t.skewRightColors.length)];
  }

  // 3. Strisce oblique '\':
  //    - Ramo principale dall'angolo in alto a sinistra verso il basso a sinistra (s = 0, 1, 2...)
  //    - Ramo superiore dall'angolo in alto a sinistra verso l'alto a destra (s = -1, -2, -3...)
  color[] skewLeftDown = new color[t.gridHeight];
  for (int s = 0; s < t.gridHeight; s++) {
    skewLeftDown[s] = t.skewLeftColors[Math.floorMod(s, t.skewLeftColors.length)];
  }

  int upperCount = (3 * (t.gridWidth - 1)) / 2;
  color[] skewLeftRight = new color[upperCount];
  for (int k = 1; k <= upperCount; k++) {
    skewLeftRight[k - 1] = t.skewLeftColors[Math.floorMod(-k, t.skewLeftColors.length)];
  }

  String[] lines = {
    "=== GUIDA STRISCE DI STOFFA: " + title + " ===",
    "COME INIZIARE: Parti dall'angolo IN ALTO A SINISTRA come punto di riferimento.",
    "Il primo colore di ciascuna lista forma il primissimo cubo in alto a sinistra.",
    "",
    "Palette: " + currentPalette.name,
    "  Colore A = #" + hex(currentPalette.A, 6),
    "  Colore B = #" + hex(currentPalette.B, 6),
    "  Colore C = #" + hex(currentPalette.C, 6),
    "  Sfondo   = #" + hex(currentPalette.bg, 6),
    "",
    "1. ORIZZONTALI (—) [Da in alto a sinistra -> verso il BASSO]:",
    "   " + summarizeStripOrder(orderedHoriz),
    "",
    "2. OBLIQUE (/) [Da in alto a sinistra -> verso BASSO-DESTRA]:",
    "   " + summarizeStripOrder(orderedSkewRight),
    "",
    "3. OBLIQUE (\\) [Da in alto a sinistra -> verso BASSO-SINISTRA]:",
    "   " + summarizeStripOrder(skewLeftDown),
    "   (Proseguendo da in alto a sinistra -> verso ALTO-DESTRA): " + summarizeStripOrder(skewLeftRight),
    "=================================================="
  };

  return join(lines, "\n");
}
