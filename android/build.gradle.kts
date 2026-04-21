allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

subprojects {
    afterEvaluate {
        if (project.hasProperty("android")) {
                project.extensions.configure<com.android.build.gradle.BaseExtension>("android") {
                    if (this is com.android.build.gradle.LibraryExtension) {
                        if (namespace == null) {
                            namespace = project.group.toString()
                    }
                }
            }
        }
    }
}
subprojects {
    afterEvaluate {
        if (project.hasProperty("android")) {
            project.extensions.configure<com.android.build.gradle.BaseExtension> {
                // Force all plugins to use SDK 35
                compileSdkVersion(35)
                                                                                        
                if (this is com.android.build.gradle.LibraryExtension) {
                    if (namespace == null) {
                        namespace = project.group.toString()
                    }
                }
            }
        }
    }
}
