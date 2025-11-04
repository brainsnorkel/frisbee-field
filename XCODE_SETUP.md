# Xcode Project Setup Guide

This document provides instructions for setting up the FrisbeeField iOS app in Xcode.

## Prerequisites

- Xcode 14.0 or later
- iOS 15.0+ deployment target
- macOS for development

## Creating the Xcode Project

Since this repository contains Swift source files without an Xcode project file, you'll need to create one:

### Option 1: Using Xcode GUI (Recommended)

1. **Open Xcode**

2. **Create New Project**
   - File → New → Project
   - Select iOS → App
   - Click Next

3. **Configure Project**
   - **Product Name**: `FrisbeeField`
   - **Team**: Select your development team
   - **Organization Identifier**: `com.frisbee` (or your own)
   - **Bundle Identifier**: `com.frisbee.field`
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None
   - **Include Tests**: Optional
   - Click Next

4. **Save Project**
   - Navigate to the repository root directory
   - Choose "Create" (Xcode will create a project in this location)

5. **Replace Generated Files**
   - Delete the auto-generated Swift files from Xcode
   - In Finder, copy these files into the project:
     - `FrisbeeFieldApp.swift`
     - `ContentView.swift`
     - `ARViewModel.swift`
     - `ARViewContainer.swift`
   - Drag these files into Xcode's project navigator to add them

6. **Configure Info.plist**
   - In Xcode, select the project in the navigator
   - Select the FrisbeeField target
   - Go to the "Info" tab
   - Replace the default Info.plist with the provided `Info.plist` file
   - Or manually add the required keys:
     - `NSCameraUsageDescription`: "Camera access is required for AR field marker placement and visualization"
     - `UIRequiredDeviceCapabilities`: Add "arkit" to the array

7. **Add Assets**
   - Replace the auto-generated Assets.xcassets with the provided one

### Option 2: Using Command Line with xcodebuild

```bash
# This is more advanced and requires creating a project programmatically
# For most users, Option 1 is recommended
```

## Project Configuration

### Build Settings

1. **General Tab**
   - **Display Name**: Frisbee Field
   - **Bundle Identifier**: com.frisbee.field
   - **Version**: 1.0
   - **Build**: 1
   - **Minimum Deployments**: iOS 15.0

2. **Signing & Capabilities**
   - Select your development team
   - Enable "Automatically manage signing" (recommended)

3. **Build Settings**
   - **Swift Language Version**: Swift 5.0
   - **iOS Deployment Target**: 15.0

### Required Frameworks

The following frameworks should be automatically linked:
- SwiftUI
- ARKit
- RealityKit
- Combine
- UIKit

## SwiftLint Integration (Optional but Recommended)

1. **Install SwiftLint**
   ```bash
   brew install swiftlint
   ```

2. **Add Build Phase**
   - In Xcode, select the project
   - Select the FrisbeeField target
   - Go to "Build Phases"
   - Click "+" and select "New Run Script Phase"
   - Add this script:
   ```bash
   if which swiftlint >/dev/null; then
     swiftlint
   else
     echo "warning: SwiftLint not installed, download from https://github.com/realm/SwiftLint"
   fi
   ```
   - Move this phase before "Compile Sources"

## Building the Project

1. **Select Target Device**
   - Choose a physical iOS device (AR requires a real device)
   - Simulators do not support ARKit

2. **Build and Run**
   - Press ⌘R or click the Run button
   - Grant camera permissions when prompted

## Testing on Device

### Requirements
- iPhone 6s or later
- iPad Pro, iPad (5th generation or later)
- iOS 15.0 or later
- ARKit support

### Known Issues
- **Simulator**: ARKit is not available in the iOS Simulator
- **Permissions**: Ensure camera permissions are granted in Settings

## Code Signing

For distribution or testing on multiple devices:

1. **Development**
   - Use automatic signing with your Apple ID
   - Free for testing on your own devices

2. **Distribution**
   - Requires Apple Developer Program membership ($99/year)
   - Configure App Store or Ad Hoc distribution

## Troubleshooting

### "ARKit not available"
- Ensure you're running on a physical device
- Check that the device supports ARKit

### Build Errors
- Clean build folder (⇧⌘K)
- Delete DerivedData: `rm -rf ~/Library/Developer/Xcode/DerivedData`
- Verify all Swift files are added to the target

### Code Signing Issues
- Check that your team is selected
- Verify bundle identifier is unique
- Ensure provisioning profiles are up to date

## File Structure

```
FrisbeeField/
├── FrisbeeField.xcodeproj/          # Xcode project (you create this)
├── FrisbeeFieldApp.swift             # App entry point
├── ContentView.swift                 # Main UI
├── ARViewModel.swift                 # Business logic
├── ARViewContainer.swift             # AR view integration
├── Info.plist                        # App configuration
├── Assets.xcassets/                  # Asset catalog
│   └── AppIcon.appiconset/
├── .swiftlint.yml                    # Linting configuration
├── .gitignore                        # Git ignore rules
└── README.md                         # Project documentation
```

## Additional Resources

- [Apple ARKit Documentation](https://developer.apple.com/documentation/arkit/)
- [RealityKit Documentation](https://developer.apple.com/documentation/realitykit/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [SwiftLint Documentation](https://github.com/realm/SwiftLint)

## Next Steps

1. Create the Xcode project following Option 1 above
2. Build and test on a physical iOS device
3. Customize the app icon in Assets.xcassets
4. Configure code signing for your team
5. Test AR functionality in a well-lit environment with flat surfaces
