plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.galihaji.food_recognizer_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.galihaji.food_recognizer_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // Pinned below Flutter's default (targets API 35+) because Android
        // 15/16 force edge-to-edge rendering once targetSdk >= 35, which
        // breaks image_cropper's UCropActivity: its confirm button renders
        // behind the status bar and becomes untappable. image_cropper's own
        // opt-out (`windowOptOutEdgeToEdgeEnforcement`) only works on API 35
        // and is ignored on API 36 (Android 16), so the only reliable fix is
        // to stay on legacy (non-edge-to-edge) window behavior app-wide.
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// tflite_flutter 0.11.0 pins org.tensorflow:tensorflow-lite 2.11.0, whose
// AAR and its transitive tensorflow-lite-api 2.11.0 AAR both declare the
// same `org.tensorflow.lite` manifest namespace -- a known upstream bug
// that AGP8's stricter namespace-uniqueness check rejects. The GPU
// delegate isn't used by this app (CPU-only inference), so it's dropped,
// and the remaining TF Lite artifacts are forced to a newer release where
// this manifest namespace collision was fixed.
configurations.all {
    exclude(group = "org.tensorflow", module = "tensorflow-lite-gpu")
    resolutionStrategy {
        force("org.tensorflow:tensorflow-lite:2.16.1")
        force("org.tensorflow:tensorflow-lite-api:2.16.1")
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
