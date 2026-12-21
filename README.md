# سكينة
تطبيق صدقة جارية عني وعن أبي وأمي، ومجاني.

# التشغيل
1. ثبّت Flutter، ثم داخل المجلد: `flutter create .` ثم `flutter pub get`
2. أضف الأذونات:
   - android/app/src/main/AndroidManifest.xml: INTERNET و ACCESS_FINE_LOCATION و POST_NOTIFICATIONS
   - إضافة receivers الخاصة بالإشعارات المجدولة حسب توثيق flutter_local_notifications، وتفعيل core library desugaring
   - ios/Runner/Info.plist: NSLocationWhenInUseUsageDescription
3. `flutter run` للتجربة، و `flutter build apk` لأندرويد، و `flutter build ipa` للآيفون (يحتاج Mac)

# ملاحظات
- التذكير يُجدول لصلوات اليوم المتبقية عند فتح التطبيق فقط.
- طريقة الحساب: أم القرى. غيّرها حسب بلدك.
- راجع شروط استخدام الصوتيات (mp3quran.net) قبل النشر.
