Label presetTitleLabel;
Label paletteTitleLabel;

abstract class UIElement {
  Point center;
  abstract void render();
  abstract boolean handleClick();
}

enum ButtonShape {
  CIRCLE_S, SQUARE_S, PILL;
}

class Button extends UIElement {
  ButtonShape shape;
  float size;
  float heightSize;
  color bgColor = 200;
  color hiColor = 255;
  color textColor = color(235);
  String text = "";
  boolean isSwatch = false;
  Runnable onClick = () -> {};

  Button(Point center, ButtonShape s) {
    this.center = center;
    this.shape = s;
    this.size = 28;
    this.heightSize = 28;
  }

  // Action button constructor (Undo, Clear)
  Button(Point center, String text, float w, float h, Runnable onClick) {
    this.center = center;
    this.bgColor = color(42, 45, 52, 230);
    this.hiColor = color(68, 73, 84, 245);
    this.textColor = color(235);
    this.text = text;
    this.size = w;
    this.heightSize = h;
    this.onClick = onClick;
    this.shape = ButtonShape.PILL;
  }

  // Color swatch constructor
  Button(Point center, color bgColor, float size, Runnable onClick) {
    this.center = center;
    this.bgColor = bgColor;
    this.hiColor = lerpColor(bgColor, color(255), 0.18);
    this.text = "";
    this.size = size;
    this.heightSize = size;
    this.onClick = onClick;
    this.shape = ButtonShape.CIRCLE_S;
    this.isSwatch = true;
  }

  boolean mouseOver() {
    if (shape == ButtonShape.CIRCLE_S) {
      float dx = center.x - mouseX;
      float dy = center.y - mouseY;
      float r = size / 2.0;
      return (dx * dx + dy * dy) < (r * r);
    } else {
      return abs(center.x - mouseX) < (size / 2.0) &&
             abs(center.y - mouseY) < (heightSize / 2.0);
    }
  }

  void render() {
    boolean hovered = mouseOver();
    pushStyle();

    if (shape == ButtonShape.CIRCLE_S) {
      ellipseMode(CENTER);
      // Active selection ring around the chosen color
      if (isSwatch && highlightedStripColor == bgColor) {
        noFill();
        stroke(255, 230);
        strokeWeight(2.5);
        ellipse(center.x, center.y, size + 8, size + 8);
      }
      stroke(255, hovered ? 220 : 110);
      strokeWeight(1.5);
      fill(hovered ? hiColor : bgColor);
      ellipse(center.x, center.y, size, size);
    } else if (shape == ButtonShape.PILL) {
      rectMode(CENTER);
      stroke(255, hovered ? 160 : 55);
      strokeWeight(1.2);
      fill(hovered ? hiColor : bgColor);
      rect(center.x, center.y, size, heightSize, 8);
    } else if (shape == ButtonShape.SQUARE_S) {
      rectMode(CENTER);
      fill(hovered ? hiColor : bgColor);
      rect(center.x, center.y, size, size);
    }

    if (text != null && !text.isEmpty()) {
      textSize(14);
      fill(textColor);
      textAlign(CENTER, CENTER);
      text(text, center.x, center.y - 1);
    }

    popStyle();
  }

  boolean handleClick() {
    if (mouseOver()) {
      this.onClick.run();
      return true;
    }
    return false;
  }
}

class Label extends UIElement {
  String text;
  color col;
  float size;
  int align;

  Label(Point center, String text, color col) {
    this(center, text, col, 13, CENTER);
  }

  Label(Point center, String text, color col, float size, int align) {
    this.center = center;
    this.text = text;
    this.col = col;
    this.size = size;
    this.align = align;
  }

  void render() {
    pushStyle();
    fill(col);
    textSize(size);
    textAlign(align, CENTER);
    text(text, center.x, center.y);
    popStyle();
  }

  boolean handleClick() { return false; }
}

class UIManager {
  ArrayList<UIElement> elements = new ArrayList<UIElement>();

  void render() {
    for (UIElement el : elements) {
      el.render();
    }
  }

  boolean handleClick() {
    for (UIElement el : elements) {
      if (el.handleClick()) return true;
    }
    return false;
  }

  void add(UIElement e) { elements.add(e); }
}

UIManager ConstructUI() {
  UIManager um = new UIManager();
  highlightedStripColor = currentPalette.A;

  // 1. Vertical column of smaller color swatches in the left margin
  float colX = 46;
  float startY = height / 2.0 - 66;
  float spacing = 44;
  float swatchSize = 28;

  color[] swatches = {
    currentPalette.A,
    currentPalette.B,
    currentPalette.C,
    currentPalette.bg
  };

  for (int i = 0; i < swatches.length; i++) {
    final color swatchCol = swatches[i];
    um.elements.add(new Button(
      new Point(colX, startY + i * spacing),
      swatchCol,
      swatchSize,
      () -> { highlightedStripColor = swatchCol; }
    ));
  }

  // 2. Compact Undo & Clear buttons in the bottom-right margin
  float btnW = 74;
  float btnH = 32;
  float rightX = width - 56;

  um.elements.add(new Button(
    new Point(rightX, height - 82),
    "Undo",
    btnW,
    btnH,
    () -> { undoConstruct(); }
  ));

  um.elements.add(new Button(
    new Point(rightX, height - 42),
    "Clear",
    btnW,
    btnH,
    () -> { clearConstruct(); }
  ));

  return um;
}


UIManager SlideshowUI() {
  UIManager um = new UIManager();

  float colX = 24;
  float spacing = 26;

  String[] controls = {
    "← →  Pattern",
    "↑ ↓  Palette",
    "T    Ruota",
    "R    Costruisci",
    "P    Guida",
    "S    Salva PNG"
  };

  float controlsStartY = height / 2.0 - ((controls.length - 1) * spacing) / 2.0 + 30;

  // Live title labels above the controls
  presetTitleLabel = new Label(
    new Point(colX, controlsStartY - 68),
    currentPreset.name,
    color(255),
    18,
    LEFT
  );

  paletteTitleLabel = new Label(
    new Point(colX, controlsStartY - 44),
    currentPalette.name,
    color(255, 175),
    13,
    LEFT
  );

  um.elements.add(presetTitleLabel);
  um.elements.add(paletteTitleLabel);

  // Keybind hints stacked below
  for (int i = 0; i < controls.length; i++) {
    um.elements.add(new Label(
      new Point(colX, controlsStartY + i * spacing),
      controls[i],
      color(255, 175),
      13,
      LEFT
    ));
  }

  return um;
}

