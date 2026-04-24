allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val forcedAndroidCompileSdk = 35

subprojects {
    afterEvaluate {
        if (plugins.hasPlugin("com.android.application") || plugins.hasPlugin("com.android.library")) {
            val androidExt = extensions.findByName("android") ?: return@afterEvaluate

            // Some transitive plugins (for example older isar_flutter_libs) still hardcode
            // compileSdkVersion 30, which breaks resource linking for attrs like lStar.
            val method = androidExt.javaClass.methods.firstOrNull {
                it.name == "compileSdkVersion" && it.parameterTypes.size == 1
            }
            method?.invoke(androidExt, forcedAndroidCompileSdk)
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
