class Palette {
  String name;
  color A, B, C, bg;

  Palette(String name, color A, color B, color C, color bg) {
    this.name = name;
    this.A = A; // Luce / Colore 1
    this.B = B; // Mezzitono / Colore 2
    this.C = C; // Ombra / Colore 3
    this.bg = bg; // Sfondo consigliato
  }
}

class PatternPreset {
  String name;
  color[] horiz;
  color[] skewRight;
  color[] skewLeft;

  PatternPreset(String name, color[] horiz, color[] skewRight, color[] skewLeft) {
    this.name = name;
    this.horiz = horiz;
    this.skewRight = skewRight;
    this.skewLeft = skewLeft;
  }
}

Palette[] palettes = {
  // 0. Terracotta & Petrolio (la tua attuale)
  new Palette("Terracotta", #F4A261, #E76F51, #264653, #1D1E22),
  
  // 1. Bauhaus Primario
  new Palette("Bauhaus", #F4F1DE, #E07A5F, #3D405B, #222222),
  
  // 2. Vasarely Op-Art (Alto contrasto B&N + Giallo acido)
  new Palette("Vasarely", #FFFFFF, #D9ED92, #111111, #1A1A1A),
  
  // 3. Mosaico Zellij Marocco (Zafferano, Cobalto, Turchese scuro)
  new Palette("Zellij", #FFB703, #219EBC, #023047, #011627),
  
  // 4. Giappone Kumiko (Legno Hinoki, Cedro rosso, Lacca scura)
  new Palette("Kumiko", #F2CC8F, #BC6C25, #283618, #1B2114),
  
  // 5. Cyberpunk / Synthwave
  new Palette("Synthwave", #00F5D4, #F15BB5, #240046, #10002B)
};

PatternPreset[] getPresets(Palette p) {
  color A = p.A;
  color B = p.B;
  color C = p.C;

  return new PatternPreset[] {
    // 0. Il tuo intreccio originale
    new PatternPreset("6 Pointed Stars",
      new color[]{ A, C, B },
      new color[]{ B, C, A },
      new color[]{ C, A, B }
    ),

    // 1. Cubi 3D classici (Necker / Tumbling Blocks)
    new PatternPreset("Classic Cubes",
      new color[]{ A },
      new color[]{ B },
      new color[]{ C }
    ),

    // 2. Mosaico Zellij alternato
    new PatternPreset("Zellij",
      new color[]{ A, C },
      new color[]{ A, C },
      new color[]{ A, C }
    ),

    // 3. Scala a gradini isometrica
    new PatternPreset("Scala a Gradini",
      new color[]{ A, A, C },
      new color[]{ B, B, C },
      new color[]{ C }
    ),

    // 4. Nastri Intrecciati (effetto cestino 3D / Weave)
    new PatternPreset("Basket Weave",
      new color[]{ A, B, C, B },
      new color[]{ B, C, A, C },
      new color[]{ C, A, B, A }
    ),

    // 5. Piramidi e Valli (alternanza ogni 2)
    new PatternPreset("Piramidi",
      new color[]{ A, B },
      new color[]{ B, C },
      new color[]{ C, A }
    ),

    // 6. Fiocchi di neve esagonali (periodo 4 asimmetrico)
    new PatternPreset("Snowflakes",
      new color[]{ A, C, C, B },
      new color[]{ B, A, C, C },
      new color[]{ C, B, A, C }
    ),

    // 7. Labirinto di Escher (corridoi continui)
    new PatternPreset("Escher Maze",
      new color[]{ A, B, C },
      new color[]{ A, B, C },
      new color[]{ C, B, A }
    )
  };
}

class Tiling {
  int gridWidth, gridHeight;
  color[] horizColors, skewLeftColors, skewRightColors;

  Tiling(int gw, int gh) {
    gridWidth = gw;
    gridHeight = gh;
    horizColors = new color[gh * 2];
    skewRightColors = new color[gh + (3 * gw + 1) / 2];
    skewLeftColors = new color[gh + (3 * gw) / 2 + 1];

    for (int i = 0; i < horizColors.length; i++) horizColors[i] = color(255);
    for (int i = 0; i < skewRightColors.length; i++) skewRightColors[i] = color(255);
    for (int i = 0; i < skewLeftColors.length; i++) skewLeftColors[i] = color(255);
  }

  Tiling(int gw, int gh, PatternPreset pp) {
    this(gw, gh);
    for (int idx = 0; idx < horizColors.length; idx++) {
      horizColors[idx] = pp.horiz[idx % pp.horiz.length];
    }
    for (int idx = 0; idx < skewRightColors.length; idx++) {
      skewRightColors[idx] = pp.skewRight[idx % pp.skewRight.length];
    }
    for (int idx = 0; idx < skewLeftColors.length; idx++) {
      // Map each array slot to the exact raw index that floorMod(s, skewLeftColors.length) produces
      int rawS = (idx < gh) ? idx : idx - skewLeftColors.length;
      skewLeftColors[idx] = pp.skewLeft[Math.floorMod(rawS, pp.skewLeft.length)];
    }
  }

  Tiling copy() {
    Tiling clone = new Tiling(gridWidth, gridHeight);
    arrayCopy(this.horizColors, clone.horizColors);
    arrayCopy(this.skewLeftColors, clone.skewLeftColors);
    arrayCopy(this.skewRightColors, clone.skewRightColors);
    return clone;
  }

}

ArrayList<Tiling> undoHistory = new ArrayList<Tiling>();

void saveUndoState() {
  undoHistory.add(constructTiling.copy());
  // Optional: cap history at 50 steps
  if (undoHistory.size() > 50) {
    undoHistory.remove(0);
  }
}

void undoConstruct() {
  if (!undoHistory.isEmpty()) {
    constructTiling = undoHistory.remove(undoHistory.size() - 1);
    applyTiling(constructTiling);
  }
}

void clearConstruct() {
  saveUndoState(); // Saves current work so Clear itself can be undone!
  constructTiling = new Tiling(GRID_SIZE, GRID_SIZE);
  applyTiling(constructTiling);
}
