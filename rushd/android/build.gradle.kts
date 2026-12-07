// Flutter-এর স্ট্যান্ডার্ড টেমপ্লেটের buildDir ব্লক — এটা না থাকলে
// Gradle APK বানায় rushd/android/app/build/-এ, আর flutter tool
// খোঁজে rushd/build/app/outputs/flutter-apk/-এ; তাই বিল্ড #১০/#১১-এ
// Gradle সফল হয়েও "APK খুঁজে পায়নি" বলে থেমে গেছে।
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// প্লাগইন-সংস্করণ এখানে নয় — settings.gradle.kts-এর plugins ব্লকে
// (Flutter-এর নিজের টেমপ্লেটের মতো)। এখানে flutter-gradle-plugin
// আবার লিখলে includeBuild-এর সাথে সংঘর্ষ হয় (বিল্ড #৬-এর কারণ)।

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
