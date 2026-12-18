# চিঠি — Flutter

চিঠি একটি Flutter অ্যাপ; একই Dart codebase থেকে Android APK এবং Web build তৈরি হয়। Firebase Authentication ও Cloud Firestore ব্যবহার করে।

## বর্তমান ফিচার
- Email/password registration ও login
- Firestore users collection থেকে contact search/list
- ব্যক্তিগত realtime chat
- Existing chat/message schema compatibility
- Responsive Android ও Web layout
- Navy header এবং Android status bar-এ white icons

## Firebase
Firebase project: chithi-70d0d
Firebase config রাখা আছে `lib/main.dart`-এ।
Authentication → Email/Password চালু থাকতে হবে।
Firestore rules: `firestore.rules` (আগের rules অক্ষত রাখা হয়েছে)।

## Local build
```bash
flutter pub get
flutter run -d chrome
flutter build web --release
flutter build apk --release
```

## GitHub Actions
Push করলে Android APK এবং Flutter Web build তৈরি হবে। Actions-এর Artifacts থেকে APK ও Web build পাওয়া যাবে।
Firebase Hosting-এ Web deploy করতে `build/web` deploy করুন:
```bash
firebase deploy --only hosting
```
