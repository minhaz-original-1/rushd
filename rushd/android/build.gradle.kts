plugins {
    id("com.android.application") version "8.3.0" apply false
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
    id("dev.flutter.flutter-gradle-plugin") version "1.0.0" apply false
}

// Flutter-এর প্লাগইন অ্যাপ প্রজেক্টে নিজের রিপো যোগ করে, আর তখন
// settings-এর dependencyResolutionManagement উপেক্ষিত হয় — তাই
// kotlin-stdlib-এর মতো ডিপেন্ডেন্সি শুধু Flutter-এর স্টোরেজে খুঁজে
// পাওয়া যায়নি (তৃতীয় ক্লাউড বিল্ডের ব্যর্থতার কারণ)। প্রজেক্ট-লেভেল
// রিপো এখানে ঘোষণা করলে google + mavenCentral আবার খোঁজা হয়।
allprojects {
    repositories {
        google()
        // Maven Central-এর Google মিরর (429 এড়াতে — settings দেখো)।
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2") }
    }
}
