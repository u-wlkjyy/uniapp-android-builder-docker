#!/bin/bash
set -e

echo "--> Entering Android project directory..."
cd /workspace/android-project

echo "--> Granting execution permission to gradlew..."
chmod +x ./gradlew

echo "--> Starting Gradle build..."
./gradlew :simpleDemo:assembleRelease

echo "--> Build finished successfully! Copying APK to output..."
mkdir -p /workspace/output
cp simpleDemo/build/outputs/apk/release/*.apk /workspace/output/

echo "--> APK is ready!"