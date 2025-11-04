# Future Features

This document outlines planned features and enhancements for the Frisbee Field AR app.

## 1. Location Saving & Management

### Overview
Enable users to save field configurations with location data and custom names, allowing them to return to previously configured fields.

### Core Features

#### 1.1 Save Field Location
- **Location Capture**: Use CoreLocation to capture GPS coordinates when a field is confirmed
- **Geocoding Service**: Integrate reverse geocoding (Apple's CLGeocoder or MapKit) to automatically suggest field names based on location
  - Park names
  - Street addresses
  - Neighborhood/locality
  - Custom landmarks
- **Custom Naming**: Allow users to override auto-suggested names with custom field names
- **Metadata Storage**: Save additional data:
  - Field dimensions and orientation
  - Marker positions (all 8 corners)
  - Date/time of field setup
  - GPS accuracy information
  - Optional user notes

#### 1.2 Persistent Storage
- **Storage Solution**: Use SwiftUI's Core Data or Swift's Codable with FileManager
- **Data Model**:
  ```swift
  struct SavedField: Codable, Identifiable {
      let id: UUID
      var name: String
      var location: CLLocationCoordinate2D
      var address: String?
      var fieldCorners: [SIMD3<Float>]
      var markerPositions: [SIMD3<Float>]
      var fieldOrientation: Float
      var dateCreated: Date
      var lastModified: Date
      var notes: String?
      var gpsAccuracy: CLLocationAccuracy
  }
  ```

#### 1.3 Field Library UI
- **Saved Fields List**: New view showing all saved fields
  - Display field names, locations, and last used dates
  - Search/filter by name or location
  - Sort by date, name, or proximity to current location
- **Quick Access**: Main menu button to navigate to saved fields
- **Field Selection**: Tap a saved field to:
  - View details
  - Load field configuration in AR
  - Navigate to that location (Maps integration)

### Technical Requirements
- **Permissions**: Location permission (NSLocationWhenInUseUsageDescription)
- **Frameworks**: CoreLocation, MapKit, CoreData (or Codable)
- **API Integration**: CLGeocoder for reverse geocoding
- **Error Handling**: Handle GPS unavailability, geocoding failures, storage errors

---

## 2. Field Editing

### Overview
Allow users to modify saved field configurations without starting from scratch.

### Core Features

#### 2.1 Edit Field Name
- **In-Place Editing**: Tap field name to edit
- **Validation**: Ensure non-empty names, character limits
- **Auto-Save**: Automatically save changes

#### 2.2 Edit Location Data
- **Manual Address Update**: Allow users to manually edit the address/location name
- **Re-Geocode**: Option to refresh location data based on current GPS position
- **Update Coordinates**: Advanced option to manually adjust GPS coordinates

#### 2.3 Edit Field Configuration
- **Adjust Markers**: In AR mode, allow repositioning of individual markers
  - Tap marker to select
  - Drag to new position
  - Recalculate field boundaries in real-time
- **Rotate Field**: Gesture controls to rotate entire field layout
- **Scale Adjustment**: Fine-tune field dimensions while maintaining proportions

#### 2.4 Edit Metadata
- **Notes Field**: Add/edit custom notes about the field
  - Surface conditions
  - Best entrance/parking
  - Field availability
  - Local rules or restrictions

#### 2.5 Delete Fields
- **Swipe to Delete**: iOS-standard swipe gesture on saved field list
- **Confirmation Dialog**: Prevent accidental deletions
- **Bulk Delete**: Select multiple fields for deletion

### UI/UX Considerations
- Clear "Edit" mode toggle
- Visual feedback for unsaved changes
- Undo/redo functionality for marker adjustments
- Cancel option to discard changes

---

## 3. Satellite Photo Integration (Stretch Goal)

### Overview
Display field configuration overlaid on satellite/aerial imagery for better context and visualization.

### Core Features

#### 3.1 Satellite Map View
- **Map Integration**: Use MapKit with satellite imagery
- **Field Overlay**: Render field boundaries, markers, and endzones on satellite view
- **Synchronized Views**: Toggle between AR view and satellite map view
- **Zoom Controls**: Pinch to zoom, pan to explore

#### 3.2 Advanced Visualization
- **2D Top-Down View**: Bird's eye view of field layout on satellite imagery
- **Alignment Tools**:
  - Rotate field overlay to match actual ground features
  - Adjust positioning with drag gestures
  - Snap to detected field markings (if visible on satellite image)
- **Multi-Layer Display**:
  - Satellite base layer
  - Field boundary overlay
  - Marker position indicators
  - Measurement annotations
  - Optional: Compass/bearing indicators

#### 3.3 Hybrid AR-Map Mode
- **Split View**: Show AR camera feed and satellite map side-by-side
- **Picture-in-Picture**: Small satellite map overlay in corner of AR view
- **Orientation Sync**: Match field orientation between AR and map views

#### 3.4 Offline Satellite Imagery
- **Cache Tiles**: Download and cache satellite imagery for offline use
- **Region Selection**: Allow users to pre-download specific areas
- **Storage Management**: Settings to manage cached map data

### Advanced Features (Optional)
- **3D Terrain Mapping**: Use ARKit's LiDAR (on supported devices) to create 3D terrain model
- **Photo Capture**: Take photos of field setup and attach to saved field records
- **Share Location**: Export field configuration with map image to share with team
- **Weather Overlay**: Show wind direction/speed on satellite view (useful for frisbee)

### Technical Requirements
- **Frameworks**: MapKit, MapKit Snapshots API
- **API Services**: Apple Maps satellite imagery (included with MapKit)
- **Alternative Services**: Google Maps SDK, Mapbox (require API keys)
- **Storage**: Caching mechanism for offline satellite tiles
- **Performance**: Efficient rendering of overlays on map view
- **Coordinate Conversion**: Transform AR world coordinates to GPS coordinates accurately

### Challenges & Considerations
- **GPS Accuracy**: Consumer GPS typically accurate to 5-10 meters; may cause misalignment
- **Coordinate Transformation**: Converting ARKit local coordinates to GPS coordinates is complex
  - Requires compass heading (CMMotionManager)
  - Requires initial GPS position
  - AR drift over time may cause inaccuracy
- **Device Compatibility**: Satellite imagery quality varies by location
- **Data Usage**: Streaming satellite imagery requires internet connection
- **Privacy**: Ensure user understands location data usage

---

## Implementation Priority

### Phase 1: Core Location Saving (MVP)
1. Add GPS coordinate capture
2. Implement basic geocoding for suggested names
3. Create data model and storage
4. Build simple saved fields list UI
5. Add save/load functionality

### Phase 2: Editing Capabilities
1. Field name editing
2. Delete saved fields
3. Notes/metadata editing
4. Basic marker adjustment in AR

### Phase 3: Map Integration
1. Satellite view for saved fields
2. Field overlay on map
3. Toggle between AR and map views

### Phase 4: Advanced Features (Stretch)
1. Offline map caching
2. Advanced AR-map synchronization
3. Photo attachments
4. Sharing functionality

---

## Resources & References

### Apple Frameworks
- [CoreLocation Documentation](https://developer.apple.com/documentation/corelocation)
- [MapKit Documentation](https://developer.apple.com/documentation/mapkit)
- [CLGeocoder Documentation](https://developer.apple.com/documentation/corelocation/clgeocoder)
- [CoreData Documentation](https://developer.apple.com/documentation/coredata)

### Coordinate Conversion
- [Converting ARKit coordinates to GPS coordinates](https://developer.apple.com/forums/thread/91410)
- ARKit + CoreLocation integration tutorials

### UI/UX Patterns
- iOS Human Interface Guidelines - Maps
- AR + Map hybrid interface examples

---

## Community Input Welcome!

Have ideas for additional features? Please open an issue or discussion on the project repository!
