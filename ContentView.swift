//
//  ContentView.swift
//  FrisbeeField
//
//  Main view for the AR field marker app
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ARViewModel()

    var body: some View {
        ZStack {
            // AR View
            ARViewContainer(viewModel: viewModel)
                .edgesIgnoringSafeArea(.all)

            // UI Overlay
            VStack {
                // Top instruction panel
                InstructionPanel(viewModel: viewModel)
                    .padding()

                // Location information panel
                LocationInfoPanel(viewModel: viewModel)
                    .padding(.horizontal)

                Spacer()

                // Bottom controls
                ControlPanel(viewModel: viewModel)
                    .padding()
            }
        }
    }
}

// Instruction panel showing current step
struct InstructionPanel: View {
    @ObservedObject var viewModel: ARViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.currentInstruction)
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(Color.black.opacity(0.7))
                .cornerRadius(10)

            if let distance = viewModel.currentDistance {
                Text("Distance: \(String(format: "%.2f", distance))m")
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.7))
                    .cornerRadius(8)
            }
        }
    }
}

// Location information panel showing field name and location details
struct LocationInfoPanel: View {
    @ObservedObject var viewModel: ARViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Suggested field name
            if !viewModel.locationManager.suggestedFieldName.isEmpty {
                HStack {
                    Image(systemName: "flag.fill")
                        .foregroundColor(.green)
                    Text(viewModel.locationManager.suggestedFieldName)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.green.opacity(0.8))
                .cornerRadius(8)
            }

            // Location details
            VStack(alignment: .leading, spacing: 4) {
                if !viewModel.locationManager.nearbyLandmark.isEmpty {
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(.orange)
                        Text(viewModel.locationManager.nearbyLandmark)
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }

                if !viewModel.locationManager.street.isEmpty {
                    HStack {
                        Image(systemName: "road.lanes")
                            .foregroundColor(.blue)
                        Text(viewModel.locationManager.street)
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }

                if !viewModel.locationManager.suburb.isEmpty {
                    HStack {
                        Image(systemName: "building.2.fill")
                            .foregroundColor(.purple)
                        Text(viewModel.locationManager.suburb)
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.6))
            .cornerRadius(8)
        }
    }
}

// Control panel with action buttons
struct ControlPanel: View {
    @ObservedObject var viewModel: ARViewModel

    var body: some View {
        HStack(spacing: 16) {
            Button(action: {
                viewModel.reset()
            }) {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .padding()
                    .background(Color.red.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

            if viewModel.canConfirmField {
                Button(action: {
                    viewModel.confirmField()
                }) {
                    Label("Confirm Field", systemImage: "checkmark.circle.fill")
                        .padding()
                        .background(Color.green.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
