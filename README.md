# RideShare — Authentication Flow (Splash → Select Role)

Flutter screens for: **Splash Screen, Onboarding (1-3), Login, Sign Up, Select Role**,
built with **GetX** state management and **Firebase Auth + Firestore**.

## Setup

⚠️ **The project will not compile until step 2 is done.** `main.dart` imports
`firebase_options.dart`, which does not exist in this zip — it contains your
own Firebase project's keys, which only you can generate.

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Connect Firebase** (one-time, per project) — **do this before running the app**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   - Pick/create your Firebase project.
   - **Select every platform you plan to run on — Web included**, if you're
     testing with `flutter run -d chrome`. This is the step that was missing
     and caused: `"FirebaseOptions cannot be null when creating the default app"`.
   - This generates `lib/firebase_options.dart` automatically — nothing to
     hand-edit, `main.dart` already imports and uses it.

3. **Enable in Firebase Console**
   - Authentication → Sign-in method → enable **Email/Password** and **Google**.
   - Firestore Database → create in production/test mode → add a `users` collection
     (created automatically on first sign up, but the collection needs Firestore enabled).

4. **Google Sign-In (Android)**: add your SHA-1 fingerprint to the Firebase project
   settings, or Google Sign-In will fail silently.

5. **Run**
   ```bash
   flutter run
   ```

## Structure

```
lib/
 ├─ main.dart                     # Firebase init + GetMaterialApp
 ├─ routes/
 │   ├─ app_routes.dart           # route name constants
 │   └─ app_pages.dart            # GetPage bindings
 ├─ controllers/
 │   ├─ auth_controller.dart      # login/signup/google/role selection logic
 │   └─ onboarding_controller.dart
 ├─ services/
 │   └─ firebase_auth_service.dart # all Firebase Auth + Firestore calls
 ├─ screens/
 │   ├─ splash/splash_screen.dart
 │   ├─ onboarding/onboarding_screen.dart   # 3 slides in one PageView
 │   └─ auth/
 │       ├─ login_screen.dart
 │       ├─ signup_screen.dart
 │       └─ select_role_screen.dart
 ├─ widgets/
 │   ├─ app_text_field.dart
 │   └─ social_login_button.dart
 └─ utils/
     ├─ app_colors.dart
     └─ responsive.dart           # Responsive.w() / h() / sp() helpers
```

## Flow

`Splash` → `Onboarding (3 slides)` → `Login` ⇄ `Sign Up` → `Select Role`
→ saves role (`rider`/`driver`) to Firestore `users/{uid}` and routes onward.

---

## Rider Module (Free Map Stack — No Google Maps)

Screens: **Rider Home → Search Ride → Search Result → Ride Details → Book Ride
→ Booking Confirmation → Ride Tracking → Chat → Ride History → Rate Driver**

Instead of `google_maps_flutter` (which needs a billing-enabled Google Cloud
project and an API key), this module uses a fully free stack:

| Need                          | Package/Service                         | Cost |
|-------------------------------|------------------------------------------|------|
| Map tiles / rendering          | `flutter_map` + OpenStreetMap tiles      | Free |
| Live GPS position              | `geolocator`                              | Free |
| Address ⇄ coordinates          | OpenStreetMap **Nominatim** (reverse)     | Free |
| Destination search/autocomplete| OpenStreetMap **Nominatim** API          | Free (public, rate-limited) |

### New files added
```
lib/models/
 ├─ ride_model.dart          # RideModel, GeoPoint2, RideStatus
 └─ place_model.dart         # PlaceResult (Nominatim), AvailableRide

lib/services/
 ├─ location_service.dart    # GPS permission, live stream, reverse geocode, place search
 └─ ride_service.dart        # Firestore: request/track/cancel rides, chat, ratings, history

lib/controllers/
 ├─ location_controller.dart # Reactive current location + live stream
 └─ ride_controller.dart     # Destination search (debounced), booking flow

lib/widgets/
 ├─ osm_map_view.dart        # Free map widget (drop-in Google Maps replacement)
 └─ rider_bottom_nav.dart

lib/screens/rider/
 ├─ rider_home_screen.dart
 ├─ search_ride_screen.dart
 ├─ search_result_screen.dart
 ├─ ride_details_screen.dart
 ├─ book_ride_screen.dart
 ├─ booking_confirmation_screen.dart
 ├─ ride_tracking_screen.dart   # Live driver location via Firestore stream
 ├─ chat_screen.dart            # Real-time messages (rides/{id}/messages)
 ├─ ride_history_screen.dart
 └─ rate_driver_screen.dart
```

### Required native permissions (add these manually — not auto-generated)

**Android** — `android/app/src/main/AndroidManifest.xml`, inside `<manifest>`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

**iOS** — `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>RideShare needs your location to find nearby rides and track your trip.</string>
```

### Firestore structure used by this module
```
rides/{rideId}
  riderId, driverId, pickup{lat,lng,address}, dropoff{lat,lng,address},
  status ("requested"|"accepted"|"ongoing"|"completed"|"cancelled"),
  fare, seats, rideDate, driverLat, driverLng, driverName, driverRating
  └─ messages/{messageId}   # senderId, text, timestamp

driverPostedRides/{id}      # populated by the Driver Module (built separately)
  driverId, driverName, driverRating, fromCity, toCity, departureTime,
  price, seatsAvailable, status
```

Live tracking works by having the **driver's app** periodically write its
`driverLat`/`driverLng` to the ride document (e.g. every 5–10s via
`geolocator`'s position stream) — the rider's `RideTrackingScreen` already
listens for that via `streamRide()` and moves the map marker automatically.

### Nominatim usage note
Nominatim's public endpoint is free but has a fair-use policy (max ~1
request/second, must send a descriptive `User-Agent`, no heavy production
traffic). For a production app with real scale, either self-host Nominatim
or switch to another provider — the `LocationService.searchPlaces()` method
is the only place that would need to change.

---

## Driver Module (screens 20-29)

Screens: **Driver Dashboard → Offer a Ride → My Posted Rides → Ride Requests
→ Passenger Details → Request Accepted → Trip Details (Start Ride) →
Live Tracking (Driver) → Trip Summary (End Ride) → Earnings**

### New files
```
lib/models/
 └─ posted_ride_model.dart      # PostedRideModel, PostedRideStatus

lib/services/
 └─ driver_service.dart         # publish/cancel rides, accept/reject requests,
                                  # start/end trip, live location broadcast, earnings

lib/controllers/
 ├─ driver_controller.dart      # online/offline toggle, earnings summary (dashboard)
 └─ offer_ride_controller.dart  # Offer Ride form state incl. free place search

lib/widgets/
 └─ driver_bottom_nav.dart

lib/screens/driver/
 ├─ driver_dashboard_screen.dart
 ├─ offer_ride_screen.dart
 ├─ my_posted_rides_screen.dart
 ├─ ride_requests_screen.dart
 ├─ passenger_details_screen.dart
 ├─ accept_reject_screen.dart      # "Request Accepted!" confirmation
 ├─ start_ride_screen.dart         # trip details before departure
 ├─ live_tracking_driver_screen.dart  # broadcasts live GPS every position update
 ├─ end_ride_screen.dart           # trip summary + marks ride completed
 └─ earnings_screen.dart           # custom bar chart (no charting package needed)
```

### How live tracking connects Rider ↔ Driver
1. Rider requests a ride → Firestore `rides/{id}` doc created with `status: "requested"`.
2. Driver sees it on **Ride Requests**, taps **Accept** → `driverId` is set, `status: "accepted"`.
3. Driver opens **Start Ride** → taps **Start Ride** → `status: "ongoing"`.
4. **Live Tracking (Driver)** screen listens to `LocationController`'s GPS
   stream and calls `DriverService.updateLiveLocation()` on every position
   change, writing `driverLat`/`driverLng` onto the same ride document.
5. The rider's **Ride Tracking** screen (already built) is streaming that
   exact document, so the driver marker moves on their map automatically —
   all through Firestore's realtime listeners, no extra infra required.
6. Driver taps **End Ride** → **Trip Summary** → `status: "completed"`,
   fare added to the driver's `totalEarnings` in `users/{uid}`.

### Firestore additions used by this module
```
driverPostedRides/{id}
  driverId, driverName, driverRating, fromCity, toCity,
  fromLat, fromLng, toLat, toLng, departureTime, price,
  seatsTotal, seatsAvailable, isRoundTrip, status, createdAt

rides/{id}                       # extended from the Rider Module
  + rejectedByDrivers: []         # array of driver UIDs who declined this request

users/{uid}                      # extended from Auth Module
  + isOnline: bool
  + totalEarnings: number
  + completedRides: number
```

### ⚠️ Firestore composite indexes required
Some queries in `driver_service.dart` combine a `.where()` with `.orderBy()`
or two `.where()` clauses (e.g. `streamMyActiveRides`, `streamMyPostedRides`,
`streamNewRequests`). The first time you run the app, Firestore will throw
an error in the console with a **direct link to auto-create the missing
index** — just click it. This is normal and expected with compound queries.

### Notes
- Phone call buttons in Passenger Details / Ride Tracking are stubbed with a
  `// TODO` — wire up `url_launcher`'s `tel:` scheme when you're ready.
- Rejecting a request doesn't delete it; it just adds the driver's UID to
  `rejectedByDrivers` so it stops showing up for *that* driver, while other
  drivers can still accept it.

## Notes

- Passwords are handled entirely by Firebase Auth — never stored manually.
- `AuthController.errorMessage` and `isLoading` are reactive (`.obs`) so any
  screen can show inline errors/spinners without extra boilerplate.
- Responsive sizing uses a 375×812 reference frame, scaled via `Responsive.w/h/sp`,
  so the same layout adapts from small phones to tablets.
- Rider Home / Driver Dashboard screens (post-role-selection) aren't included yet —
  add their `GetPage`s in `app_pages.dart` when you build them.
