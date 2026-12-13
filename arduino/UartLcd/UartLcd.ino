#include <LiquidCrystal.h>

// Original LCD wiring: RS, E, D4, D5, D6, D7.
LiquidCrystal lcd(12, 11, 5, 4, 3, 2);
constexpr uint8_t WIDTH = 16;
char line[WIDTH];
uint8_t used = 0;

void showLine() {
  lcd.setCursor(0, 1);
  for (uint8_t i = 0; i < WIDTH; ++i) {
    lcd.write(static_cast<uint8_t>(i < used ? line[i] : ' '));
  }
  used = 0;
}

void setup() {
  // Original sketch used pin 6 PWM for an LCD-related control.
  // Contrast may instead be set with a potentiometer (see wiring guide).
  analogWrite(6, 75);
  lcd.begin(16, 2);
  lcd.clear();
  Serial.begin(9600);
  lcd.setCursor(0, 0);
  lcd.print(F("UART Ready"));
}

void loop() {
  while (Serial.available() > 0) {
    const char c = static_cast<char>(Serial.read());
    if (c == '\r') continue;
    if (c == '\n') {
      showLine();
    } else if (used < WIDTH && c >= 32 && c <= 126) {
      line[used++] = c;
    }
    // Extra characters beyond 16 are discarded until the next newline.
  }
}
