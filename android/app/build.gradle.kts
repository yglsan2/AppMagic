plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.tablemtg.mtg_table"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_21.toString()
    }

    defaultConfig {
        applicationId = "com.tablemtg.mtg_table"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "app_name", "LifeStack")
    }

    flavorDimensions += "mode"
    productFlavors {
        create("full") {
            // APK complète : animations (assets/vfx) et sons (assets/sfx).
            applicationId = "com.tablemtg.mtg_table"
            resValue("string", "app_name", "LifeStack")
        }
        create("lite") {
            // APK allégée : sans assets/vfx ni assets/sfx, animations statiques.
            applicationId = "com.tablemtg.mtg_table.lite"
            resValue("string", "app_name", "LifeStack Lite")
        }
    }

    buildTypes {
        release {
            // Debug signing pour sideload APK local ; Play Store = keystore dédié.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
