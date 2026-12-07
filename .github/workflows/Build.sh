#!/bin/bash

# This script uses xcodebuild to build the extension
# Note: GitHub Actions macOS runners have Xcode installed.

echo "Building AutoKeyboard..."

# Set the scheme and destination
xcodebuild \
  -project AutoKeyboard.xcodeproj \
  -scheme AutoKeyboard \
  -destination 'generic/platform=iOS' \
  clean build

echo "Build complete!"
