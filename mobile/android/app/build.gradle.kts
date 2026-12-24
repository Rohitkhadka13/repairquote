import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing credentials live outside version control. Point
// REPAIRQUOTE_KEY_PROPERTIES at a 0600 properties file (or use the ignored
// mobile/android/key.properties) containing storeFile, storePassword,
// keyAlias, and keyPassword. Keep the keystore itself outside the repository.
val signingPropertiesFile: File? = System.getenv("REPAIRQUOTE_KEY_PROPERTIES")
    ?.takeIf { it.isNotBlank() }
    ?.let(::file)
    ?: rootProject.file("key.properties").takeIf { it.isFile }

val signingProperties = Properties().apply {
    if (signingPropertiesFile?.isFile == true) {
        signingPropertiesFile.inputStream().use { load(it) }
    }
}

val isReleaseBuild = gradle.startParameter.taskNames.any {
    it.contains("Release", ignoreCase = true)
}

fun requiredSigningProperty(name: String): String =
    signingProperties.getProperty(name)?.trim()?.takeIf { it.isNotEmpty() }
        ?: throw GradleException(
            "Release signing requires '$name'. Configure REPAIRQUOTE_KEY_PROPERTIES " +
                "or mobile/android/key.properties; never commit signing credentials."
        )

val releaseSigningConfigured = signingPropertiesFile?.isFile == true

if (isReleaseBuild && !releaseSigningConfigured) {
    throw GradleException(
        "Release builds require a signing properties file. Set REPAIRQUOTE_KEY_PROPERTIES " +
            "to a 0600 properties file outside the repository or create the ignored " +
            "mobile/android/key.properties. See docs/development/setup.md."
    )
}

android {
    namespace = "com.repairquote.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.repairquote.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseSigningConfigured) {
            create("release") {
                val configuredStoreFile = requiredSigningProperty("storeFile")
                val keystore = File(configuredStoreFile).let {
                    if (it.isAbsolute) it else File(signingPropertiesFile!!.parentFile, configuredStoreFile)
                }
                if (!keystore.isFile) {
                    throw GradleException("Release keystore not found at $keystore")
                }
                storeFile = keystore
                storePassword = requiredSigningProperty("storePassword")
                keyAlias = requiredSigningProperty("keyAlias")
                keyPassword = requiredSigningProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (releaseSigningConfigured) {
                signingConfigs.getByName("release")
            } else {
                // Never used for release: release builds without signing
                // properties fail during configuration above. Keeping a
                // fallback lets debug/profile tasks configure normally.
                signingConfigs.getByName("debug")
            }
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
