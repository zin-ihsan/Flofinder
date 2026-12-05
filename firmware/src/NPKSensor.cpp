#include "NPKSensor.h"
#include <SoftwareSerial.h>

extern HardwareSerial mod;

// Simplified RS485 sensor reader
const byte nitro[] = {0x01, 0x03, 0x00, 0x1E, 0x00, 0x01, 0xE4, 0x0C};
const byte phos[] = {0x01, 0x03, 0x00, 0x1F, 0x00, 0x01, 0xB5, 0xCC};
const byte pota[] = {0x01, 0x03, 0x00, 0x20, 0x00, 0x01, 0x85, 0xC0};
const byte ec[] = {0x01, 0x03, 0x00, 0x15, 0x00, 0x01, 0x95, 0xce};
const byte ph[] = {0x01, 0x03, 0x00, 0x06, 0x00, 0x01, 0x64, 0x0b};
const byte hum[] = {0x01, 0x03, 0x00, 0x12, 0x00, 0x01, 0x24, 0x0F};
const byte temp[] = {0x01, 0x03, 0x00, 0x13, 0x00, 0x01, 0x75, 0xCF};

// Helper function for reading single register values (NPK, EC, pH)
uint16_t readSensor(const byte* command, byte commandSize) {
    byte values[8];
    
    // Set to transmit mode
    digitalWrite(DE, HIGH);
    digitalWrite(RE, HIGH);
    delay(10);
    
    // Send command
    if (mod.write(command, commandSize) == commandSize) {
        mod.flush();
        
        // Set to receive mode
        digitalWrite(DE, LOW);
        digitalWrite(RE, LOW);
        
        // Wait for response
        delay(100);
        
        // Read response
        for (byte i = 0; i < 7; i++) {
            if (mod.available()) {
                values[i] = mod.read();
            }
        }
    }
    
    mod.flush();
    
    // Extract the value from the response
    uint16_t result = (values[3] << 8) | values[4];
    return result;
}

uint16_t nitrogen() {
    return readSensor(nitro, sizeof(nitro));
}

uint16_t phosphorus() {
    return readSensor(phos, sizeof(phos));
}

uint16_t potassium() {
    return readSensor(pota, sizeof(pota));
}

uint16_t electricalConductivity() {
    return readSensor(ec, sizeof(ec));
}

uint16_t potentialHydrogen() {
    return readSensor(ph, sizeof(ph));
}

uint16_t humidity(){
    return readSensor(hum, sizeof(hum));
}

uint16_t temperature(){
    return readSensor(temp, sizeof(temp));
}