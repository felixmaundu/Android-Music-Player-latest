allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Fix packages that haven't migrated to AGP 8.x requirements
subprojects {
    afterEvaluate {
        // Fix 1: Add missing namespace from AndroidManifest.xml
        val androidExt = extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)
        if (androidExt != null && androidExt.namespace.isNullOrEmpty()) {
            val manifestFile = file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                val pkg = Regex("""package="([^"]+)"""")
                    .find(manifestFile.readText())
                    ?.groupValues?.get(1)
                if (!pkg.isNullOrEmpty()) {
                    androidExt.namespace = pkg
                }
            }
        }

    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
