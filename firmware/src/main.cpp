#include <Arduino.h>
#include <SoftwareSerial.h>
#include "NPKSensor.h"
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <BLEDevice.h>
#include <BLEUtils.h>
#include <BLEServer.h>
#include "reqModel.h"

LiquidCrystal_I2C lcd(0x27, 20, 4);

#define SERVICE_UUID "65a631cc-bc9a-4d4b-92ba-825aff29d294"
#define CHARACTERISTIC_UUID_TX "dee3a104-eed3-4a32-98f6-6171e9e29da6"
#define CHARACTERISTIC_UUID_RX "f5f95af9-4df3-44f6-b640-0c5f4803b362"

BLECharacteristic* pCharacteristic = nullptr;
BLECharacteristic* pCharacteristic2 = nullptr;

// RS485 CONTROL
const byte RE = 6;
const byte DE = 7;

// SENSOR POWER CONTROL (PIN 21 — JANGAN DIUBAH)
const int sensor =21;

HardwareSerial mod(2);

// Sensor values
int nit, pho, pot;
float elc, pha, temp, humid;

bool deviceConnected = false;
int i = 0;

float nit_mean = 0, pho_mean = 0, pot_mean = 0;
float elc_mean = 0, pha_mean = 0, temp_mean = 0, humid_mean = 0;

String predicted_class[] = {"Bit", "Cabai", "Selada", "Terong", "Tomat"};
String tanaman_prediksi = "None";


// BLE CALLBACK
class ServerCallbacks : public BLEServerCallbacks {
    void onConnect(BLEServer* pServer) override {
        deviceConnected = true;
        Serial.println("[BLE] Device connected !");
    }
    void onDisconnect(BLEServer* pServer) override {
        deviceConnected = false;
        Serial.println("[BLE] Device disconnected !");
        pServer->startAdvertising();
    }
};


// BLE INITIALIZATION
void BT_init() {
    Serial.println("[BLE] Initializing BLE...");

    BLEDevice::init("Flo Finder");
    BLEDevice::setMTU(247);

    BLEServer *pServer = BLEDevice::createServer();
    pServer->setCallbacks(new ServerCallbacks());

    BLEService *pService = pServer->createService(SERVICE_UUID);

    pCharacteristic = pService->createCharacteristic(
        CHARACTERISTIC_UUID_TX,
        BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY
    );

    pCharacteristic2 = pService->createCharacteristic(
        CHARACTERISTIC_UUID_RX,
        BLECharacteristic::PROPERTY_WRITE
    );

    pService->start();

    BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
    pAdvertising->addServiceUUID(SERVICE_UUID);
    pAdvertising->setScanResponse(true);
    pAdvertising->setMinPreferred(0x06);
    pAdvertising->setMinPreferred(0x12);

    BLEDevice::startAdvertising();
    Serial.println("[BLE] BLE ready and advertising!");
}


// SENSOR INITIALIZATION (PIN 21 DIPERTAHANKAN)
void sensor_init() {
    Serial.println("[SENSOR] Initializing sensor...");

    mod.begin(9600, SERIAL_8N1, 18, 17);

    pinMode(RE, OUTPUT);
    pinMode(DE, OUTPUT);
    pinMode(sensor, OUTPUT);    // PIN 21 DIPAKAI

    delay(1000);

    digitalWrite(DE, HIGH);
    digitalWrite(RE, HIGH);
    delay(10);

    mod.flush();

    digitalWrite(DE, LOW);
    digitalWrite(RE, LOW);

    digitalWrite(sensor, LOW);   // SENSOR ON

    nit = nitrogen();
    pho = phosphorus();
    pot = potassium();
    elc = electricalConductivity();
    pha = potentialHydrogen() / float(100);
    temp = temperature() / float(10);
    humid = humidity() / float(10);

    digitalWrite(sensor, HIGH); // SENSOR OFF (sesuai kode kamu)
    Serial.println("[SENSOR] Initialization done!");
}


void setup() {
    Serial.begin(115200);
    Serial.println("\n[SETUP] Starting setup...");

    Wire.begin(8, 9);
    lcd.init();
    lcd.backlight();
    lcd.setCursor(0, 0);
    lcd.print("Starting....");

    sensor_init();
    BT_init();

    Serial.println("[SETUP] Setup complete!");
}


void loop() {
    delay(250);
    nit = nitrogen();
    pho = phosphorus();
    pot = potassium();
    elc = electricalConductivity();
    pha = potentialHydrogen() ;
    temp = temperature();
    humid = humidity();

    if (nit == 0 && pho == 0 && pot == 0) {
        tanaman_prediksi = "None";
        nit_mean = pho_mean = pot_mean =
        elc_mean = pha_mean = temp_mean = humid_mean = 0;
        i = 0;
    } 
    else {

        nit_mean += nit;
        pho_mean += pho;
        pot_mean += pot;
        elc_mean += elc;
        pha_mean += pha;
        temp_mean += temp;
        humid_mean += humid;
        i++;

        if (i >= 10) {

            nit_mean /= 10;
            pho_mean /= 10;
            pot_mean /= 10;
            elc_mean /= 10;
            pha_mean /= 10;
            temp_mean /= 10;
            humid_mean /= 10;

            float input_data[] = {
                nit_mean, pho_mean, pot_mean,
                elc_mean, pha_mean, temp_mean, humid_mean
            };

            int class_index = predict(input_data);

            if (class_index >= 0 && class_index < 5)
                tanaman_prediksi = predicted_class[class_index];
            else
                tanaman_prediksi = "None";

            // BLE data
            String data =
                String(nit_mean,1)+","+String(pho_mean,1)+","+String(pot_mean,1)+","+
                String(elc_mean,1)+","+String(pha_mean,2)+","+String(temp_mean,1)+","+
                String(humid_mean,1)+","+tanaman_prediksi;

            if (deviceConnected) {
                pCharacteristic->setValue(data.c_str());
                pCharacteristic->notify();
                Serial.println("[BLE TX] " + data);
            }

            i = 0;
            nit_mean = pho_mean = pot_mean =
            elc_mean = pha_mean = temp_mean = humid_mean = 0;
        }
    }

    lcd.setCursor(0, 0);
    lcd.print("NPK:");
    lcd.print(nit);
    lcd.print("/");
    lcd.print(pho);
    lcd.print("/");
    lcd.print(pot);
    lcd.print("   ");

    lcd.setCursor(0, 1);
    lcd.print("pH:");
    lcd.print(pha /float(100), 1);
    lcd.print("     ");

    lcd.setCursor(10, 1);
    lcd.print(tanaman_prediksi);

    lcd.setCursor(0, 2);
    lcd.print("ELC:");
    lcd.print((int)elc/10);
    lcd.print("       ");

    lcd.setCursor(0, 3);
    lcd.print("T:");
    lcd.print(temp/float(10), 1);
    lcd.print("C H:");
    lcd.print(humid, 1);
    lcd.print("   ");
}
