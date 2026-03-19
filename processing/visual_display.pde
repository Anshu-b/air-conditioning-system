import processing.serial.*;

// ─── Serial & Data ───────────────────────────────────────────────
Serial myPort;

float temperature;
float humidity;
int   fanState;
boolean autoMode = true;

float threshold = 70;
float realTemp  = 76.1;

// ─── Graph State ─────────────────────────────────────────────────
float xPos        = 0;
float prevTempY, prevHumY, prevRealY;
float prevThreshY = -1;
boolean firstPoint = true;

// ─── Layout Constants ────────────────────────────────────────────
final int HUD_W   = 220;
final int PAD     = 10;
final int GRAPH_X = HUD_W + 40;
final int GRAPH_W = 800 - GRAPH_X - 40;

// ─────────────────────────────────────────────────────────────────
void setup() {
  size(800, 400);
  println(Serial.list());
  myPort = new Serial(this, "/dev/cu.usbmodem1301", 9600);
  myPort.bufferUntil('\n');
}

// ─────────────────────────────────────────────────────────────────
void draw() {

  // ── 1. Background (only reset at sweep start) ─────────────────
  if (xPos == 0) {
    background(15, 17, 26);
    prevThreshY = -1;
  }

  // ── 2. Map values to graph coordinates ────────────────────────
  float gx     = GRAPH_X + (xPos / (float)width * GRAPH_W);
  float gxPrev = GRAPH_X + ((xPos - 1.0) / (float)width * GRAPH_W);

  float tempY   = map(temperature, 65, 85, height - PAD, PAD);
  float humY    = map(humidity,     0, 100, height - PAD, PAD);
  float realY   = map(realTemp,    65, 85, height - PAD, PAD);
  float threshY = map(threshold,   65, 85, height - PAD, PAD);

  // ── 3. Erase old threshold line, draw new one ─────────────────
  if (prevThreshY >= 0) {
    stroke(15, 17, 26);
    strokeWeight(3);
    line(GRAPH_X, prevThreshY, GRAPH_X + GRAPH_W, prevThreshY);
  }
  stroke(255, 200, 0);
  strokeWeight(2);
  line(GRAPH_X, threshY, GRAPH_X + GRAPH_W, threshY);
  prevThreshY = threshY;

  // ── 4. Graph lines ────────────────────────────────────────────
  if (!firstPoint) {

    // Humidity
    stroke(80, 160, 255);
    strokeWeight(1.5);
    line(gxPrev, prevHumY, gx, humY);

    // Real temperature
    stroke(200, 100, 255);
    strokeWeight(2);
    line(gxPrev, prevRealY, gx, realY);

    // Sensor temperature
    stroke(0, 255, 120);
    strokeWeight(2.5);
    line(gxPrev, prevTempY, gx, tempY);

    // Fan indicator
    if (fanState == 1) {
      stroke(255, 60, 60, 80);
      strokeWeight(1);
      line(gx, PAD, gx, height - PAD);
    }
  }

  // ── 5. Axes ───────────────────────────────────────────────────
  drawAxes(threshY);

  // ── 6. HUD ───────────────────────────────────────────────────
  drawHUD();

  // ── 7. Advance state ─────────────────────────────────────────
  prevTempY  = tempY;
  prevHumY   = humY;
  prevRealY  = realY;
  firstPoint = false;

  xPos++;
  if (xPos > width) {
    xPos        = 0;
    firstPoint  = true;
    prevThreshY = -1;
  }
}

// ─── HUD Panel ───────────────────────────────────────────────────
void drawHUD() {
  noStroke();
  fill(15, 17, 26, 255);
  rect(0, 0, HUD_W, height);

  // Fan state accent bar
  fill(fanState == 1 ? color(255, 60, 60) : color(60, 160, 255));
  rect(0, 0, 4, height);

  // Mode badge
  noStroke();
  fill(autoMode ? color(0, 180, 120) : color(255, 120, 60));
  rect(PAD + 6, PAD, 110, 20, 4);
  fill(255);
  textSize(11);
  textAlign(CENTER, CENTER);
  text(autoMode ? "AUTO MODE" : "MANUAL OFF", PAD + 61, PAD + 10);
  textAlign(LEFT);

  // HUD values
  int y     = 44;
  int lineH = 36;

  hudLabel("SENSOR TEMP", temperature + " °F", color(0, 255, 120),  y); y += lineH;
  hudLabel("REAL TEMP",   realTemp    + " °F", color(200, 100, 255), y); y += lineH;
  hudLabel("HUMIDITY",    humidity    + " %",  color(80, 160, 255),  y); y += lineH;
  hudLabel("FAN",         fanState == 1 ? "ON" : "OFF",
                          fanState == 1 ? color(255, 80, 80) : color(120, 200, 255), y); y += lineH;
  hudLabel("THRESHOLD",   threshold   + " °F", color(255, 200, 0),   y);

  // Legend
  int ly = height - 85;
  textSize(11);
  fill(60);            text("────────────────", PAD,     ly); ly += 16;
  fill(0, 255, 120);   text("● Sensor Temp",   PAD + 6, ly); ly += 16;
  fill(200, 100, 255); text("● Real Temp",     PAD + 6, ly); ly += 16;
  fill(80, 160, 255);  text("● Humidity",      PAD + 6, ly); ly += 16;
  fill(255, 200, 0);   text("─ Threshold",     PAD + 6, ly);
}

void hudLabel(String label, String val, color col, int y) {
  fill(120);
  textSize(10);
  text(label, PAD + 6, y);
  fill(col);
  textSize(15);
  text(val, PAD + 6, y + 14);
}

// ─── Axes ────────────────────────────────────────────────────────
void drawAxes(float threshY) {
  int ax = GRAPH_X - 6;
  int rx = GRAPH_X + GRAPH_W + 6;

  textSize(11);

  textAlign(RIGHT);
  fill(180);
  text("85°", ax, PAD + 6);
  text("75°", ax, height / 2 + 4);
  text("65°", ax, height - PAD);
  fill(255, 200, 0);
  text(int(threshold) + "°", ax, threshY + 4);

  textAlign(LEFT);
  fill(80, 160, 255);
  text("100%", rx, PAD + 6);
  text(" 50%", rx, height / 2 + 4);
  text("  0%", rx, height - PAD);

  textAlign(LEFT);
}

// ─────────────────────────────────────────────────────────────────
void serialEvent(Serial port) {
  String data = port.readStringUntil('\n');
  if (data == null) return;

  data = trim(data);
  String[] values = split(data, ',');

  if (values.length >= 3) {
    temperature = float(values[0]);
    humidity    = float(values[1]);
    fanState    = int(values[2]);

    if (values.length >= 4) {
      autoMode = int(values[3]) == 1;
      println("autoMode: " + autoMode + " raw: " + values[3]);
    }
  }
}

// ─────────────────────────────────────────────────────────────────
void keyPressed() {
  switch (key) {
    case 'r':
      xPos        = 0;
      firstPoint  = true;
      prevThreshY = -1;
      background(15, 17, 26);
      break;

    case 't':
      threshold++;
      myPort.write("T");
      break;

    case 'g':
      threshold--;
      myPort.write("G");
      break;
  }
}
