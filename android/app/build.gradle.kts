plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val adsAppId = providers.environmentVariable("ADMOB_APP_ID").orElse("").get()
require(adsAppId.isEmpty() || Regex("ca-app-" + "pub-[0-9]{16}~[0-9]{10}").matches(adsAppId)) {
    "ADMOB_APP_ID must be an AdMob Android app ID"
}

android {
    namespace = "com.arrowx.escape"
    compileSdk = maxOf(36, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.arrowx.escape"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        manifestPlaceholders["admobAppId"] = adsAppId
    }

    // Without an app ID, omit the SDK startup provider so the app opens normally.
    listOf("debug", "profile", "release").forEach { name ->
        sourceSets.maybeCreate(name).manifest.srcFile(
            if (adsAppId.isEmpty()) "src/admob-disabled/AndroidManifest.xml"
            else "src/admob-enabled/AndroidManifest.xml"
        )
    }

    buildTypes {
        release {
            // CI signs the final bundle separately with the Play upload key.
            signingConfig = null
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.2.20")
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.activity:activity-ktx:1.9.3")
    implementation("androidx.multidex:multidex:2.0.1")
}
