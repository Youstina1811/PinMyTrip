//  PROG31975 – Advanced Mobile App Development
//  Members (edit this list for your group):
//   - William Galvin (991719656)
//   - Youstina Botros (991716321)
//   - Mateja Markovic (991750378)
//   - Farbod Bastami (991733567)

import SwiftUI
import MapKit
import CoreLocation

struct TripMapView: View {
    @ObservedObject var viewModel: PinsViewModel

    var body: some View {
        DraggablePinsMapView(viewModel: viewModel)
            .ignoresSafeArea(.container, edges: [])
    }
}

private struct DraggablePinsMapView: UIViewRepresentable {
    @ObservedObject var viewModel: PinsViewModel

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = true
        map.isRotateEnabled = true
        map.isPitchEnabled = true
        map.isScrollEnabled = true
        map.isZoomEnabled = true
        map.pointOfInterestFilter = .includingAll
        map.register(MKMarkerAnnotationView.self, forAnnotationViewWithReuseIdentifier: "PinMarker")

        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0.5
        map.addGestureRecognizer(longPress)

        return map
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        context.coordinator.sync(mapView: mapView, pins: viewModel.filteredPins, selectedPinID: viewModel.selectedPinID)

        if context.coordinator.hasSetInitialRegion == false {
            context.coordinator.hasSetInitialRegion = true
            if let user = viewModel.locationManager.lastKnownCoordinate {
                let region = MKCoordinateRegion(center: user, span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12))
                mapView.setRegion(region, animated: false)
            } else if let first = viewModel.filteredPins.first {
                let region = MKCoordinateRegion(center: first.coordinate, span: MKCoordinateSpan(latitudeDelta: 0.12, longitudeDelta: 0.12))
                mapView.setRegion(region, animated: false)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    final class PinAnnotation: NSObject, MKAnnotation {
        let pinID: UUID
        dynamic var coordinate: CLLocationCoordinate2D
        var title: String?

        init(pinID: UUID, title: String?, coordinate: CLLocationCoordinate2D) {
            self.pinID = pinID
            self.title = title
            self.coordinate = coordinate
            super.init()
        }
    }

    final class Coordinator: NSObject, MKMapViewDelegate {
        let viewModel: PinsViewModel
        var annotationsByID: [UUID: PinAnnotation] = [:]
        var hasSetInitialRegion: Bool = false

        init(viewModel: PinsViewModel) {
            self.viewModel = viewModel
            super.init()
        }

        func sync(mapView: MKMapView, pins: [TripPin], selectedPinID: UUID?) {
            let existingIDs = Set(annotationsByID.keys)
            let newIDs = Set(pins.map { $0.id })

            let removeIDs = existingIDs.subtracting(newIDs)
            for id in removeIDs {
                if let ann = annotationsByID[id] {
                    mapView.removeAnnotation(ann)
                }
                annotationsByID.removeValue(forKey: id)
            }

            for pin in pins {
                if let ann = annotationsByID[pin.id] {
                    ann.title = pin.title.isEmpty ? "Untitled" : pin.title
                    let coord = pin.coordinate
                    if ann.coordinate.latitude != coord.latitude || ann.coordinate.longitude != coord.longitude {
                        ann.coordinate = coord
                    }
                } else {
                    let ann = PinAnnotation(pinID: pin.id, title: pin.title.isEmpty ? "Untitled" : pin.title, coordinate: pin.coordinate)
                    annotationsByID[pin.id] = ann
                    mapView.addAnnotation(ann)
                }
            }

            if let selectedPinID, let ann = annotationsByID[selectedPinID] {
                mapView.selectAnnotation(ann, animated: true)
            }
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }

            let view = mapView.dequeueReusableAnnotationView(withIdentifier: "PinMarker", for: annotation) as? MKMarkerAnnotationView
            view?.canShowCallout = true
            view?.isDraggable = true
            return view
        }

        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            guard let ann = view.annotation as? PinAnnotation else { return }
            Task { @MainActor in
                self.viewModel.selectedPinID = ann.pinID
            }
        }

        func mapView(_ mapView: MKMapView,
                     annotationView view: MKAnnotationView,
                     didChange newState: MKAnnotationView.DragState,
                     fromOldState oldState: MKAnnotationView.DragState) {

            guard let ann = view.annotation as? PinAnnotation else { return }

            if newState == .ending || newState == .canceling {
                view.dragState = .none
                Task {
                    await viewModel.updatePinCoordinate(pinID: ann.pinID, coordinate: ann.coordinate)
                }
            }
        }

        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began,
                  let mapView = gesture.view as? MKMapView else { return }

            let point = gesture.location(in: mapView)
            let coord = mapView.convert(point, toCoordinateFrom: mapView)

            Task { @MainActor in
                let newPin = TripPin(
                    title: "New Pin",
                    note: nil,
                    category: viewModel.selectedCategory,
                    latitude: coord.latitude,
                    longitude: coord.longitude
                )
                await viewModel.addPin(newPin)
                viewModel.selectedPinID = newPin.id
            }
        }
    }
}
