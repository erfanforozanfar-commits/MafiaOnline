plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}

val signingStoreFile = System.getenv("MAFIA_KEYSTORE_PATH")
    ?: error("MAFIA_KEYSTORE_PATH is not configured")
val signingStorePassword = System.getenv("MAFIA_KEYSTORE_PASSWORD")
    ?: error("MAFIA_KEYSTORE_PASSWORD is not configured")
val signingKeyAlias = System.getenv("MAFIA_KEY_ALIAS")
    ?: error("MAFIA_KEY_ALIAS is not configured")
val signingKeyPassword = System.getenv("MAFIA_KEY_PASSWORD") ?: signingStorePassword

android {
    namespace = "com.example.mafiaonline"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.example.mafiaonline"
        minSdk = 23
        targetSdk = 35
        versionCode = 36
        versionName = "3.6"
    }

    signingConfigs {
        create("release") {
            storeFile = file(signingStoreFile)
            storePassword = signingStorePassword
            keyAlias = signingKeyAlias
            keyPassword = signingKeyPassword
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        compose = true
    }
}

dependencies {
    implementation(platform("androidx.compose:compose-bom:2024.12.01"))
    implementation("androidx.activity:activity-compose:1.9.3")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.animation:animation")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.foundation:foundation")
    implementation("com.airbnb.android:lottie-compose:6.6.7")
    debugImplementation("androidx.compose.ui:ui-tooling")
}
