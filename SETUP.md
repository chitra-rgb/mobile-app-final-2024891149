# One-time setup: generate Flutter platform files

This archive contains the application's Dart source, assets and pubspec.yaml.
The Flutter SDK was not available in the environment that created this archive,
so generated Android/iOS platform folders and pubspec.lock are not included.
**Complete these steps before your first GitHub commit.**

1. Install Flutter and ensure `flutter doctor` works.
2. Open a terminal inside this `recipe_explorer` folder.
3. Run `flutter create --project-name recipe_explorer --platforms android,ios .`
4. Run `flutter pub get`.
5. In `android/app/src/main/AndroidManifest.xml`, above `<application>`,
   add `<uses-permission android:name="android.permission.INTERNET" />`.
6. In that Android manifest, change `android:label` to `Tasty Trails`.
7. In `lib/main.dart` replace `[YOUR NAME]`, `[YOUR STUDENT ID]`, and
   replace `assets/profile_photo.png` with your own photo (keep the filename).
8. Run `flutter run` from the project folder with a connected emulator.
9. Run `flutter analyze` and fix any warnings/errors before submitting.
10. Commit ALL generated non-ignored Android/iOS files and `pubspec.lock` to GitHub.

After these steps, future clones should work with `flutter pub get` and `flutter run`.
