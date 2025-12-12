//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import SwiftUI

struct PinListView: View {
    @ObservedObject var viewModel: PinsViewModel

    var body: some View {
        List {
            ForEach(viewModel.filteredPins) { pin in
                NavigationLink {
                    PinDetailView(viewModel: viewModel, pinID: pin.id)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(pin.title.isEmpty ? "Untitled" : pin.title)
                            .font(.headline)

                        if let note = pin.note, !note.isEmpty {
                            Text(note)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Text(pin.category.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .onTapGesture {
                    viewModel.selectedPinID = pin.id
                }
            }
            .onDelete { indexSet in
                let ids = indexSet.map { viewModel.filteredPins[$0].id }
                for id in ids {
                    Task { await viewModel.deletePin(id: id) }
                }
            }
        }
        .listStyle(.plain)
    }
}
