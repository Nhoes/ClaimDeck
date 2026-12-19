import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Push activates once android/app/google-services.json is added.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

fun localProperties(name: String) = Properties().apply {
    rootProject.file(name).takeIf { it.exists() }?.inputStream()?.use { load(it) }
}

// Both files are gitignored; see the .example files next to them.
val signing = localProperties("key.properties")
val uploadKeystore = signing.getProperty("storeFile")?.let { rootProject.file(it) }
val hasSigning = uploadKeystore?.isFile == true &&
    listOf("storePassword", "keyAlias", "keyPassword")
        .all { !signing.getProperty(it).isNullOrBlank() }

val sampleAdmobAppId = "ca-app-pub-3940256099942544~3347511713"
val admobAppId = localProperties("admob.properties").getProperty("admobApplicationId")?.trim()
val hasAdmobAppId = admobAppId != null && admobAppId != sampleAdmobAppId &&
    admobAppId.matches(Regex("ca-app-pub-[0-9]{16}~[0-9]{10}"))

// A bundle for Google Play must never ship debug-signed or with Google's
// sample AdMob ID. Local checks can pass -PallowNonProductionRelease=true
// (ORG_GRADLE_PROJECT_allowNonProductionRelease=true with the flutter tool).
val releaseRequested = gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }
if (releaseRequested && providers.gradleProperty("allowNonProductionRelease").orNull != "true") {
    if (!hasSigning) {
        throw GradleException("Release signing is not set up. See android/key.properties.example.")
    }
    if (!hasAdmobAppId) {
        throw GradleException("The AdMob app ID is missing. See android/admob.properties.example.")
    }
}

android {
    namespace = "com.claiminme.claimdeck"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by flutter_local_notifications (Java 8+ API desugaring).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.claiminme.claimdeck"
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobApplicationId"] = sampleAdmobAppId
    }

    signingConfigs {
        if (hasSigning) {
            create("release") {
                storeFile = uploadKeystore
                storePassword = signing.getProperty("storePassword")
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            if (hasAdmobAppId) manifestPlaceholders["admobApplicationId"] = admobAppId!!
            signingConfig = signingConfigs.getByName(if (hasSigning) "release" else "debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Java 8+ API desugaring for flutter_local_notifications.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
