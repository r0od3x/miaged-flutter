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
// Certains modules de plugins (tflite_flutter) declarent encore Java 11,
// alors que Kotlin compile par defaut vers la version du JDK local (25 ici).
// Gradle refuse ce melange :
//   "Inconsistent JVM-target compatibility detected for tasks
//    'compileDebugJavaWithJavac' (11) and 'compileDebugKotlin' (25)".
// On aligne donc tous les sous-projets sur Java 17, comme le module :app.
//
// Ce bloc doit rester AVANT `evaluationDependsOn(":app")` : celui-ci force
// l'evaluation de :app, apres quoi `afterEvaluate` n'est plus acceptable.
subprojects {
    // Cote Java : c'est le DSL Android qui fait foi, et il faut le configurer
    // dans `afterEvaluate` — le script du plugin declare ses propres
    // compileOptions (Java 11) apres l'application du plugin, et ecraserait
    // toute valeur posee plus tot.
    afterEvaluate {
        extensions
            .findByType(com.android.build.api.dsl.LibraryExtension::class.java)
            ?.compileOptions {
                sourceCompatibility = JavaVersion.VERSION_17
                targetCompatibility = JavaVersion.VERSION_17
            }
    }

    // Cote Kotlin.
    plugins.withId("org.jetbrains.kotlin.android") {
        extensions.configure<org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension> {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
