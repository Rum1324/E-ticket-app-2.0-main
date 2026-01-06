# XTC E-Ticket Client - Build Instructions

## Quick Start

To build the production version of XTC E-Ticket Client for macOS and install it to the Applications folder:

```bash
./build_production_macos.sh
```

## What the Build Script Does

1. **Validates Environment**
   - Checks if Flutter is installed
   - Verifies project structure
   - Confirms app name configuration

2. **Prepares Build**
   - Cleans previous builds (`flutter clean`)
   - Downloads dependencies (`flutter pub get`)
   - Runs static analysis (`flutter analyze`)

3. **Builds App**
   - Creates optimized release build for macOS
   - Generates `XTC E-Ticket Client.app` bundle

4. **Deploys App**
   - Removes any existing version from Applications
   - Copies new version to `/Applications/`
   - Sets proper permissions

5. **Verification**
   - Confirms successful installation
   - Shows app size and location
   - Provides launch instructions

## Manual Build (Alternative)

If you prefer to build manually:

```bash
# Clean and prepare
flutter clean
flutter pub get

# Build for macOS
flutter build macos --release

# The app will be located at:
# build/macos/Build/Products/Release/XTC E-Ticket Client.app
```

## Requirements

- **Flutter SDK**: Latest stable version
- **macOS**: 10.14 or later
- **Xcode**: 12.0 or later (for building)
- **Disk Space**: ~200MB for build process

## App Configuration

- **App Name**: XTC E-Ticket Client
- **Bundle ID**: com.xtc.eticket.client
- **Package Name**: xtc_e_ticket_client

## Launch the App

After building, you can launch the app from:

- **Applications folder** in Finder
- **Spotlight search** (⌘+Space, type "XTC E-Ticket")
- **Launchpad**

## First Launch Notes

- On first launch, macOS may show a security warning
- Go to **System Preferences > Security & Privacy** to allow the app
- This is normal for unsigned applications

## Troubleshooting

### Build Fails
```bash
# Clean everything and retry
flutter clean
flutter pub get
flutter doctor
./build_production_macos.sh
```

### Permission Denied
```bash
# Make script executable
chmod +x build_production_macos.sh
```

### App Won't Launch
- Check System Preferences > Security & Privacy
- Allow app to run from identified developers
- Try right-click > Open instead of double-click

## Development vs Production

- **Development**: Use `flutter run -d macos` for hot reload
- **Production**: Use this build script for optimized, deployable app

## Support

For issues with the build process, check:
1. Flutter installation: `flutter doctor`
2. Xcode command line tools: `xcode-select --install`
3. macOS development setup: [Flutter macOS setup guide](https://docs.flutter.dev/get-started/install/macos)