plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.rushd.app"
    compileSdk = 35
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications-এর জন্য core library desugaring লাগে
        // (বিল্ড #৭ checkReleaseAarMetadata-তে থেমেছিল)।
        isCoreLibraryDesugaringEnabled = true
    }
    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.rushd.app"
        minSdk = 23
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // আমাদের Kotlin কোড সরাসরি ব্যবহার করে — তাই direct dependency:
    // BreakActivity: androidx.activity (ComponentActivity),
    // TrackingService: androidx.core (NotificationCompat)।
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.activity:activity:1.9.2")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
