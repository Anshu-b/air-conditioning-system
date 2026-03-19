#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <DHT.h>

/* LCD */
LiquidCrystal_I2C lcd(0x27, 16, 2);

/* DHT sensor */
#define DHTPIN 2
#define DHTTYPE DHT11
DHT dht(DHTPIN, DHTTYPE);

/* Motor driver */
#define ENABLE 5
#define DIRA 3
#define DIRB 4

/* Button */
#define BUTTON_PIN 6

float thresholdF = 70.0;

unsigned long lastMeasurement = 0;

/* Button debounce variables */
int buttonState;
int lastButtonReading = HIGH;
unsigned long lastDebounceTime = 0;
const unsigned long debounceDelay = 50;

/* Mode control */
bool autoMode = true;

void setup()
{
  Serial.begin(9600);

  lcd.init();
  lcd.backlight();

  lcd.setCursor(0,0);
  lcd.print("System Start");
  delay(2000);
  lcd.clear();

  dht.begin();

  pinMode(ENABLE, OUTPUT);
  pinMode(DIRA, OUTPUT);
  pinMode(DIRB, OUTPUT);

  pinMode(BUTTON_PIN, INPUT_PULLUP);

  digitalWrite(ENABLE, LOW);
}

void loop()
{

  /* -------- BUTTON HANDLING WITH DEBOUNCE -------- */

  int reading = digitalRead(BUTTON_PIN);

  if (reading != lastButtonReading)
  {
    lastDebounceTime = millis();
  }

  if ((millis() - lastDebounceTime) > debounceDelay)
  {
    if (reading != buttonState)
    {
      buttonState = reading;

      if (buttonState == LOW)
      {
        autoMode = !autoMode;
      }
    }
  }

  lastButtonReading = reading;


  /* -------- RECEIVE COMMANDS FROM PROCESSING -------- */

  if (Serial.available() > 0)
  {
    char command = Serial.read();

    if(command == 'T')
      thresholdF += 1;

    if(command == 'G')
      thresholdF -= 1;
  }


  /* -------- SENSOR READ EVERY 3 SECONDS -------- */

  if(millis() - lastMeasurement > 3000)
  {
    float tempF = dht.readTemperature(true);
    float humidity = dht.readHumidity();

    if(isnan(tempF) || isnan(humidity))
    {
      return;
    }

    /* -------- DETERMINE FAN STATE -------- */

    int fanState = 0;

    if(autoMode && tempF > thresholdF)
      fanState = 1;


    /* -------- SEND DATA TO PROCESSING -------- */

    Serial.print(tempF);
    Serial.print(",");
    Serial.print(humidity);
    Serial.print(",");
    Serial.print(fanState);
    Serial.print(",");
    Serial.println(autoMode ? 1 : 0);  // only ONE println at the very end


    /* -------- LCD DISPLAY -------- */

    lcd.clear();

    lcd.setCursor(0,0);
    lcd.print("T:");
    lcd.print(tempF,1);
    lcd.print("F");

    lcd.setCursor(9,0);
    lcd.print("H:");
    lcd.print(humidity,0);
    lcd.print("%");

    lcd.setCursor(0,1);
    lcd.print("Th:");
    lcd.print(thresholdF,0);
    lcd.print("F ");


    /* -------- MOTOR CONTROL -------- */

    if(fanState == 1)
    {
      digitalWrite(DIRA, HIGH);
      digitalWrite(DIRB, LOW);
      analogWrite(ENABLE, 255);

      lcd.print("ON");
    }
    else
    {
      digitalWrite(ENABLE, LOW);

      lcd.print("OFF");
    }

    lastMeasurement = millis();
  }
}