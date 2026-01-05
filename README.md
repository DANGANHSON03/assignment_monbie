# assgnment_mobie

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## Backend / API Troubleshooting 🔧

- If your backend runs locally (e.g., Strapi on port 1337), note that mobile emulators/devices cannot always reach `localhost` on your machine:
  - Android emulator (default): use `http://10.0.2.2:1337` (the code already maps this automatically).
  - iOS simulator and desktop: `http://localhost:1337` usually works.
  - Real devices: use your machine's LAN IP (e.g., `http://192.168.1.100:1337`) and ensure the backend binds to 0.0.0.0 or that your firewall allows the connection.
- If HTTP (non-HTTPS) requests fail on Android API >= 28, you may need to allow cleartext traffic in `android/app/src/main/AndroidManifest.xml` or add a network security config.
- The app logs request URLs, responses, and errors when running in debug mode; check the console to see details (the `ApiService` prints request/response info when `kDebugMode` is true).

If you still see errors, please paste the exact error message from the console and tell me which device/emulator you're using and whether the backend is running locally or remotely.
