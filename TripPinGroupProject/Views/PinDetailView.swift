//
//  PinDetailView.swift
//  TripPinGroupProject
//
//  Created by Mateja Markovic on 2025-12-12.
//
//  Prog 31975 Mateja Markovic 991750378
import SwiftUI

struct PinDetailView: View {
    @ObservedObject var viewModel: PinsViewModel
    let pinID: UUID

    @State private var showingEdit = false

    private var pin: TripPin? {
        viewModel.pins.first { $0.id == pinID }
    }

    var body: some View {
        Group {
            if let pin {
                VStack(alignment: .leading, spacing: 12) {
                    Text(pin.title.isEmpty ? "Untitled" : pin.title)
                        .font(.title2)
                        .bold()

                    if let note = pin.note, !note.isEmpty {
                        Text(note)
                            .font(.body)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Category: \(pin.category.displayName)")
                            .foregroundStyle(.secondary)
                        Text("Lat: \(pin.latitude)")
                            .foregroundStyle(.secondary)
                        Text("Lng: \(pin.longitude)")
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding()
                .navigationTitle("Pin")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Edit") { showingEdit = true }
                    }
                }
                .sheet(isPresented: $showingEdit) {
                    PinEditorView(pin: pin) { updated in
                        Task { await viewModel.updatePin(updated) }
                    }
                }
                .onAppear {
                    viewModel.selectedPinID = pin.id
                }
            } else {
                Text("Pin not found.")
            }
        }
    }
}

