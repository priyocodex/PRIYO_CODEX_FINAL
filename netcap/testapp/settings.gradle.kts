// The Network Interceptor test app: its own small build (not part of the PRIYO CODEX app).
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "netcap-testapp"
