// Sensor.h
#ifndef SENSOR_H
#define SENSOR_H

#include <Arduino.h>

extern const byte nitro[];
extern const byte phos[];
extern const byte pota[];
extern const byte ec[];
extern const byte ph[];
extern const byte tempHum[];

extern const byte RE;
extern const byte DE;

uint16_t nitrogen();
uint16_t phosphorus();
uint16_t potassium();
uint16_t electricalConductivity();
uint16_t potentialHydrogen();
uint16_t humidity();
uint16_t temperature();

#endif // SENSOR_H