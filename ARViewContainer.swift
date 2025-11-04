//
//  ARViewContainer.swift
//  FrisbeeField
//
//  SwiftUI wrapper for AR view with tap gesture handling
//

import SwiftUI
import ARKit
import RealityKit

struct ARViewContainer: UIViewRepresentable {
    @ObservedObject var viewModel: ARViewModel

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        // Configure AR session
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        config.environmentTexturing = .automatic

        arView.session.run(config)

        // Add tap gesture recognizer
        let tapGesture = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        arView.addGestureRecognizer(tapGesture)

        // Store reference to AR view in coordinator
        context.coordinator.arView = arView

        return arView
    }

    func updateUIView(_ arView: ARView, context: Context) {
        // Update AR scene based on view model state
        context.coordinator.updateScene(arView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    final class Coordinator {
        internal var viewModel: ARViewModel
        internal weak var arView: ARView?

        // Entity references
        private var markerEntities: [ModelEntity] = []
        private var fieldLineEntities: [ModelEntity] = []
        private var measurementEntities: [ModelEntity] = []

        init(viewModel: ARViewModel) {
            self.viewModel = viewModel
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = arView else { return }

            let location = gesture.location(in: arView)

            // Perform raycast to find position in world
            let results = arView.raycast(
                from: location,
                allowing: .estimatedPlane,
                alignment: .horizontal
            )

            if let result = results.first {
                let position = result.worldTransform.columns.3
                let position3D = simd_float3(position.x, position.y, position.z)

                // Add visual marker at tap location
                addMarker(at: position3D, arView: arView, isSelected: true)

                // Update view model
                viewModel.handleTap(at: position3D)
            }
        }

        internal func updateScene(_ arView: ARView) {
            // Clear previous field visualization
            clearFieldVisualization(arView)

            // Draw field if calculated
            if viewModel.state == .fieldCalculated || viewModel.state == .guidingPlacement {
                drawField(arView)
                drawMarkerGuides(arView)
            }
        }

        private func addMarker(at position: simd_float3, arView: ARView, isSelected: Bool) {
            // Create a sphere marker
            let mesh = MeshResource.generateSphere(radius: 0.1)
            let material = SimpleMaterial(
                color: isSelected ? .systemBlue : .systemOrange,
                isMetallic: false
            )
            let entity = ModelEntity(mesh: mesh, materials: [material])
            entity.position = position

            let anchor = AnchorEntity(world: position)
            anchor.addChild(entity)
            arView.scene.addAnchor(anchor)

            markerEntities.append(entity)
        }

        private func drawField(_ arView: ARView) {
            guard !viewModel.fieldCorners.isEmpty else { return }

            // Draw field boundaries
            let corners = viewModel.fieldCorners
            drawLine(from: corners[0], to: corners[1], color: .white, arView: arView)
            drawLine(from: corners[1], to: corners[2], color: .white, arView: arView)
            drawLine(from: corners[2], to: corners[3], color: .white, arView: arView)
            drawLine(from: corners[3], to: corners[0], color: .white, arView: arView)

            // Draw endzones if marker positions available
            if viewModel.markerPositions.count >= 8 {
                let markers = viewModel.markerPositions
                // Endzone 1
                drawLine(from: markers[0], to: markers[1], color: .yellow, arView: arView)
                drawLine(from: markers[1], to: markers[3], color: .yellow, arView: arView)
                drawLine(from: markers[0], to: markers[2], color: .yellow, arView: arView)

                // Endzone 2
                drawLine(from: markers[4], to: markers[6], color: .yellow, arView: arView)
                drawLine(from: markers[5], to: markers[7], color: .yellow, arView: arView)
                drawLine(from: markers[6], to: markers[7], color: .yellow, arView: arView)
            }

            // Add measurements
            addMeasurement(
                from: corners[0],
                to: corners[3],
                label: String(format: "%.1fm", viewModel.currentDistance ?? 0),
                arView: arView
            )
        }

        private func drawMarkerGuides(_ arView: ARView) {
            // Draw guide markers at calculated positions
            for (index, position) in viewModel.markerPositions.enumerated() {
                // Skip the two already placed markers
                if index < 2 { continue }

                // Create guide marker (semi-transparent)
                let mesh = MeshResource.generateCylinder(height: 2.0, radius: 0.05)
                let material = SimpleMaterial(
                    color: UIColor.systemGreen.withAlphaComponent(0.5),
                    isMetallic: false
                )
                let entity = ModelEntity(mesh: mesh, materials: [material])
                entity.position = position

                let anchor = AnchorEntity(world: position)
                anchor.addChild(entity)
                arView.scene.addAnchor(anchor)

                fieldLineEntities.append(entity)

                // Add label
                addLabel(
                    at: position + simd_float3(0, 1.5, 0),
                    text: "Marker \(index + 1)",
                    arView: arView
                )
            }
        }

        private func drawLine(from start: simd_float3, to end: simd_float3, color: UIColor, arView: ARView) {
            let distance = simd_distance(start, end)
            let direction = simd_normalize(end - start)
            let midpoint = (start + end) / 2

            // Create line as a thin box
            let mesh = MeshResource.generateBox(
                width: 0.02,
                height: 0.02,
                depth: distance
            )
            let material = SimpleMaterial(color: color, isMetallic: false)
            let entity = ModelEntity(mesh: mesh, materials: [material])

            // Calculate rotation to align with direction
            entity.position = midpoint
            entity.look(at: end, from: midpoint, relativeTo: nil)

            let anchor = AnchorEntity(world: midpoint)
            anchor.addChild(entity)
            arView.scene.addAnchor(anchor)

            fieldLineEntities.append(entity)
        }

        private func addMeasurement(from start: simd_float3, to end: simd_float3, label: String, arView: ARView) {
            let midpoint = (start + end) / 2
            addLabel(at: midpoint + simd_float3(0, 0.3, 0), text: label, arView: arView)
        }

        private func addLabel(at position: simd_float3, text: String, arView: ARView) {
            // Create text mesh
            let mesh = MeshResource.generateText(
                text,
                extrusionDepth: 0.01,
                font: .systemFont(ofSize: 0.2),
                containerFrame: .zero,
                alignment: .center,
                lineBreakMode: .byWordWrapping
            )
            let material = SimpleMaterial(color: .white, isMetallic: false)
            let entity = ModelEntity(mesh: mesh, materials: [material])
            entity.position = position

            // Make text face camera
            entity.look(at: arView.cameraTransform.translation, from: position, relativeTo: nil)

            let anchor = AnchorEntity(world: position)
            anchor.addChild(entity)
            arView.scene.addAnchor(anchor)

            measurementEntities.append(entity)
        }

        private func clearFieldVisualization(_ arView: ARView) {
            // Remove all field-related entities
            for entity in fieldLineEntities {
                entity.removeFromParent()
            }
            for entity in measurementEntities {
                entity.removeFromParent()
            }
            fieldLineEntities.removeAll()
            measurementEntities.removeAll()
        }
    }
}
