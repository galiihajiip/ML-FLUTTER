allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Some plugins (e.g. tflite_flutter) ship a build.gradle that doesn't set
// Kotlin's jvmTarget, leaving it at the toolchain default (21) while Java
// compilation there defaults to 1.8, which Gradle rejects as inconsistent.
// Pin Kotlin's target down to 1.8 to match, across all subprojects.
subprojects {
    if (project.name == "app") return@subprojects
    plugins.withId("org.jetbrains.kotlin.android") {
        extensions.configure<org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension> {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_1_8)
            }
        }
    }
}

// tflite_flutter's own build.gradle pins compileSdkVersion 31, which is too
// old for several AndroidX libraries pulled in transitively (they require
// compileSdk 33/34+). Bump it to match the app's compileSdk so the whole
// dependency graph compiles against a consistent, sufficiently new API set.
subprojects {
    if (project.name == "tflite_flutter") {
        // tflite_flutter's own build.gradle sets compileSdkVersion 31 when
        // ITS build script is evaluated, which happens after this
        // `subprojects` block runs during root project configuration -- so
        // it would silently overwrite an override applied here directly.
        // Defer to afterEvaluate so this runs once tflite_flutter's own
        // script has already set (and been clobbered by) its own value.
        afterEvaluate {
            extensions.configure<com.android.build.gradle.LibraryExtension> {
                compileSdk = 36
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
