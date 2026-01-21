#include <ESP8266WiFi.h>
#include <WiFiManager.h>
#include <ESP8266HTTPClient.h>
#include <ESP8266mDNS.h>
#include <ESP8266WebServer.h>
#include <WiFiUdp.h>
#include <GxEPD2_BW.h>
#include <Fonts/FreeMonoBold9pt7b.h>

#define EPD_CS   D8
#define EPD_DC   D2
#define EPD_RST  D1
#define EPD_BUSY D0

GxEPD2_BW<GxEPD2_290_T94_V2, GxEPD2_290_T94_V2::HEIGHT> display(
  GxEPD2_290_T94_V2(EPD_CS, EPD_DC, EPD_RST, EPD_BUSY)
);

const char* host = "bahn-display";
ESP8266WebServer server(80);
WiFiUDP udp;
const int UDP_PORT = 5000;

#define LED_PIN 2

void showWaitingScreen() {
  IPAddress ip = WiFi.localIP();
  String ipStr = ip.toString();

  display.firstPage();
  do {
    display.fillScreen(GxEPD_WHITE);

    display.setCursor(0, 20);
    display.print("Waiting for connection...");

    display.setCursor(0, 40);
    display.print("ip:");

    display.setCursor(30, 40);
    display.print(ipStr);

  } while (display.nextPage());
}

void setup() {
  Serial.begin(115200);
  delay(500);
  
  display.init(115200);

  display.setRotation(1);
  display.setFont(&FreeMonoBold9pt7b);
  display.setTextColor(GxEPD_BLACK);

  display.firstPage();
  do {
    display.fillScreen(GxEPD_WHITE);
    display.setCursor(0, 10);
    display.print("Starting...");
  } while (display.nextPage());

  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, HIGH);

  WiFi.persistent(true);
  WiFi.mode(WIFI_STA);

  WiFiManager wm;

  
  wm.setConfigPortalTimeout(180); // portal stays up 3 minutes
  wm.setConnectTimeout(20);

  // If it can't connect starts an AP named BahnDisplay-Setup
  bool ok = wm.autoConnect("BahnDisplay-Setup");

  if (!ok) {
    // Failed to configure in time -> reboot and try again
    ESP.restart();
  }

  // Connected
  digitalWrite(LED_PIN, HIGH);

  delay(2000);

  MDNS.begin(host);
  
  server.on("/ping", HTTP_GET, []() { server.send(200, "text/plain", "ok"); });
  server.begin();

  if (MDNS.begin(host)) {
    MDNS.addService("http", "tcp", 80);
  }

  // Start UDP for broadcast discovery
  udp.begin(UDP_PORT);
  showWaitingScreen();
}

void loop() {
  server.handleClient();
  MDNS.update();

  // handle UDP discovery requests
  int packetSize = udp.parsePacket();
  if (packetSize) {
    char packet[64];
    int len = udp.read(packet, sizeof(packet) - 1);
    if (len > 0) {
      packet[len] = '\0';
      if (strcmp(packet, "BAHN_DISPLAY_DISCOVER") == 0) {
        // Respond with ip
        String response = "BAHN_DISPLAY:" + WiFi.localIP().toString() + ":80";
        udp.beginPacket(udp.remoteIP(), udp.remotePort());
        udp.write(response.c_str());
        udp.endPacket();

        display.firstPage();
        do {
          display.fillScreen(GxEPD_WHITE);
          display.setCursor(0, 10);
          display.print("Connected");
        } while (display.nextPage());
            }
    }
  }
}
