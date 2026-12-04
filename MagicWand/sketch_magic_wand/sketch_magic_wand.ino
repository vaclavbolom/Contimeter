// ESP32-C3 Super Mini
// Board: "ESP32C3 Dev Module", USB CDC On Boot: "Enabled"

#include "ButtonGestures.h"

const int UV_PIN = 1;  // External UV driver, active HIGH
const int BUTTON_PIN = 5;  // Button between GPIO and GND
const int R_PIN = 2;
const int G_PIN = 3;
const int B_PIN = 4;
const int TEST_PIN = 8;

const uint32_t DEBOUNCE_MS = 20;
const uint32_t SHORT_PRESS_MAX_MS = 150;
const uint32_t MORSE_DOT_MS = 300;
const uint32_t MORSE_DASH_MS = 3 * MORSE_DOT_MS;
const uint32_t MORSE_LETTER_GAP_MS = 5 * MORSE_DOT_MS;
const uint32_t MORSE_TOLERANCE_MS = 320;
const uint32_t MORSE_SEQUENCE_GAP_MS = 700;
const uint32_t COLOR_HOLD_MS = 5000;
const uint32_t COLOR_STEP_MS = 5;
const char MORSE_NAME[] = "STEPANKA";

bool colorCycling = false;
bool rgbEnabled = false;
bool manualMode = false;
bool lastButtonPressed = false;
bool serialWasConnected = false;
uint32_t buttonChangedAt = 0;
uint16_t colorStep = 510;
uint32_t colorChangedAt = 0;
uint8_t selectedRed = 0;
uint8_t selectedGreen = 255;
uint8_t selectedBlue = 0;

const char* const MORSE_ALPHABET[] = {
  ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---",
  "-.-", ".-..", "--", "-.", "---", ".--.", "--.-", ".-.", "...", "-",
  "..-", "...-", ".--", "-..-", "-.--", "--.."
};
bool morseActive = false;
bool morseLit = false;
const char* morseText = MORSE_NAME;
size_t morseLetter = 0;
size_t morseSymbol = 0;
uint32_t morseChangedAt = 0;
uint32_t morseDuration = 0;

void setRgb(uint8_t red, uint8_t green, uint8_t blue) {
  analogWrite(R_PIN, red);
  analogWrite(G_PIN, green);
  analogWrite(B_PIN, blue);
}

void showSelectedColor() {
  setRgb(selectedRed, selectedGreen, selectedBlue);
}

void restoreRgb() {
  if (rgbEnabled) {
    showSelectedColor();
  } else {
    setRgb(0, 0, 0);
  }
}

void stopMorse() {
  morseActive = false;
  morseLit = false;
  restoreRgb();
}

void allOff() {
  manualMode = false;
  colorCycling = false;
  rgbEnabled = false;
  stopMorse();
  digitalWrite(UV_PIN, LOW);
  digitalWrite(TEST_PIN, LOW);
  Serial.println("All LEDs off");
}

void uvOn() {
  stopMorse();
  digitalWrite(UV_PIN, HIGH);
  Serial.println("UV on");
}

void startColors() {
  stopMorse();
  rgbEnabled = true;
  colorCycling = true;
  colorChangedAt = millis();
  showSelectedColor();
  Serial.println("Selecting RGB color");
}

void holdReleased() {
  if (colorCycling) {
    colorCycling = false;
    Serial.println("RGB color selected");
  }
}

// Cycle waypoints; the magenta -> white -> red part mixes all three channels.
const uint8_t COLOR_WAYPOINTS[][3] = {
  {255, 0, 0},      // red
  {255, 255, 0},    // yellow
  {0, 255, 0},      // green
  {0, 255, 255},    // cyan
  {0, 0, 255},      // blue
  {255, 0, 255},    // magenta
  {255, 255, 255},  // white
};
const uint16_t COLOR_SEGMENT_STEPS = 255;
const uint16_t COLOR_WAYPOINT_COUNT =
    sizeof(COLOR_WAYPOINTS) / sizeof(COLOR_WAYPOINTS[0]);
const uint16_t COLOR_CYCLE_STEPS = COLOR_WAYPOINT_COUNT * COLOR_SEGMENT_STEPS;

uint8_t blendChannel(uint8_t from, uint8_t to, uint16_t position) {
  return from + (static_cast<int16_t>(to) - from) * position /
                    static_cast<int16_t>(COLOR_SEGMENT_STEPS);
}

void updateColors(uint32_t now) {
  const uint32_t steps = (now - colorChangedAt) / COLOR_STEP_MS;
  if (!colorCycling || steps == 0) {
    return;
  }
  colorChangedAt += steps * COLOR_STEP_MS;
  colorStep = (colorStep + steps % COLOR_CYCLE_STEPS) % COLOR_CYCLE_STEPS;
  const uint16_t segment = colorStep / COLOR_SEGMENT_STEPS;
  const uint16_t position = colorStep % COLOR_SEGMENT_STEPS;
  const uint8_t* from = COLOR_WAYPOINTS[segment];
  const uint8_t* to = COLOR_WAYPOINTS[(segment + 1) % COLOR_WAYPOINT_COUNT];
  selectedRed = blendChannel(from[0], to[0], position);
  selectedGreen = blendChannel(from[1], to[1], position);
  selectedBlue = blendChannel(from[2], to[2], position);
  showSelectedColor();
}

char currentMorseSymbol() {
  return MORSE_ALPHABET[morseText[morseLetter] - 'A'][morseSymbol];
}

void lightMorseSymbol() {
  morseLit = true;
  morseDuration = currentMorseSymbol() == '.' ? MORSE_DOT_MS : MORSE_DASH_MS;
  showSelectedColor();
}

void startMorse(const char* text) {
  for (size_t i = 0; text[i]; ++i) {
    if (text[i] < 'A' || text[i] > 'Z') {
      Serial.println("Cannot transmit Morse: use uppercase A-Z only");
      return;
    }
  }
  if (!text[0]) {
    Serial.println("Cannot transmit empty Morse text");
    return;
  }
  colorCycling = false;
  morseActive = true;
  morseText = text;
  morseLetter = 0;
  morseSymbol = 0;
  morseChangedAt = millis();
  lightMorseSymbol();
  Serial.print("Transmitting ");
  Serial.println(text);
}

void transmitName() {
  startMorse(MORSE_NAME);
}

void startManualMode() {
  manualMode = true;
  rgbEnabled = false;
  startMorse("M");
  Serial.println("Manual mode on");
}

void updateMorse(uint32_t now) {
  while (morseActive && now - morseChangedAt >= morseDuration) {
    morseChangedAt += morseDuration;
    if (!morseLit) {
      if (!morseText[morseLetter]) {
        stopMorse();
        Serial.println("Morse transmission complete");
        continue;
      }
      lightMorseSymbol();
      continue;
    }
    morseLit = false;
    setRgb(0, 0, 0);
    ++morseSymbol;
    if (currentMorseSymbol()) {
      morseDuration = MORSE_DOT_MS;
    } else {
      ++morseLetter;
      morseSymbol = 0;
      morseDuration = morseText[morseLetter] ? MORSE_LETTER_GAP_MS
                                            : 3 * MORSE_DOT_MS;
    }
  }
}

const ButtonGestures::Timing GESTURE_TIMING = {
  DEBOUNCE_MS, SHORT_PRESS_MAX_MS, MORSE_DOT_MS, MORSE_DASH_MS,
  MORSE_TOLERANCE_MS, MORSE_SEQUENCE_GAP_MS
};
const ButtonGestures::Hold HOLD_GESTURES[] = {
  {COLOR_HOLD_MS, startColors}
};
const ButtonGestures::Sequence MORSE_GESTURES[] = {
  {"...", transmitName},
  {"-", uvOn},
  {"--", startManualMode}
};
ButtonGestures button(
  GESTURE_TIMING,
  HOLD_GESTURES, sizeof(HOLD_GESTURES) / sizeof(HOLD_GESTURES[0]),
  MORSE_GESTURES, sizeof(MORSE_GESTURES) / sizeof(MORSE_GESTURES[0]),
  allOff, holdReleased
);
ButtonGestures manualButton(GESTURE_TIMING, nullptr, 0, nullptr, 0,
                            allOff, nullptr);

void printStartupStatus() {
  Serial.println("Magic wand activated");
  Serial.println("Startup: all LEDs initialized off");
}

void updateSerial() {
  const bool connected = static_cast<bool>(Serial);
  if (connected && !serialWasConnected) {
    printStartupStatus();
  }
  serialWasConnected = connected;
  if (connected && Serial.available() > 0 && Serial.read() == '?') {
    printStartupStatus();
  }
}

void setup() {
  Serial.begin(115200);
  Serial.println("Activating magic wand");
  pinMode(UV_PIN, OUTPUT);
  pinMode(R_PIN, OUTPUT);
  pinMode(G_PIN, OUTPUT);
  pinMode(B_PIN, OUTPUT);
  pinMode(TEST_PIN, OUTPUT);
  pinMode(BUTTON_PIN, INPUT_PULLUP);

  allOff();
}

void loop() {
  const bool pressed = digitalRead(BUTTON_PIN) == LOW;
  const uint32_t now = millis();
  if (pressed != lastButtonPressed) {
    lastButtonPressed = pressed;
    buttonChangedAt = now;
  }
  const bool wasManual = manualMode;
  if (!manualMode) {
    button.update(pressed, now);
  }
  if (manualMode) {
    if (!wasManual) {
      manualButton = ButtonGestures(GESTURE_TIMING, nullptr, 0, nullptr, 0,
                                    allOff, nullptr);
      if (pressed) {
        manualButton.update(true, buttonChangedAt);
      }
    }
    manualButton.update(pressed, now);
    if (!manualMode) {
      button = ButtonGestures(
          GESTURE_TIMING,
          HOLD_GESTURES, sizeof(HOLD_GESTURES) / sizeof(HOLD_GESTURES[0]),
          MORSE_GESTURES, sizeof(MORSE_GESTURES) / sizeof(MORSE_GESTURES[0]),
          allOff, holdReleased);
    } else if (manualButton.isPressed()) {
      if (morseActive) {
        stopMorse();
      }
      showSelectedColor();
    } else if (morseActive) {
      updateMorse(now);
    } else {
      setRgb(0, 0, 0);
    }
  } else {
    updateColors(now);
    updateMorse(now);
  }
  updateSerial();
}
