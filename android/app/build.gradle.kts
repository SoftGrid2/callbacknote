import com.android.build.api.artifact.SingleArtifact
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.devtools.ksp")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key is read from android/key.properties, which Git ignores. See the README.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) keyPropertiesFile.inputStream().use { load(it) }
}
val hasReleaseKey = keyPropertiesFile.exists()

android {
    namespace = "com.callbacknote.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // This cannot be changed after the app is published.
        applicationId = "com.callbacknote.app"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                fun key(name: String) = keyProperties.getProperty(name)
                    ?: throw GradleException("android/key.properties has no $name. See the README.")
                storeFile = rootProject.file(key("storeFile"))
                storePassword = key("storePassword")
                keyAlias = key("keyAlias")
                keyPassword = key("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without key.properties the release build stops (see below) instead of
            // quietly using the debug key.
            if (hasReleaseKey) signingConfig = signingConfigs.getByName("release")
        }
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// The release app must never get the INTERNET permission. A plugin that adds it fails the build.
abstract class CheckNoInternetPermission : DefaultTask() {
    @get:InputFile
    abstract val manifest: RegularFileProperty

    @get:OutputFile
    abstract val report: RegularFileProperty

    @TaskAction
    fun check() {
        val text = manifest.get().asFile.readText()
        if (Regex("""android:name\s*=\s*"android\.permission\.INTERNET"""").containsMatchIn(text)) {
            throw GradleException(
                "The release manifest asks for INTERNET. CallBack Note must work without it. " +
                    "android/app/src/release/AndroidManifest.xml must keep removing it " +
                    "(merged result: ${manifest.get().asFile}).",
            )
        }
        report.get().asFile.writeText("No INTERNET permission.\n")
    }
}

androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        val name = variant.name.replaceFirstChar { it.uppercase() }
        val check = tasks.register<CheckNoInternetPermission>("check${name}NoInternet") {
            manifest.set(variant.artifacts.get(SingleArtifact.MERGED_MANIFEST))
            report.set(layout.buildDirectory.file("reports/no-internet-${variant.name}.txt"))
        }
        tasks.matching { it.name == "package$name" || it.name == "package${name}Bundle" }
            .configureEach {
                dependsOn(check)
                if (!hasReleaseKey) {
                    doFirst {
                        throw GradleException(
                            "No release key. Create android/key.properties as the README says, " +
                                "then build again.",
                        )
                    }
                }
            }
    }
}

ksp {
    arg("room.schemaLocation", "$projectDir/schemas")
}

dependencies {
    val room = "2.8.5"
    implementation("androidx.room:room-runtime:$room")
    implementation("androidx.room:room-ktx:$room")
    ksp("androidx.room:room-compiler:$room")
    implementation("androidx.datastore:datastore-preferences:1.2.1")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    implementation("androidx.core:core-ktx:1.17.0")
    implementation("androidx.work:work-runtime:2.11.2")
    implementation("com.googlecode.libphonenumber:libphonenumber:9.0.46")

    testImplementation("junit:junit:4.13.2")
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.10.2")
    testImplementation("androidx.test:core:1.7.0")
    testImplementation("androidx.test.ext:junit:1.3.0")
    testImplementation("org.robolectric:robolectric:4.16.1")
}

flutter {
    source = "../.."
}
