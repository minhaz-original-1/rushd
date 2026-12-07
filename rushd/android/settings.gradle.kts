pluginManagement {
    // Flutter-এর Gradle প্লাগইন SDK থেকে আসে — এই includeBuild ছাড়া
    // Gradle প্লাগইনটা কোনো রিপোতে খুঁজে পায় না (প্রথম ক্লাউড বিল্ডের ব্যর্থতার কারণ)।
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        val localProperties = File("local.properties")
        if (localProperties.exists()) {
            localProperties.inputStream().use { properties.load(it) }
        }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// Flutter প্লাগইনগুলো (supabase, notifications, permission_handler…)
// সাবপ্রজেক্ট হিসেবে যোগ করে flutter-plugin-loader — এটা ছাড়া প্লাগইন
// সাবপ্রজেক্টগুলো বিল্ডে আসেই না, আর অ্যাপ io.flutter embedding,
// androidx.core/activity কিছুই transitively পায় না (চতুর্থ ক্লাউড
// বিল্ডে compileReleaseKotlin-এর সব Unresolved reference-এর কারণ)।
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
}

dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "rushd"
include(":app")
