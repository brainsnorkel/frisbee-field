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
