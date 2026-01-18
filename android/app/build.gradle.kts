plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.quanlychungcu"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    kotlinOptions { jvmTarget = JavaVersion.VERSION_11.toString() }

    defaultConfig {
        applicationId = "com.example.quanlychungcu"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // GHI ĐÈ signing debug để dùng keystore mới (đường dẫn tính từ module app/)
    signingConfigs {
        // Keystore bạn tạo nằm ở: <project>/android/debug-myproject.keystore
        // => từ app/ phải trỏ bằng "../debug-myproject.keystore"
        getByName("debug") {
            storeFile = file("../debug-myproject.keystore")
            storePassword = "android"
            keyAlias = "debug"
            keyPassword = "android"
        }
        // Khi phát hành thật, hãy tạo thêm signingConfigs.create("release") riêng.
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("debug")
            // tắt shrink để tránh lỗi khi chưa bật minify
            isMinifyEnabled = false
            isShrinkResources = false
            // Nếu muốn cài song song với bản cùng package đã có sẵn:
            // applicationIdSuffix = ".dev"
        }
        release {
            // TẠM THỜI dùng debug để build nhanh (chỉ dành cho test nội bộ)
            // Khi phát hành, tạo keystore release & bật minify/shrink + proguard.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
            // proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}
