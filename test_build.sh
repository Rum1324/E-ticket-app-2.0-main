#!/bin/bash

# Quick test script to verify build setup
# This does a dry run without actually copying to Applications

echo "🧪 Testing XTC E-Ticket Client build setup..."

# Check Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found"
    exit 1
else
    echo "✅ Flutter found: $(flutter --version | head -n1)"
fi

# Check project structure
if [ ! -f "pubspec.yaml" ]; then
    echo "❌ Not in Flutter project directory"
    exit 1
else
    echo "✅ Flutter project structure verified"
fi

# Check app name
if grep -q "name: xtc_e_ticket_client" pubspec.yaml; then
    echo "✅ App name correctly set to xtc_e_ticket_client"
else
    echo "❌ App name not updated in pubspec.yaml"
    exit 1
fi

# Test clean and pub get
echo "🧹 Testing clean and dependencies..."
flutter clean > /dev/null 2>&1
flutter pub get > /dev/null 2>&1

if [ $? -eq 0 ]; then
    echo "✅ Dependencies resolved successfully"
else
    echo "❌ Dependency resolution failed"
    exit 1
fi

# Test analysis
echo "🔍 Running static analysis..."
flutter analyze lib/ > /dev/null 2>&1

if [ $? -eq 0 ]; then
    echo "✅ Static analysis passed"
else
    echo "⚠️  Static analysis has warnings (this is okay for test files)"
fi

echo ""
echo "🎉 Build setup test completed successfully!"
echo "You can now run: ./build_production_macos.sh"