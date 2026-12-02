# LogiTrack Courier (Flutter)

MVP source code for the Android/iOS courier companion app.

## Included
- QR and barcode scanning using the device camera.
- Local SQLite queue: scans are saved before network transmission.
- Batch synchronization through `POST /api/v1/scans`.
- Unique event IDs make retries idempotent.
- Pending scans remain on the device when the network or API is unavailable.

## Generate native platform folders
Install Flutter 3.22+ and the Android/iOS toolchains. From this directory, generate the platform runners if they are not present:

```bash
flutter create --platforms=android,ios .
flutter pub get
flutter run --dart-define=LOGITRACK_API_URL=https://logitrack-api-db74.onrender.com --dart-define=COURIER_NAME="Nom du livreur"
```

Check that Android has the camera permission and iOS has `NSCameraUsageDescription` in `ios/Runner/Info.plist`. Test on a physical device.

## Not yet production-ready
This is a scan/synchronization MVP. Courier authentication, route assignment, GPS tracking, photo/signature proof of delivery, notifications, role permissions and device testing remain to be implemented before commercial use.
