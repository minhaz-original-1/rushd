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
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "rushd"
include(":app")
