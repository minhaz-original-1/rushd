# Windows (PC) — রুট

> এই VM (Linux) থেকে Windows .exe বানানো যাবে না — যাচাই করা হয়েছে:
> `flutter build windows` শুধু Windows হোস্টেই চলে (Visual Studio
> "Desktop development with C++" ওয়ার্কলোড লাগে)। Linux থেকে
> ক্রস-কম্পাইল নেই।

## কী করতে হবে (Windows মেশিনে)
1. Windows PC-তে Flutter SDK + Visual Studio (Desktop development
   with C++) ইনস্টল করো।
2. এই রিপো (`rushd/`) কপি করে নিয়ে যাও।
3. `flutter create --platforms=windows .` — Windows runner তৈরি হবে।
4. `flutter build windows --dart-define-from-file=../.dart-define.json`
   — আউটপুট: `build\windows\x64\runner\Release\rushd.exe`
   (+ পাশের DLL গুলোসহ ফোল্ডারটাই "ইনস্টলার" — zip করে দিলেই চলে;
   চাইলে Inno Setup দিয়ে সত্যিকারের installer বানানো যায়)।
5. ডেলিভারি: exe ফোল্ডারের zip ডাউনলোড লিংক (APK-র মতোই)।

## Windows ট্র্যাকিং (Dart কোড একই, নেটিভ অংশ আলাদা)
- ফোরগ্রাউন্ড উইন্ডো: C++ প্লাগইনে Win32 `GetForegroundWindow` +
  `GetWindowThreadProcessId` দিয়ে প্রসেস নাম নেওয়া; MethodChannel
  দিয়ে Dart-এ পাঠানো (`com.rushd.app/tracking` চ্যানেলের Windows
  বাস্তবায়ন — `windows/runner/`-এ লিখতে হবে)।
- UsageStats-এর মতো OS-লেভেল হিসাব Windows-এ নেই — প্লাগইন প্রতি
  ৬০ সেকেন্ডে ফোরগ্রাউন্ড প্রসেস স্যাম্পল করে নিজে মিনিট জমাবে,
  তারপর Dart দিক Supabase-এ (`app_usage`) লিখবে — Android-এর মতোই।
- ব্রেক পপআপ: Windows-এ সীমা পার হলে Flutter উইন্ডো সামনে এনে
  BreakPopup দেখাবে (Android-এর ফুল-স্ক্রিন নোটিফিকেশনের বদলে)।
- সিঙ্ক/লগইন/ট্যাব — সব Dart কোড একই, আলাদা কিছু লিখতে হয় না।
