#!/bin/bash
#
# Glibbed build, sign, notarize, package, sign-for-Sparkle, release and
# appcast pipeline.
#
# Usage: ./scripts/build-and-notarize.sh
#
# Prereqs (one-time):
#   1. Run `./Sparkle-tools/bin/generate_keys` once; paste the printed public
#      key into Glibbed/macOS/Info.plist under SUPublicEDKey if it doesn't
#      already match.
#   2. Run `xcrun notarytool store-credentials notary --apple-id <APPLE_ID>
#      --team-id DR5YAK7GKS` once.
#   3. Have `gh` authed for the memfrag/Glibbed repo.
#
set -euo pipefail

# ---------- constants ----------

SCHEME="Glibbed (Release)"
APP_NAME="Glibbed"
BUNDLE_ID="io.apparata.Glibbed"
TEAM_ID="DR5YAK7GKS"
REPO="memfrag/Glibbed"
KEYCHAIN_PROFILE="notary"
SPARKLE_VERSION="2.10.1"
ARCH="arm64"

# ---------- paths ----------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
SPARKLE_TOOLS_DIR="$PROJECT_DIR/Sparkle-tools"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
EXPORT_DIR="$BUILD_DIR/export"
EXPORT_OPTIONS="$SCRIPT_DIR/ExportOptions.plist"
INFO_PLIST="$PROJECT_DIR/Glibbed/macOS/Info.plist"
PBXPROJ="$PROJECT_DIR/Glibbed.xcodeproj/project.pbxproj"

# ---------- helpers ----------

error() {
    echo "" >&2
    echo "ERROR: $*" >&2
    exit 1
}

step() {
    echo ""
    echo "=========================================================="
    echo " $*"
    echo "=========================================================="
}

version_gt() {
    # Returns 0 if $1 > $2 (semver-ish, via sort -V).
    [ "$1" != "$2" ] && \
        [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n1)" = "$1" ]
}

valid_semver() {
    [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
}

# ---------- prep ----------

cd "$PROJECT_DIR"

step "Preparing build directory"

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# ---------- ensure Sparkle tools ----------

if [ ! -x "$SPARKLE_TOOLS_DIR/bin/sign_update" ]; then
    step "Downloading Sparkle $SPARKLE_VERSION tools"
    curl -sSLf \
        "https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE_VERSION/Sparkle-$SPARKLE_VERSION.tar.xz" \
        -o "$BUILD_DIR/Sparkle.tar.xz" \
        || error "Failed to download Sparkle $SPARKLE_VERSION"
    mkdir -p "$SPARKLE_TOOLS_DIR"
    tar -xf "$BUILD_DIR/Sparkle.tar.xz" -C "$SPARKLE_TOOLS_DIR"
    rm "$BUILD_DIR/Sparkle.tar.xz"
    [ -x "$SPARKLE_TOOLS_DIR/bin/sign_update" ] \
        || error "Sparkle tools extraction did not produce bin/sign_update"
fi

# Make sure Sparkle-tools is gitignored.
if ! grep -q "^Sparkle-tools/" "$PROJECT_DIR/.gitignore" 2>/dev/null; then
    echo "Sparkle-tools/" >> "$PROJECT_DIR/.gitignore"
fi

# ---------- version check + bump ----------

step "Checking version"

CURRENT_VERSION="$(grep -m1 'MARKETING_VERSION = ' "$PBXPROJ" \
    | sed -E 's/.*MARKETING_VERSION = ([^;]+);.*/\1/' | tr -d ' ' || true)"
if [ -z "$CURRENT_VERSION" ]; then
    CURRENT_VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$INFO_PLIST" 2>/dev/null || echo "")"
fi
[ -n "$CURRENT_VERSION" ] || error "Could not determine current version"
echo "Current version: $CURRENT_VERSION"

LATEST_TAG="$(gh release view --repo "$REPO" --json tagName -q '.tagName' 2>/dev/null || echo "")"
if [ -n "$LATEST_TAG" ]; then
    echo "Latest released:  $LATEST_TAG"
else
    echo "Latest released:  (no releases yet)"
fi

NEED_BUMP=0
if [ -n "$LATEST_TAG" ] && ! version_gt "$CURRENT_VERSION" "$LATEST_TAG"; then
    echo ""
    echo "Current version ($CURRENT_VERSION) is not newer than the latest release ($LATEST_TAG)."
    NEED_BUMP=1
fi

if [ "$NEED_BUMP" = "1" ]; then
    while true; do
        printf "Enter the new version (X.Y.Z) [must be > %s]: " "$LATEST_TAG"
        read -r NEW_VERSION
        if ! valid_semver "$NEW_VERSION"; then
            echo "  Not a valid X.Y.Z version. Try again."
            continue
        fi
        if ! version_gt "$NEW_VERSION" "$LATEST_TAG"; then
            echo "  Must be strictly greater than $LATEST_TAG."
            continue
        fi
        break
    done
    VERSION="$NEW_VERSION"

    step "Bumping version to $VERSION"

    sed -i '' "s/MARKETING_VERSION = [^;]*/MARKETING_VERSION = $VERSION/g" "$PBXPROJ"
    sed -i '' "s/CURRENT_PROJECT_VERSION = [^;]*/CURRENT_PROJECT_VERSION = $VERSION/g" "$PBXPROJ"

    /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $VERSION" "$INFO_PLIST" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$INFO_PLIST" \
        || error "Failed to set CFBundleShortVersionString in $INFO_PLIST"
    /usr/libexec/PlistBuddy -c "Add :CFBundleVersion string $VERSION" "$INFO_PLIST" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $VERSION" "$INFO_PLIST" \
        || error "Failed to set CFBundleVersion in $INFO_PLIST"

    git add "$PBXPROJ" "$INFO_PLIST"
    if ! git diff --cached --quiet; then
        git commit -m "Bump version to $VERSION"
        git push origin HEAD || error "git push failed"
    fi
else
    VERSION="$CURRENT_VERSION"
    # Make sure Info.plist matches even if no bump was needed.
    /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $VERSION" "$INFO_PLIST" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$INFO_PLIST" || true
    /usr/libexec/PlistBuddy -c "Add :CFBundleVersion string $VERSION" "$INFO_PLIST" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $VERSION" "$INFO_PLIST" || true
fi

TAG="$VERSION"

# ---------- archive ----------

step "Archiving $APP_NAME $VERSION"

xcodebuild archive \
    -project "$PROJECT_DIR/$APP_NAME.xcodeproj" \
    -scheme "$SCHEME" \
    -archivePath "$ARCHIVE_PATH" \
    -configuration Release \
    -arch $ARCH \
    ENABLE_HARDENED_RUNTIME=YES \
    2>&1 | tee "$BUILD_DIR/archive.log" | tail -5

if [ ! -d "$ARCHIVE_PATH" ]; then
    echo "--- archive.log (last 60 lines) ---" >&2
    tail -60 "$BUILD_DIR/archive.log" >&2
    error "Archive did not produce $ARCHIVE_PATH"
fi

# ---------- export ----------

step "Exporting signed .app"

mkdir -p "$EXPORT_DIR"
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportPath "$EXPORT_DIR" \
    -exportOptionsPlist "$EXPORT_OPTIONS" \
    2>&1 | tee "$BUILD_DIR/export.log" | tail -5

APP_PATH="$EXPORT_DIR/$APP_NAME.app"
if [ ! -d "$APP_PATH" ]; then
    echo "--- export.log (last 60 lines) ---" >&2
    tail -60 "$BUILD_DIR/export.log" >&2
    error "Export did not produce $APP_PATH"
fi

# Sanity-check the app's recorded version matches what we expect.
APP_VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP_PATH/Contents/Info.plist")"
[ "$APP_VERSION" = "$VERSION" ] \
    || error "App's CFBundleShortVersionString ($APP_VERSION) does not match expected ($VERSION)"

step "Verifying code signature"

codesign --verify --deep --strict --verbose=2 "$APP_PATH" \
    || error "Code signature verification failed for $APP_PATH"

# ---------- DMG ----------

step "Building DMG"

DMG_NAME="$APP_NAME-$VERSION.dmg"
DMG_PATH="$BUILD_DIR/$DMG_NAME"
DMG_STAGING="$BUILD_DIR/dmg-staging"

rm -rf "$DMG_STAGING"
mkdir -p "$DMG_STAGING"
cp -a "$APP_PATH" "$DMG_STAGING/"
ln -s /Applications "$DMG_STAGING/Applications"
hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_STAGING" \
    -ov -format UDZO \
    "$DMG_PATH" \
    | tail -5
rm -rf "$DMG_STAGING"

[ -f "$DMG_PATH" ] || error "DMG was not created at $DMG_PATH"

# ---------- notarize + staple ----------

step "Notarizing DMG (this can take several minutes)"

xcrun notarytool submit "$DMG_PATH" \
    --keychain-profile "$KEYCHAIN_PROFILE" \
    --wait \
    2>&1 | tee "$BUILD_DIR/notarize.log" \
    || error "Notarization failed; see $BUILD_DIR/notarize.log"

if ! grep -q "status: Accepted" "$BUILD_DIR/notarize.log"; then
    echo "--- notarize.log ---" >&2
    cat "$BUILD_DIR/notarize.log" >&2
    error "Notarization did not return status: Accepted"
fi

step "Stapling notarization ticket"

xcrun stapler staple "$DMG_PATH" \
    || error "Stapler failed for $DMG_PATH"
xcrun stapler validate "$DMG_PATH" \
    || error "Stapler validation failed for $DMG_PATH"

# ---------- Sparkle signature ----------

step "Signing DMG for Sparkle"

SPARKLE_SIG_OUTPUT="$("$SPARKLE_TOOLS_DIR/bin/sign_update" "$DMG_PATH")" \
    || error "sign_update failed; have you run ./Sparkle-tools/bin/generate_keys?"
echo "$SPARKLE_SIG_OUTPUT"

# ---------- GitHub release ----------

step "Creating GitHub release"

printf "Release title (will be prefixed with '%s '): " "$VERSION"
read -r RELEASE_TITLE_INPUT
if [ -n "$RELEASE_TITLE_INPUT" ]; then
    RELEASE_TITLE="$VERSION - $RELEASE_TITLE_INPUT"
else
    RELEASE_TITLE="$VERSION"
fi

# Tag the current commit and push the tag.
if ! git rev-parse "$TAG" >/dev/null 2>&1; then
    git tag "$TAG"
fi
git push origin "$TAG" || error "Failed to push tag $TAG"

gh release create "$TAG" "$DMG_PATH" \
    --repo "$REPO" \
    --title "$RELEASE_TITLE" \
    --generate-notes \
    || error "gh release create failed"

DOWNLOAD_URL_PREFIX="https://github.com/$REPO/releases/download/$TAG/"
echo "Released $TAG: $DOWNLOAD_URL_PREFIX$DMG_NAME"

# ---------- appcast ----------

step "Generating appcast.xml"

APPCAST_DIR="$BUILD_DIR/appcast-assets"
mkdir -p "$APPCAST_DIR"

# Copy existing appcast (if any) so generate_appcast appends rather than replaces.
if [ -f "$PROJECT_DIR/appcast.xml" ]; then
    cp "$PROJECT_DIR/appcast.xml" "$APPCAST_DIR/"
fi

# Include ONLY the new DMG — don't pull old releases (causes "Duplicate updates"
# errors if older releases share a CFBundleVersion).
cp "$DMG_PATH" "$APPCAST_DIR/"

"$SPARKLE_TOOLS_DIR/bin/generate_appcast" \
    --download-url-prefix "$DOWNLOAD_URL_PREFIX" \
    -o "$APPCAST_DIR/appcast.xml" \
    "$APPCAST_DIR" \
    || error "generate_appcast failed"

cp "$APPCAST_DIR/appcast.xml" "$PROJECT_DIR/appcast.xml"

cd "$PROJECT_DIR"
git add appcast.xml
if ! git diff --cached --quiet; then
    git commit -m "Update appcast for $VERSION"
    git push origin HEAD || error "git push of appcast failed"
fi

# ---------- done ----------

step "DONE"

echo "Released $APP_NAME $VERSION"
echo "  DMG:     $DMG_PATH"
echo "  Release: https://github.com/$REPO/releases/tag/$TAG"
echo "  Appcast: https://raw.githubusercontent.com/$REPO/main/appcast.xml"
