//
//  LocationManager.swift
//  FrisbeeField
//
//  Manages location services, reverse geocoding, and nearby landmark detection
//

import Foundation
import CoreLocation
import MapKit
import Combine

final class LocationManager: NSObject, ObservableObject {
    @Published internal var locationName: String = "Detecting location..."
    @Published internal var suburb: String = ""
    @Published internal var street: String = ""
    @Published internal var nearbyLandmark: String = ""
    @Published internal var suggestedFieldName: String = ""
    @Published internal var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let locationManager = CLLocationManager()
    private var currentLocation: CLLocation?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 50 // Update every 50 meters
    }

    // Request location permissions
    internal func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    // Start tracking location
    internal func startTracking() {
        locationManager.startUpdatingLocation()
    }

    // Stop tracking location
    internal func stopTracking() {
        locationManager.stopUpdatingLocation()
    }

    // Reverse geocode location to get address details
    private func reverseGeocodeLocation(_ location: CLLocation) {
        let geocoder = CLGeocoder()

        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let self = self else { return }

            if let error = error {
                print("Reverse geocoding error: \(error.localizedDescription)")
                self.locationName = "Location unavailable"
                return
            }

            guard let placemark = placemarks?.first else {
                self.locationName = "Unknown location"
                return
            }

            // Extract address components
            self.street = placemark.thoroughfare ?? ""
            self.suburb = placemark.locality ?? placemark.subLocality ?? ""

            // Build location name from available components
            var nameParts: [String] = []

            if let name = placemark.name, !name.isEmpty {
                nameParts.append(name)
            }
            if let thoroughfare = placemark.thoroughfare, !thoroughfare.isEmpty {
                nameParts.append(thoroughfare)
            }
            if let locality = placemark.locality, !locality.isEmpty {
                nameParts.append(locality)
            }

            self.locationName = nameParts.isEmpty ? "Unknown location" : nameParts.joined(separator: ", ")

            // Find nearby landmarks
            self.findNearbyLandmarks(location)
        }
    }

    // Search for nearby points of interest (landmarks, parks, sports facilities)
    private func findNearbyLandmarks(_ location: CLLocation) {
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = "park sports field recreation"
        searchRequest.region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: 1000, // 1km radius
            longitudinalMeters: 1000
        )

        let search = MKLocalSearch(request: searchRequest)
        search.start { [weak self] response, error in
            guard let self = self else { return }

            if let error = error {
                print("Landmark search error: \(error.localizedDescription)")
                self.generateSuggestedFieldName()
                return
            }

            // Find the closest landmark within 500m
            let mapItems = response?.mapItems ?? []
            let nearbyItems = mapItems.filter { item in
                let itemLocation = CLLocation(
                    latitude: item.placemark.coordinate.latitude,
                    longitude: item.placemark.coordinate.longitude
                )
                let distance = location.distance(from: itemLocation)
                return distance <= 500 // Within 500 meters
            }.sorted { item1, item2 in
                // Sort by distance
                let loc1 = CLLocation(
                    latitude: item1.placemark.coordinate.latitude,
                    longitude: item1.placemark.coordinate.longitude
                )
                let loc2 = CLLocation(
                    latitude: item2.placemark.coordinate.latitude,
                    longitude: item2.placemark.coordinate.longitude
                )
                return location.distance(from: loc1) < location.distance(from: loc2)
            }

            // Get the closest landmark
            if let closestLandmark = nearbyItems.first {
                self.nearbyLandmark = closestLandmark.name ?? ""

                // Calculate distance for context
                let landmarkLocation = CLLocation(
                    latitude: closestLandmark.placemark.coordinate.latitude,
                    longitude: closestLandmark.placemark.coordinate.longitude
                )
                let distance = location.distance(from: landmarkLocation)
                let distanceText = distance < 100 ? "at" : String(format: "%.0fm from", distance)

                print("Found landmark: \(self.nearbyLandmark) (\(distanceText))")
            }

            self.generateSuggestedFieldName()
        }
    }

    // Generate a suggested field name based on location data
    private func generateSuggestedFieldName() {
        var nameParts: [String] = []

        // Priority: Landmark > Street > Suburb
        if !nearbyLandmark.isEmpty {
            // Clean up landmark name (remove common suffixes)
            let cleanedLandmark = nearbyLandmark
                .replacingOccurrences(of: " Park", with: "")
                .replacingOccurrences(of: " Recreation", with: "")
                .replacingOccurrences(of: " Sports", with: "")
                .replacingOccurrences(of: " Field", with: "")
                .trimmingCharacters(in: .whitespaces)
            nameParts.append(cleanedLandmark)
        } else if !street.isEmpty {
            nameParts.append(street)
        } else if !suburb.isEmpty {
            nameParts.append(suburb)
        }

        // Add "Field" suffix if we have a name
        if !nameParts.isEmpty {
            suggestedFieldName = "\(nameParts.joined(separator: " ")) Field"
        } else {
            suggestedFieldName = "Frisbee Field"
        }
    }

    // Get a formatted location summary
    internal func getLocationSummary() -> String {
        var parts: [String] = []

        if !nearbyLandmark.isEmpty {
            parts.append("📍 \(nearbyLandmark)")
        }
        if !street.isEmpty {
            parts.append("🛣️ \(street)")
        }
        if !suburb.isEmpty {
            parts.append("🏘️ \(suburb)")
        }

        return parts.isEmpty ? "Location unavailable" : parts.joined(separator: "\n")
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startTracking()
        case .denied, .restricted:
            locationName = "Location access denied"
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        currentLocation = location

        // Reverse geocode to get address and landmarks
        reverseGeocodeLocation(location)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location manager error: \(error.localizedDescription)")
        locationName = "Location error"
    }
}
