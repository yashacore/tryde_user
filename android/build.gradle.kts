import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

allprojects {
    repositories {
        google()
        mavenCentral()
    }

    configurations.all {

        // 🚫 Remove deprecated Firebase IID (ROOT CAUSE)
        exclude(group = "com.google.firebase", module = "firebase-iid")

        // 🔥 Force compatible Firebase Messaging version (NO IID inside)
        resolutionStrategy {
            force("com.google.firebase:firebase-messaging:23.4.1")
        }
    }
}

// 🔧 Flutter custom build directory logic (KEEP THIS)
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

// 🧹 Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
