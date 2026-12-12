import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Khóa ký phát hành riêng (12/12/2026): đọc android/key.properties nếu có.
// File đó chứa mật khẩu nên KHÔNG commit (đã chặn trong .gitignore);
// keystore thật nằm ngoài repo. Máy khác clone về không có file này thì
// flavor thu release fallback khóa debug kèm cảnh báo để build thử được,
// nhưng flavor prod release FAIL CỨNG (kiểm task graph bên dưới) — tuyệt
// đối không phát hành bản prod ký debug (xem BUILD-NOTES.md).
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val coKhoaRieng = keystorePropertiesFile.exists()
if (coKhoaRieng) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
} else {
    logger.warn(
        "CANH BAO: khong co android/key.properties — ban test release se ky bang " +
            "khoa DEBUG. Build prod release se DUNG. TUYET DOI khong phat hanh ban ky debug."
    )
    // Chặn cứng ở tầng Gradle (không chỉ dựa vào tools/build_release.py):
    // task graph chứa task Prod + Release mà thiếu khóa riêng thì dừng
    // trước khi chạy task nào. Flavor test không bị chặn (fallback debug
    // + cảnh báo ở trên).
    gradle.taskGraph.whenReady {
        val taskProdRelease = allTasks.filter {
            it.name.contains("Prod") && it.name.contains("Release")
        }
        if (taskProdRelease.isNotEmpty()) {
            throw GradleException(
                "Thieu android/key.properties: khong build prod release bang khoa DEBUG. " +
                    "Dat key.properties (ngoai git) tro toi keystore phat hanh roi build lai, " +
                    "hoac build flavor thu de thu noi bo."
            )
        }
    }
}

android {
    namespace = "com.tinhque.tinhque"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        // resValue app_name theo flavor (AGP 9 tắt mặc định, build 2006 lộ).
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.tinhque.tinhque"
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

    // Hai kênh cài song song trên cùng điện thoại (12/12/2026):
    // - prod: bản phát hành, com.tinhque.tinhque, nhãn "Tinh Quẻ".
    // - thu: bản thử nội bộ (AGP cấm tên flavor bắt đầu bằng "test"), com.tinhque.tinhque.test, nhãn "Tinh Quẻ Test"
    //   (trước đây sửa tay lúc build; nay cố định trong cấu hình).
    // Nhãn đi qua resValue app_name, AndroidManifest dùng @string/app_name.
    flavorDimensions += "channel"
    productFlavors {
        create("prod") {
            dimension = "channel"
            applicationId = "com.tinhque.tinhque"
            resValue("string", "app_name", "Tinh Quẻ")
        }
        create("thu") {
            dimension = "channel"
            applicationIdSuffix = ".test"
            resValue("string", "app_name", "Tinh Quẻ Test")
        }
    }

    signingConfigs {
        if (coKhoaRieng) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (coKhoaRieng) {
                signingConfigs.getByName("release")
            } else {
                // Không có khóa riêng: fallback debug để máy khác vẫn build
                // flavor thu được; prod release đã bị chặn cứng ở đầu file,
                // cảnh báo cũng đã in khi cấu hình.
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

dependencies {
    // Test JVM thuần cho logic widget (LichWidgetLogicTest); junit có
    // sẵn trong local-maven nên build offline không cần tải thêm.
    testImplementation("junit:junit:4.13.2")
}
