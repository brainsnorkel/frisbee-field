//
//  ARViewModel.swift
//  FrisbeeField
//
//  View model managing AR state and marker selection
//

import SwiftUI
import ARKit
import Combine
// TODO: Add CoreLocation import for future location saving feature
// import CoreLocation

final class ARViewModel: ObservableObject {
    @Published internal var currentInstruction: String = "Tap on the first field marker"
    @Published internal var currentDistance: Double?
    @Published internal var canConfirmField: Bool = false

    // Location manager for field naming
    internal let locationManager = LocationManager()

    // Marker positions
    internal var firstMarkerPosition: simd_float3?
    internal var secondMarkerPosition: simd_float3?

    // Field state
    enum FieldState {
        case selectingFirstMarker
        case selectingSecondMarker
        case fieldCalculated
        case guidingPlacement
    }

    @Published internal var state: FieldState = .selectingFirstMarker

    // Field dimensions (standard Ultimate Frisbee field)
    private let fieldLength: Float = 100.0  // meters (100m + 2x25m endzones = 150m total)
    private let fieldWidth: Float = 37.0    // meters
    private let endZoneDepth: Float = 25.0  // meters

    // Calculated field corners and markers
    internal var fieldCorners: [simd_float3] = []
    internal var markerPositions: [simd_float3] = []

    // Initialize and start location tracking
    init() {
        locationManager.requestPermission()
        locationManager.startTracking()
    }

    // TODO: Future Feature - Location Saving & Management
    // See FUTURE_FEATURES.md for detailed specifications
    // Add properties for:
    // - CLLocationManager for GPS coordinates
    // - CLGeocoder for reverse geocoding (auto-suggest field names)
    // - @Published var savedFields: [SavedField] = []
    // - Persistent storage (CoreData or Codable with FileManager)

    // Handle tap on screen - convert to 3D world position
    internal func handleTap(at position: simd_float3) {
        switch state {
        case .selectingFirstMarker:
            firstMarkerPosition = position
            currentInstruction = "Tap on the second field marker"
            state = .selectingSecondMarker

        case .selectingSecondMarker:
            secondMarkerPosition = position
            calculateField()
            currentInstruction = "Field calculated! Place markers at highlighted positions"
            state = .fieldCalculated
            canConfirmField = true

        default:
            break
        }
    }

    // Calculate field dimensions and marker positions based on two points
    private func calculateField() {
        guard let first = firstMarkerPosition,
              let second = secondMarkerPosition else { return }

        // Calculate distance between markers
        let distance = simd_distance(first, second)
        currentDistance = Double(distance)

        // Direction vector from first to second marker
        let direction = simd_normalize(second - first)

        // Perpendicular vector for width
        let perpendicular = simd_float3(-direction.z, 0, direction.x)

        // Scale factor based on detected distance
        // Assume the two markers represent one side of the field
        let scaleFactor = distance / fieldLength

        // Calculate field corners
        let scaledWidth = fieldWidth * scaleFactor
        let halfWidth = scaledWidth / 2.0

        // Four corners of the main field (excluding endzones)
        let corner1 = first - (perpendicular * halfWidth)
        let corner2 = first + (perpendicular * halfWidth)
        let corner3 = second + (perpendicular * halfWidth)
        let corner4 = second - (perpendicular * halfWidth)

        fieldCorners = [corner1, corner2, corner3, corner4]

        // Calculate endzone corners
        let scaledEndZone = endZoneDepth * scaleFactor
        let endZone1_1 = corner1 - (direction * scaledEndZone)
        let endZone1_2 = corner2 - (direction * scaledEndZone)
        let endZone2_1 = corner4 + (direction * scaledEndZone)
        let endZone2_2 = corner3 + (direction * scaledEndZone)

        // All marker positions (8 corners total)
        markerPositions = [
            endZone1_1, endZone1_2,  // Endzone 1
            corner1, corner2,         // Field start
            corner4, corner3,         // Field end
            endZone2_1, endZone2_2    // Endzone 2
        ]
    }

    internal func confirmField() {
        state = .guidingPlacement
        currentInstruction = "Field confirmed! Follow the guide to place markers"

        // TODO: Future Feature - Save Field Location
        // See FUTURE_FEATURES.md for detailed specifications
        // Add functionality to:
        // 1. Capture GPS coordinates using CLLocationManager
        // 2. Reverse geocode to get suggested field name (park name, address)
        // 3. Prompt user to save field with custom name
        // 4. Store field configuration with SavedField model
        // 5. Persist to CoreData or file storage
    }

    internal func reset() {
        firstMarkerPosition = nil
        secondMarkerPosition = nil
        fieldCorners = []
        markerPositions = []
        currentDistance = nil
        canConfirmField = false
        state = .selectingFirstMarker
        currentInstruction = "Tap on the first field marker"
    }
}
