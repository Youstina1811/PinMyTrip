//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import SwiftUI

struct CategoryPinsView: View {
    @ObservedObject var viewModel: PinsViewModel
    let category: PinCategory

    @State private var showingNewPin = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TripMapView(viewModel: viewModel)
                    .frame(maxWidth: .infinity)
                    .frame(height: 420)

                Divider()

                SortBar(sortOption: $viewModel.sortOption)

                PinListView(viewModel: viewModel)
            }
            .navigationTitle("TripPins")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewPin = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewPin) {
                PinEditorView(
                    pin: TripPin(
                        title: "",
                        note: nil,
                        category: viewModel.selectedCategory,
                        latitude: viewModel.locationManager.lastKnownCoordinate?.latitude ?? 43.6532,
                        longitude: viewModel.locationManager.lastKnownCoordinate?.longitude ?? -79.3832
                    )
                ) { newPin in
                    Task { await viewModel.addPin(newPin) }
                }
            }
        }
        .onAppear {
            viewModel.selectedCategory = category
        }
    }
}
