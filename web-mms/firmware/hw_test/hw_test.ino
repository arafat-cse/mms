// SmartMMS hardware test: main firmware-er age wiring thik ache kina check koro.
// Serial Monitor 115200 baud. Prottek LED ekta ekta jole, buzzer beep dey,
// tarpor button chaple Serial-e lekha ashe ar green/red LED jole.

const uint8_t LEDS[] = {16, 17, 18, 19, 21, 22, 27, 14};
const char* NAMES[] = {"Compartment 1", "Compartment 2", "Compartment 3", "Compartment 4",
                       "Compartment 5", "Compartment 6", "Green", "Red"};
const uint8_t PIN_BUZZER = 23;
const uint8_t PIN_CONFIRM = 25;
const uint8_t PIN_SNOOZE = 26;
const uint8_t PIN_GREEN = 27;
const uint8_t PIN_RED = 14;

void runLedTest() {
  for (uint8_t i = 0; i < sizeof(LEDS); i++) {
    Serial.printf("%s LED (GPIO %u) jolche\n", NAMES[i], LEDS[i]);
    digitalWrite(LEDS[i], HIGH);
    delay(700);
    digitalWrite(LEDS[i], LOW);
  }
  Serial.println("Buzzer beep (GPIO 23)");
  digitalWrite(PIN_BUZZER, HIGH);
  delay(300);
  digitalWrite(PIN_BUZZER, LOW);
  Serial.println("Ekhon Confirm / Snooze chapo. Abar LED test: Serial-e 't' likhe Enter.");
}

void setup() {
  Serial.begin(115200);
  delay(500);
  for (uint8_t i = 0; i < sizeof(LEDS); i++) {
    pinMode(LEDS[i], OUTPUT);
    digitalWrite(LEDS[i], LOW);
  }
  pinMode(PIN_BUZZER, OUTPUT);
  digitalWrite(PIN_BUZZER, LOW);
  pinMode(PIN_CONFIRM, INPUT_PULLUP);
  pinMode(PIN_SNOOZE, INPUT_PULLUP);
  Serial.println("\n=== SmartMMS hardware test ===");
  runLedTest();
}

void loop() {
  static int lastC = HIGH, lastS = HIGH;
  int c = digitalRead(PIN_CONFIRM);
  int s = digitalRead(PIN_SNOOZE);
  if (c != lastC) {
    Serial.println(c == LOW ? "Confirm CHAPA hoyeche" : "Confirm chhere deya hoyeche");
    digitalWrite(PIN_GREEN, c == LOW ? HIGH : LOW);
    lastC = c;
  }
  if (s != lastS) {
    Serial.println(s == LOW ? "Snooze CHAPA hoyeche" : "Snooze chhere deya hoyeche");
    digitalWrite(PIN_RED, s == LOW ? HIGH : LOW);
    lastS = s;
  }
  if (Serial.available() && Serial.read() == 't') runLedTest();
  delay(20);
}
