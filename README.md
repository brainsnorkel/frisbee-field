# Frisbee Field AR App

An iOS augmented reality application for setting up and measuring Ultimate Frisbee fields using AR markers.

## Features

- **AR Marker Selection**: Tap on physical field markers in the AR view to define field boundaries
- **Automatic Field Calculation**: Select two markers and the app calculates the proportionally sized field
- **Visual Field Overlay**: See the complete field layout with measurements in AR
- **Marker Placement Guidance**: Virtual markers show where to place remaining physical markers
- **Real-time Measurements**: Distance and dimension measurements displayed in real-time

## Requirements

- iOS 15.0 or later
- Device with ARKit support (iPhone 6s or later, iPad Pro, iPad 5th generation or later)
- Camera permission

## Field Specifications

The app uses standard Ultimate Frisbee field dimensions:
- **Field Length**: 100 meters
- **Field Width**: 37 meters
- **End Zone Depth**: 25 meters each
- **Total Length**: 150 meters (including both end zones)

## How to Use

1. **Launch the app** and point your camera at a flat surface
2. **Tap on the first field marker** - this establishes one corner of the field
3. **Tap on the second field marker** - this defines the field length and orientation
4. **View the calculated field** - the app will overlay the complete field with measurements
5. **Follow the guides** - semi-transparent markers show where to place the remaining physical markers
6. **Confirm the field** when satisfied with the layout

## Project Structure

```
FrisbeeField/
├── FrisbeeFieldApp.swift      # Main app entry point
├── ContentView.swift           # Main UI with AR view and controls
├── ARViewModel.swift           # State management and field calculations
├── ARViewContainer.swift       # AR view with RealityKit integration
├── Info.plist                  # App configuration and permissions
├── README.md                   # This file
└── FUTURE_FEATURES.md          # Planned features and roadmap
```

## Implementation Details

### AR Technology
- **ARKit**: World tracking and plane detection
- **RealityKit**: 3D rendering and entity management
- **SwiftUI**: Modern declarative UI

### Key Components

#### ARViewModel
Manages the application state including:
- Marker selection workflow
- Field dimension calculations
- Distance measurements
- State transitions

#### ARViewContainer
Handles AR functionality:
- Tap gesture detection
- Raycasting to detect surface positions
- 3D entity rendering (markers, lines, labels)
- Camera tracking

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

## Future Enhancements

### Planned Features

See **[FUTURE_FEATURES.md](FUTURE_FEATURES.md)** for detailed specifications on upcoming features:

**Priority Features:**
- [ ] **Location Saving & Management**: Save field configurations with GPS location and auto-suggested names from geocoding services
- [ ] **Field Editing**: Edit saved field names, locations, notes, and adjust marker positions
- [ ] **Satellite Photo Integration** (Stretch Goal): Display field overlay on satellite imagery with hybrid AR-map views

**Additional Enhancements:**
- [ ] Support for different field types (soccer, football, etc.)
- [ ] Share field layouts with team members
- [ ] Measurement units toggle (meters/yards)
- [ ] Photo capture of AR field layout
- [ ] Offline map caching for saved fields

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome! Please open an issue or submit a pull request.
