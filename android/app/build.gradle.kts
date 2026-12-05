plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.zcargo.zcargo_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.zcargo.zcargo_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // CI builds run without the Android lint step: lint crashes on this AGP version
    // (LintDriver.handleDetectorError) and is not needed to produce the APK.
    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    // مفتاح توقيع ثابت داخل الريبو الخاص: كل نسخة جديدة بتتثبّت فوق القديمة
    // من غير حذف (الأندرويد بيرفض التحديث لو التوقيع اتغيّر بين بيلد وبيلد).
    signingConfigs {
        create("zcargo") {
            storeFile = file("zcargo-release.jks")
            storePassword = "zcargo-sign-2026"
            keyAlias = "zcargo"
            keyPassword = "zcargo-sign-2026"
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("zcargo")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Push (FCM): the Google services plugin is applied only when the Firebase config file
// is present, so a build without a Firebase project still works.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
