#!/usr/bin/env bash
set -euo pipefail

# -----------------------------------------------------------------------------
# PRIYO CODEX APK Build & Output Packager
# Builds the app (ai.antigem). --x86_64 builds the x86_64 APK instead of the arm64 one (gradle -Pabi=x86_64);
# --chroot builds the arm64 APK with the Ubuntu chroot's Linux bridge (gradle -Pchroot=true). The normal arm64 release
# leaves that bridge out; the x86_64 APK always has it. Debug builds have it unless gradle -Pchroot=false.
# -----------------------------------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUTPUT_DIR="${ROOT_DIR}/output"

MODE="debug"
ABI="arm64"
CHROOT=""
for arg in "$@"; do
    case "$arg" in
        --release|-r) MODE="release" ;;
        --x86_64) ABI="x86_64" ;;
        --chroot) CHROOT="true" ;;
    esac
done
# file names: the arm64 build has none of these suffixes (the in-app updater asks for the name of its own build)
SUFFIX=""
ARCHIVE="PRIYO-CODEX"
BRIDGE_ARCH="arm64"
GRADLE_ARGS=(-Pabi="${ABI}")
if [[ "${ABI}" == "x86_64" ]]; then
    SUFFIX="-x86_64"
    ARCHIVE="PRIYO-CODEX-x86_64"
    BRIDGE_ARCH="amd64"
elif [[ "${CHROOT}" == "true" ]]; then
    SUFFIX="-chroot"
    ARCHIVE="PRIYO-CODEX-chroot"
    GRADLE_ARGS+=(-Pchroot=true)
fi

echo "================================================================="
echo "🚀 Building PRIYO CODEX Packages in [${MODE^^}] mode for ${ABI}${SUFFIX:+ (${SUFFIX#-})}"
echo "================================================================="

# The version from version.json: the newer of its stable release and its beta, like the Gradle build. A missing or
# broken file stops here (Gradle says what is wrong with it).
VERSION_NAME=$(python3 "${SCRIPT_DIR}/release_version.py" name "${ROOT_DIR}/version.json")
VERSION_CODE=$(python3 "${SCRIPT_DIR}/release_version.py" code "${ROOT_DIR}/version.json")
CHANNEL=$(python3 "${SCRIPT_DIR}/release_version.py" channel "${ROOT_DIR}/version.json")

echo "📦 Version Name: v${VERSION_NAME} (Code: ${VERSION_CODE}, ${CHANNEL})"
mkdir -p "${OUTPUT_DIR}"

APKS_SRC="${ROOT_DIR}/app/build/outputs/apk"
if [[ "${MODE}" == "release" ]]; then
    echo "🔨 Compiling Release (:app:assembleRelease)..."
    "${ROOT_DIR}/gradlew" -p "${ROOT_DIR}" :app:assembleRelease "${GRADLE_ARGS[@]}"
    # the release asset; the in-app updater downloads releases/download/v<version>/PRIYO CODEX-v<version><suffix>.apk
    ls -la "${APKS_SRC}/release/" || true
    REL_APK="${APKS_SRC}/release/${ARCHIVE}-release.apk"
    if [[ ! -f "${REL_APK}" ]]; then
        REL_APK="$(find "${APKS_SRC}/release" -maxdepth 1 -name "*-release.apk" | head -n 1 || true)"
    fi
    cp "${REL_APK}" "${OUTPUT_DIR}/PRIYO CODEX-v${VERSION_NAME}${SUFFIX}.apk"
else
    echo "🔨 Compiling Debug (:app:assembleDebug)..."
    "${ROOT_DIR}/gradlew" -p "${ROOT_DIR}" :app:assembleDebug "${GRADLE_ARGS[@]}"
    ls -la "${APKS_SRC}/debug/" || true
    DBG_APK="${APKS_SRC}/debug/${ARCHIVE}-debug.apk"
    if [[ ! -f "${DBG_APK}" ]]; then
        DBG_APK="$(find "${APKS_SRC}/debug" -maxdepth 1 -name "*-debug.apk" | head -n 1 || true)"
    fi
    cp "${DBG_APK}" "${OUTPUT_DIR}/PRIYO CODEX-v${VERSION_NAME}${SUFFIX}-debug.apk"

    # the APK ships the bridge xz-compressed; the uncompressed build is kept under app/build
    if [[ -f "${ROOT_DIR}/app/build/intermediates/agyIdeBridge/agy_ide_bridge" ]]; then
        cp "${ROOT_DIR}/app/build/intermediates/agyIdeBridge/agy_ide_bridge" "${OUTPUT_DIR}/agy_ide_bridge-v${VERSION_NAME}-android-${BRIDGE_ARCH}"
    fi
fi

echo ""
echo "================================================================="
echo "✅ Build Complete! Generated Artifacts in: ${OUTPUT_DIR}"
echo "================================================================="
ls -lh "${OUTPUT_DIR}"/* 2>/dev/null || true
echo "================================================================="
