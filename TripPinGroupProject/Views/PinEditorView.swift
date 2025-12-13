//
//  PinEditorView.swift
//  TripPinGroupProject
//
//  Created by Mateja Markovic on 2025-12-12.
//
//  Prog 31975 Mateja Markovic 991750378

import SwiftUI

struct PinEditorView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var pin: TripPin
    @State private var addressSelected = false
    @State private var selectedAddressName = ""
    @StateObject private var searchVM = AddressSearchViewModel()

    let onSave: (TripPin) -> Void

    init(pin: TripPin, onSave: @escaping (TripPin) -> Void) {
        _pin = State(initialValue: pin)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $pin.title)

                    TextField("Note", text: noteBinding)
                }

                Section {
                    Picker("Category", selection: $pin.category) {
                        ForEach(PinCategory.allCases) { cat in
                            Text(cat.displayName).tag(cat)
                        }
                    }
                }

                addressSearchSection

                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Lat: \(pin.latitude)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Lng: \(pin.longitude)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Pin")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        pin.updatedAt = Date()
                        onSave(pin)
                        dismiss()
                    }
                    .disabled(pin.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            searchVM.updateQuery("")
            addressSelected = false
        }
    }

    private var noteBinding: Binding<String> {
        Binding(
            get: { pin.note ?? "" },
            set: { pin.note = $0.isEmpty ? nil : $0 }
        )
    }

    private var addressSearchSection: some View {
        Section {
            TextField("Search address", text: Binding(
                get: {
                    addressSelected ? selectedAddressName : searchVM.query
                },
                set: { newValue in
                    if addressSelected {
                        addressSelected = false
                        selectedAddressName = ""
                    }
                    
                    searchVM.updateQuery(newValue)
                }
            ))
            .textInputAutocapitalization(.words)
            .foregroundStyle(addressSelected ? .blue : .primary)

            if searchVM.isSearching {
                Text("Searching...")
                    .foregroundStyle(.secondary)
            }

            if !searchVM.suggestions.isEmpty && !searchVM.query.isEmpty && addressSelected == false {
                ForEach(searchVM.suggestions, id: \.self) { suggestion in
                    Button {
                        Task {
                            if let coord = await searchVM.resolve(suggestion) {
                                pin.latitude = coord.latitude
                                pin.longitude = coord.longitude
                                pin.updatedAt = Date()
                                
                                selectedAddressName = suggestion.title
                                addressSelected = true
                                searchVM.clearSuggestions()
                                searchVM.updateQuery("")
                            }
                        }
                    } label: {
                        VStack(alignment: .leading) {
                            Text(suggestion.title)
                            if !suggestion.subtitle.isEmpty {
                                Text(suggestion.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
    }
}

