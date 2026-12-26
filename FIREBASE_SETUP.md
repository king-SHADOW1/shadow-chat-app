# Shadow Chat — Firebase Setup (backend حقيقي)

التطبيق بيشتغل **محليًا فورًا** من غير Firebase (Local Mode). عشان تشغّل
المزامنة الحقيقية بين الأجهزة والرسايل اللحظية والإشعارات، فعّل Firebase:

## الخطوات (مرة واحدة — حوالي 10 دقائق)

1. ادخل [console.firebase.google.com](https://console.firebase.google.com) → **Add project** → سمّيه `shadow-chat`.
2. من Project Overview → **Add app → Android**، واكتب package name:
   `com.shadowchat.app` (لو غيرته في `android/app/build.gradle` حدّثه هنا).
   نزّل ملف `google-services.json` وحطه في `android/app/google-services.json`.
3. فعّل الخدمات من القائمة اليسرى:
   - **Authentication** → Sign-in method → فعّل **Email/Password**.
   - **Firestore Database** → Create database (Start in production mode) → استبدل القواعد بمحتوى `firestore.rules` في الريبو.
   - **Storage** → Get started → استبدل القواعد بمحتوى `storage.rules`.
   - **Cloud Messaging** (FCM) — تلقائي مع google-services.json.
4. ثبّت أداة FlutterFire وشغّل الإعداد (من جذر المشروع):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   الأداة هتحدّث `lib/core/firebase_options.dart` و`android/app/google-services.json` تلقائيًا.
5. شغّل التطبيق تاني:
   ```bash
   flutter pub get
   flutter run
   ```
   أول ما `DefaultFirebaseOptions.isFirebaseConfigured` يبقى `true`،
   التطبيق بيتحول تلقائيًا لوضع Firebase (حسابات حقيقية + مزامنة لحظية).

> ملحوظة: ملفات `google-services.json` و`lib/core/firebase_options.dart`
> المُولَّدة بالأداة آمنة للنشر في الريبو العام (مفاتيح Firebase ليست أسرارًا؛
> الأمان الحقيقي في قواعد Firestore/Storage).

## بنية Firestore

```
users/{uid}                 — ملف المستخدم (الاسم، اليوزر، البايو، الأونلاين، الموقع)
users_by_username/{username}— فهرس بحث باليوزر -> uid
chats/{chatId}              — المحادثة (أعضاء، مشرفين، آخر رسالة)
chats/{chatId}/messages/{id}— الرسايل
channels/{id}               — القنوات
channels/{id}/posts/{id}    — منشورات القنوات
stories/{id}                — الحالات (24 ساعة)
```

## قواعد الأمان

انسخ `firestore.rules` و`storage.rules` من جذر الريبو إلى تبويب Rules
في Firestore وStorage على التوالي، ثم Publish.
