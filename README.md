# BeyondFieldServiceGPS

Per-tenant extension for Beyond Field Service. It decides which address of a service item line the
Mobile Service app navigates to:

1. **Latitude, Longitude** filled on the service item line: only the coordinates are sent (e.g. `51.5112, 7.4714`).
2. Otherwise the line's place of action from BeyondServiceItemTracking (`BYD SAT` address, post code, city, country).
3. Both empty: Mobile Service's own choice (the line's ship-to code, else the service order's ship-to address).

## Setup

Mobile Service Setup > **Address Repository** = `BeyondFieldServiceGPS`. With any other value nothing changes.

The field "Latitude, Longitude" is on the Service Item Lines list and on the Service Item Worksheet ("Place of Action").
It accepts `51.5112, 7.4714`, `51.5112,7.4714` or `51,5112; 7,4714` and stores the first form.

## Dependencies

BeyondMobileService, BeyondServiceItemTracking. Object IDs 54700..54709 (app), 54710..54720 (tests).
