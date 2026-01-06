#!/bin/bash

# XTC E-Ticket Client - Production Build Script for macOS
# This script builds the Flutter app for production and copies it to Applications folder

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# App configuration
APP_NAME="XTC E-Ticket Client"
APP_BUNDLE_NAME="XTC E-Ticket Client.app"
BUILD_DIR="build/macos/Build/Products/Release"
APPLICATIONS_DIR="/Applications"

echo -e "${BLUE}🚀 Starting XTC E-Ticket Client Production Build${NC}"
echo "=============================================="

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter is not installed or not in PATH${NC}"
    echo "Please install Flutter: https://docs.flutter.dev/get-started/install"
    exit 1
fi

# Check if we're in the correct directory
if [ ! -f "pubspec.yaml" ]; then
    echo -e "${RED}❌ pubspec.yaml not found. Please run this script from the Flutter project root directory.${NC}"
    exit 1
fi

# Verify app name in pubspec.yaml
if ! grep -q "name: xtc_e_ticket_client" pubspec.yaml; then
    echo -e "${RED}❌ App name mismatch in pubspec.yaml${NC}"
    exit 1
fi

echo -e "${YELLOW}📦 Step 1: Cleaning previous builds...${NC}"
flutter clean

echo -e "${YELLOW}📥 Step 2: Getting dependencies...${NC}"
flutter pub get

echo -e "${YELLOW}🔍 Step 3: Running static analysis...${NC}"
flutter analyze lib/ || echo -e "${YELLOW}⚠️  Static analysis has warnings, but continuing with build...${NC}"

echo -e "${YELLOW}🏗️  Step 4: Building for macOS (Release mode)...${NC}"
flutter build macos --release

# Check if build was successful
if [ ! -d "$BUILD_DIR/$APP_BUNDLE_NAME" ]; then
    echo -e "${RED}❌ Build failed. App bundle not found at $BUILD_DIR/$APP_BUNDLE_NAME${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Build completed successfully!${NC}"

# Get app bundle size
APP_SIZE=$(du -sh "$BUILD_DIR/$APP_BUNDLE_NAME" | cut -f1)
echo -e "${BLUE}📊 App bundle size: $APP_SIZE${NC}"

echo -e "${YELLOW}📦 Step 5: Creating release zip file...${NC}"

# Create zip file for GitHub release
RELEASE_ZIP="XTC_e-ticket-client.zip"
cd "$BUILD_DIR"
zip -r "$RELEASE_ZIP" "$APP_BUNDLE_NAME"
cd - > /dev/null

# Move zip to project root for easy access
mv "$BUILD_DIR/$RELEASE_ZIP" "./"

if [ -f "$RELEASE_ZIP" ]; then
    ZIP_SIZE=$(du -sh "$RELEASE_ZIP" | cut -f1)
    echo -e "${GREEN}✅ Release zip created: $RELEASE_ZIP ($ZIP_SIZE)${NC}"
else
    echo -e "${RED}❌ Failed to create release zip${NC}"
    exit 1
fi

echo -e "${YELLOW}🔐 Step 6: Checking app permissions and signing...${NC}"

# Check if the app is properly signed (optional, but recommended)
if command -v codesign &> /dev/null; then
    echo "Checking code signature..."
    codesign -dv "$BUILD_DIR/$APP_BUNDLE_NAME" 2>/dev/null || echo "App is not code-signed (this is okay for local distribution)"
fi

echo -e "${YELLOW}📂 Step 7: Copying to Applications folder...${NC}"

# Check if Applications directory exists and is writable
if [ ! -d "$APPLICATIONS_DIR" ]; then
    echo -e "${RED}❌ Applications directory not found: $APPLICATIONS_DIR${NC}"
    exit 1
fi

# Remove existing app if it exists
if [ -d "$APPLICATIONS_DIR/$APP_BUNDLE_NAME" ]; then
    echo -e "${YELLOW}🗑️  Removing existing app from Applications...${NC}"
    rm -rf "$APPLICATIONS_DIR/$APP_BUNDLE_NAME"
fi

# Copy the app to Applications
echo -e "${BLUE}📋 Copying $APP_BUNDLE_NAME to $APPLICATIONS_DIR...${NC}"
cp -R "$BUILD_DIR/$APP_BUNDLE_NAME" "$APPLICATIONS_DIR/"

# Verify the copy was successful
if [ -d "$APPLICATIONS_DIR/$APP_BUNDLE_NAME" ]; then
    echo -e "${GREEN}✅ Successfully installed $APP_NAME to Applications folder!${NC}"
else
    echo -e "${RED}❌ Failed to copy app to Applications folder${NC}"
    exit 1
fi

# Set proper permissions
echo -e "${YELLOW}🔧 Setting proper permissions...${NC}"
chmod -R 755 "$APPLICATIONS_DIR/$APP_BUNDLE_NAME"

echo ""
echo -e "${GREEN}🎉 Production build completed successfully!${NC}"
echo "=============================================="
echo -e "${BLUE}App Location:${NC} $APPLICATIONS_DIR/$APP_BUNDLE_NAME"
echo -e "${BLUE}Bundle Size:${NC} $APP_SIZE"
echo -e "${BLUE}Release Zip:${NC} $RELEASE_ZIP (ready for GitHub release)"
echo ""
echo -e "${GREEN}You can now launch the app from:${NC}"
echo -e "• Applications folder in Finder"
echo -e "• Spotlight search (⌘+Space and type 'XTC E-Ticket')"
echo -e "• Launchpad"
echo ""
echo -e "${YELLOW}Note:${NC} On first launch, you may need to allow the app in System Preferences > Security & Privacy"
echo ""
echo -e "${BLUE}📋 GitHub Release Instructions:${NC}"
echo -e "1. Go to your GitHub repository"
echo -e "2. Click 'Releases' → 'Create a new release'"
echo -e "3. Upload the file: $RELEASE_ZIP"
echo -e "4. Add release notes and publish"
echo ""

# Optional: Open Applications folder
read -p "Open Applications folder now? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open "$APPLICATIONS_DIR"
fi

echo -e "${GREEN}Build script completed! 🚀${NC}"