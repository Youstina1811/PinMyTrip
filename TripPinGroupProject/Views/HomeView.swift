//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: PinsViewModel
    @StateObject private var locationManager = LocationManager()
    
    init() {
        let store = LocalPinStore()
        let locMgr = LocationManager()
        
        _viewModel = StateObject(wrappedValue: PinsViewModel(store: store, locationManager: locMgr))
        _locationManager = StateObject(wrappedValue: locMgr)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "map.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.blue)
                    
                    Text("TripPins")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Organize your travel memories")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)
                
                Spacer()
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(PinCategory.allCases) { category in
                        NavigationLink {
                            CategoryPinsView(viewModel: viewModel, category: category)
                        } label: {
                            CategoryCard(category: category)
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                VStack(spacing: 8) {
                    Text("Total Pins: \(viewModel.pins.count)")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    HStack(spacing: 16) {
                        ForEach(PinCategory.allCases) { category in
                            let count = viewModel.pins.filter { $0.category == category }.count
                                
                            if count > 0 {
                                HStack(spacing: 4) {
                                    Image(systemName: category.icon)
                                        .foregroundStyle(category.color)
                                    Text("\(count)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 32)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await viewModel.load()
        }
    }
}
