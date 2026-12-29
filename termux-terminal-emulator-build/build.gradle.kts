plugins {
    alias(libs.plugins.android.library)
}

private val terminalSources = rootProject.file("termux-terminal-emulator/terminal-emulator/src/main")
private val terminalMakefile = terminalSources.resolve("jni/Android.mk")
check(terminalMakefile.isFile) {
    "Bundled Termux terminal sources are missing at termux-terminal-emulator/terminal-emulator/src/main."
}

android {
    namespace = "com.termux.terminal"
    compileSdk = 37
    ndkVersion = libs.versions.androidNdk.get()

    defaultConfig {
        minSdk = 24
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a", "x86_64")
        }
        externalNativeBuild {
            ndkBuild {
                cFlags += listOf("-std=c11", "-Wall", "-Wextra", "-Werror", "-Os", "-fno-stack-protector")
                arguments += "APP_LDFLAGS=-Wl,--gc-sections -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384"
            }
        }
    }

    sourceSets {
        named("main") {
            java.srcDir(terminalSources.resolve("java"))
        }
    }

    externalNativeBuild {
        ndkBuild {
            path = terminalMakefile
        }
    }
}

dependencies {
    implementation("androidx.annotation:annotation:1.9.0")
}
