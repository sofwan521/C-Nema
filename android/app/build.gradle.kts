import java.io.File
import java.util.Properties
import java.security.SecureRandom

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingFile = rootProject.file("key.properties")
val releaseStore = rootProject.file("keystore/c-nema-release.jks")
val releaseRequested = gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }

// First release creates a persistent local key. Partial/missing backups fail closed;
// an existing signing identity is never silently replaced.
if (releaseRequested && !signingFile.exists()) {
    check(!releaseStore.exists()) { "Release keystore exists but key.properties is missing. Restore the matching properties; do not regenerate." }
    releaseStore.parentFile.mkdirs()
    val random = ByteArray(32).also { SecureRandom().nextBytes(it) }
    val password = random.joinToString("") { "%02x".format(it.toInt() and 0xff) }
    val keytool = File(System.getProperty("java.home"), "bin/keytool.exe")
    val process = ProcessBuilder(
        keytool.absolutePath, "-genkeypair", "-noprompt",
        "-keystore", releaseStore.absolutePath, "-storetype", "PKCS12",
        "-alias", "c-nema-release", "-keyalg", "RSA", "-keysize", "3072",
        "-validity", "10000", "-dname", "CN=C-Nema, OU=App, O=C-Nema, C=ID",
        "-storepass:env", "CNEMA_SIGNING_PASS", "-keypass:env", "CNEMA_SIGNING_PASS"
    ).redirectErrorStream(true).apply { environment()["CNEMA_SIGNING_PASS"] = password }.start()
    // Never echo keytool output or passwords to the build log.
    process.inputStream.bufferedReader().use { it.readText() }
    check(process.waitFor() == 0) { "Release signing key generation failed. Inspect local signing setup before retrying." }
    val generated = Properties().apply {
        setProperty("storeFile", "keystore/c-nema-release.jks")
        setProperty("storePassword", password)
        setProperty("keyAlias", "c-nema-release")
        setProperty("keyPassword", password)
    }
    signingFile.outputStream().use { generated.store(it, "C-Nema local release signing - back up securely; never commit") }
}
val signingProperties = Properties().apply {
    if (signingFile.exists()) signingFile.inputStream().use { load(it) }
}

android {
    namespace = "com.example.c_nema"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    defaultConfig {
        applicationId = "com.example.c_nema"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
    signingConfigs {
        if (signingFile.exists()) {
            create("release") {
                fun required(name: String) = requireNotNull(signingProperties.getProperty(name)) { "Missing release signing property: $name" }
                storeFile = rootProject.file(required("storeFile"))
                check(storeFile!!.exists()) { "Release signing keystore is missing. Restore its backup; do not regenerate." }
                storePassword = required("storePassword")
                keyAlias = required("keyAlias")
                keyPassword = required("keyPassword")
            }
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
        }
    }
}
kotlin {
    compilerOptions { jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17 }
}
flutter { source = "../.." }
