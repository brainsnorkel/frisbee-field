# Frisbee Field AR App

An iOS augmented reality application for setting up and measuring Ultimate Frisbee fields using AR markers.

## Features

- **AR Marker Selection**: Tap on physical field markers in the AR view to define field boundaries
- **Automatic Field Calculation**: Select two markers and the app calculates the proportionally sized field
- **Visual Field Overlay**: See the complete field layout with measurements in AR
- **Marker Placement Guidance**: Virtual markers show where to place remaining physical markers
- **Real-time Measurements**: Distance and dimension measurements displayed in real-time
- **Smart Field Naming**: Automatic location detection identifies nearby landmarks, streets, and suburbs within 500m radius to suggest meaningful field names for saving and recreation

## Requirements

- iOS 15.0 or later
- Device with ARKit support (iPhone 6s or later, iPad Pro, iPad 5th generation or later)
- Camera permission
- Location permission (for field naming feature)

## Field Specifications

The app uses standard Ultimate Frisbee field dimensions:
- **Field Length**: 100 meters
- **Field Width**: 37 meters
- **End Zone Depth**: 25 meters each
- **Total Length**: 150 meters (including both end zones)

## How to Use

1. **Launch the app** and grant camera and location permissions when prompted
2. **View location info** - the app automatically detects and displays the field name based on nearby landmarks
3. **Point your camera** at a flat surface
4. **Tap on the first field marker** - this establishes one corner of the field
5. **Tap on the second field marker** - this defines the field length and orientation
6. **View the calculated field** - the app will overlay the complete field with measurements
7. **Follow the guides** - semi-transparent markers show where to place the remaining physical markers
8. **Confirm the field** when satisfied with the layout

## Project Structure

```
FrisbeeField/
├── FrisbeeFieldApp.swift      # Main app entry point
├── ContentView.swift           # Main UI with AR view and controls
├── ARViewModel.swift           # State management and field calculations
├── ARViewContainer.swift       # AR view with RealityKit integration
├── LocationManager.swift       # Location services and field naming
├── Info.plist                  # App configuration and permissions
├── Assets.xcassets/            # App assets and icons
├── .swiftlint.yml              # Code linting configuration
└── README.md                   # This file
```

## Implementation Details

### Technologies
- **ARKit**: World tracking and plane detection
- **RealityKit**: 3D rendering and entity management
- **CoreLocation**: GPS location tracking and reverse geocoding
- **MapKit**: Nearby landmark and point of interest search
- **SwiftUI**: Modern declarative UI
- **Combine**: Reactive data flow

### Key Components

#### ARViewModel
Manages the application state including:
- Marker selection workflow
- Field dimension calculations
- Distance measurements
- State transitions
- Location manager integration

#### ARViewContainer
Handles AR functionality:
- Tap gesture detection
- Raycasting to detect surface positions
- 3D entity rendering (markers, lines, labels)
- Camera tracking

#### LocationManager
Provides location-based field naming:
- GPS location tracking with CoreLocation
- Reverse geocoding for address details (street, suburb)
- MapKit search for nearby landmarks and POI within 500m
- Smart field name generation based on proximity
- Real-time location updates

#### Field Calculation
The app uses the two selected markers to:
1. Calculate the distance between them
2. Determine field orientation
3. Compute perpendicular direction for width
4. Scale standard field dimensions proportionally
5. Generate all 8 corner marker positions

## Building the App

### Using Xcode

1. Open the project folder in Xcode
2. Select your target device or simulator
3. Build and run (⌘R)

### Minimum Configuration

Create an Xcode project with:
- **Product Name**: FrisbeeField
- **Interface**: SwiftUI
- **Language**: Swift
- **Minimum Deployment**: iOS 15.0

Add all `.swift` files to the project and ensure `Info.plist` is set as the project's Info.plist file.

## Troubleshooting

**AR not working**: Ensure your device supports ARKit and you've granted camera permissions

**Markers not placing**: Make sure you're tapping on a detected horizontal surface (floor/ground)

**Field not appearing**: Verify that both markers have been placed successfully

**Location not showing**: Ensure location permissions are granted in Settings → Privacy → Location Services

**No landmarks found**: The app searches within 500m radius - you may be in an area without registered landmarks or POIs

## Future Enhancements

- [x] Smart field naming with location detection
- [ ] Save field configurations with location data
- [ ] Support for different field types (soccer, football, etc.)
- [ ] Share field layouts
- [ ] Measurement units toggle (meters/yards)
- [ ] Marker labeling and numbering
- [ ] Photo capture of AR field layout
- [ ] Field history and favorites

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome! Please open an issue or submit a pull request.
