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

The same field is on the Service Item Card (and, hidden by default, on the Service Item List). When a service item is
entered on a service item line, the line takes over the service item's coordinates. A service item without coordinates
clears only coordinates that came from the previous service item; coordinates typed on the line stay.

## Dependencies

BeyondMobileService, BeyondServiceItemTracking. Object IDs 54700..54709 (app), 54710..54720 (tests).
