#include <GxEPD2_BW.h>
#include <Fonts/FreeMonoBold9pt7b.h>
#include <ESP8266WiFi.h>
#include <WiFiManager.h>
#include <ESP8266HTTPClient.h>
#include <WiFiClientSecure.h>
#include <ArduinoJson.h>
#include <time.h>

#define EPD_CS   D8
#define EPD_DC   D2
#define EPD_RST  D1
#define EPD_BUSY D0

GxEPD2_BW<GxEPD2_290_T94_V2, GxEPD2_290_T94_V2::HEIGHT> display(
  GxEPD2_290_T94_V2(EPD_CS, EPD_DC, EPD_RST, EPD_BUSY)
);

#define MAX_ROWS   4
#define MAX_FIELDS 3
#define FIELD_LEN  19

// line, destination, time
char departures[MAX_ROWS][MAX_FIELDS][FIELD_LEN];

enum {
  FIELD_LINE = 0,
  FIELD_DEST = 1,
  FIELD_TIME = 2
};

int counter = 0;
int bootLogLine = 0;

const int LINE_HEIGHT = 16;

bool initTimeNTP()
{
  configTime("pool.ntp.org", "time.nist.gov", "de.pool.ntp.org");

  time_t now = time(nullptr);

  uint32_t start = millis();
  while (now < 946684800 && (millis() - start) < 15000) {
    delay(200);
    now = time(nullptr);
  }
  return (now >= 946684800);
}

void drawStaticLayout() {
  display.setRotation(1);
  display.setTextColor(GxEPD_BLACK);

  display.setFullWindow();
  display.firstPage();
  do {
    display.fillScreen(GxEPD_WHITE);

    display.setFont(&FreeMonoBold9pt7b);
    display.setCursor(0, 12);
    display.print("Nr.");

    display.setCursor(40, 12);
    display.print("Ziel");

    display.setCursor(220, 12);
    display.print("Abfahrt");

    display.drawLine(0, 16, display.width(), 16, GxEPD_BLACK);


  } while (display.nextPage());
}

void updateLines() {
  display.setRotation(1);
  display.setTextColor(GxEPD_BLACK);

  const int x = 0;
  const int y = 25;
  const int w = display.width();
  const int h = MAX_ROWS * 22;

  display.setPartialWindow(x, y, w, h);

  display.firstPage();
  do {
    display.fillRect(x, y, w, h, GxEPD_WHITE);
    display.setFont(&FreeMonoBold9pt7b);

    for (int r = 0; r < MAX_ROWS; r++) {
      int rowY = y + 17 + r * 22;

      display.setCursor(0, rowY);
      display.print(departures[r][FIELD_LINE]);

      display.setCursor(40, rowY);
      display.print(departures[r][FIELD_DEST]);

      int16_t tbx, tby;
      uint16_t tbw, tbh;
      display.getTextBounds(departures[r][FIELD_TIME], 0, 0, &tbx, &tby, &tbw, &tbh);
      display.setCursor(display.width() - tbw - 2, rowY);
      display.print(departures[r][FIELD_TIME]);
    }
  } while (display.nextPage());
}

long minutesFromNow(long realtimeDeparture, long now) {
  long diff = (realtimeDeparture - now) / 60;

  if (diff < 0) diff = 0;
  return diff;
}

void getDeparturesFromJson(JsonArray journeys, long now) {
  int rows = min((int)journeys.size(), MAX_ROWS);

  for (int i = 0; i < rows; i++) {
    JsonObject line = journeys[i];

    const char* lineNumber  = line["line"]["id"] | "";
    const char* destination = line["destination"] | "";

    bool canceled = line["canceled"] | false;
    long realtimeDeparture = line["departure"] | 0;

    snprintf(departures[i][FIELD_LINE], FIELD_LEN, "%s", lineNumber);
    snprintf(departures[i][FIELD_DEST], FIELD_LEN, "%s", destination);

    if (canceled) {
      snprintf(departures[i][FIELD_TIME], FIELD_LEN, "entfällt");
    } else if (now < 946684800) {
      snprintf(departures[i][FIELD_TIME], FIELD_LEN, "? min");
    } else {
      long mins = minutesFromNow(realtimeDeparture, now);
      snprintf(departures[i][FIELD_TIME], FIELD_LEN, "%ld min", mins);
    }
  }

  for (int i = rows; i < MAX_ROWS; i++) {
    departures[i][FIELD_LINE][0] = '\0';
    departures[i][FIELD_DEST][0] = '\0';
    departures[i][FIELD_TIME][0] = '\0';
  }
}

void getLines() {
  WiFiClientSecure client;
  client.setInsecure();

  HTTPClient http;
  const char* url = "https://www.rnv-online.de/rest/departure/2452";

  if (!http.begin(client, url)) {
    Serial.println("http.begin failed");
    return;
  }

  http.setFollowRedirects(HTTPC_STRICT_FOLLOW_REDIRECTS);
  http.addHeader("Accept", "application/json");
  http.addHeader("Accept-Encoding", "identity");
  http.useHTTP10(true);
  http.setTimeout(15000);

  int code = http.GET();

  if (code == HTTP_CODE_OK) {
    StaticJsonDocument<200> filter;
    filter["journeys"][0]["line"]["id"] = true;
    filter["journeys"][0]["destination"] = true;
    filter["journeys"][0]["departure"] = true;
    filter["journeys"][0]["canceled"] = true;

    DynamicJsonDocument doc(4096);

    DeserializationError err = deserializeJson(doc, http.getStream(), DeserializationOption::Filter(filter));

    if (err) {
      Serial.print("json parse failed: ");
      Serial.println(err.c_str());

      http.end();
      return;
    }

    JsonArray journeys = doc["journeys"].as<JsonArray>();

    long now = (long)time(nullptr);

    getDeparturesFromJson(journeys, now);
  }
  http.end();
}

void showStatus(const char* msg) {
  int y = bootLogLine * LINE_HEIGHT;
  display.setPartialWindow(0, y, display.width(), LINE_HEIGHT);
  display.firstPage();
  do {
    display.fillRect(0, y, display.width(), LINE_HEIGHT, GxEPD_WHITE);
    display.setCursor(0, y + 12);
    display.print(msg);
  } while (display.nextPage());
  bootLogLine++;
}

void setup() {
  Serial.begin(115200);
  display.init(115200);

  display.setRotation(1);
  display.setFont(&FreeMonoBold9pt7b);
  display.setTextColor(GxEPD_BLACK);

  display.setFullWindow();
  display.firstPage();
  do {
    display.fillScreen(GxEPD_WHITE);
  } while (display.nextPage());

  bootLogLine = 0;
  showStatus("booting...");
  showStatus("connecting wifi");

  WiFi.persistent(true);
  WiFi.mode(WIFI_STA);

  WiFiManager wm;
  wm.setConfigPortalTimeout(180);
  wm.setConnectTimeout(20);

  bool ok = wm.autoConnect("BahnDisplay-Setup");

  if (!ok) {
    Serial.println("wiFi connection failed");
    showStatus("wifi connection failed");
    ESP.restart();
  }
  Serial.println("wifi connected");

  showStatus("wifi connected");
  showStatus("syncing ntp");

  bool timeOk = initTimeNTP();
  Serial.println(timeOk ? "got ntp time" : "ntp time failed");

  showStatus(timeOk ? "got ntp time" : "ntp time failed");
  showStatus("boot complete!");
  delay(1500);

  drawStaticLayout();
  updateLines();
}

void loop() {
  getLines();
  updateLines();

  counter++;

  if (counter % 30 == 0) {
    drawStaticLayout();
    updateLines();
  }

  delay(30000);
}
