import CoreLocation
import MapKit

func show(_ name: String, _ value: Any) { print("\(name): \(value)") }
func short(_ value: Double) -> String { String(format: "%.4f", value) }
func pair(_ point: CLLocationCoordinate2D) -> String { "\(short(point.latitude)), \(short(point.longitude))" }

let paris = CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522)
let london = CLLocationCoordinate2D(latitude: 51.5074, longitude: -0.1278)
let sydney = CLLocationCoordinate2D(latitude: -33.8688, longitude: 151.2093)
let places = [("paris", paris), ("london", london), ("sydney", sydney)]
func location(_ point: CLLocationCoordinate2D) -> CLLocation { CLLocation(latitude: point.latitude, longitude: point.longitude) }

print("# distances")
for (a, from) in places { for (b, to) in places { show("\(a) to \(b)", String(format: "%.1f", location(from).distance(from: location(to)))) } }
show("across the date line", String(format: "%.1f", CLLocation(latitude: 0, longitude: 179.5).distance(from: CLLocation(latitude: 0, longitude: -179.5))))
show("pole to pole", String(format: "%.1f", CLLocation(latitude: 90, longitude: 0).distance(from: CLLocation(latitude: -90, longitude: 0))))

print("# coordinates")
for (latitude, longitude) in [(0.0, 0.0), (90, 180), (90.1, 0), (0, 180.1), (-90, -180), (.nan, 0)] {
    show("\(latitude), \(longitude) valid", CLLocationCoordinate2DIsValid(CLLocationCoordinate2D(latitude: latitude, longitude: longitude)))
}
show("invalid", pair(kCLLocationCoordinate2DInvalid))

print("# a location's defaults")
let plain = location(paris)
show("accuracy", "\(plain.horizontalAccuracy) \(plain.verticalAccuracy) \(plain.speedAccuracy) \(plain.courseAccuracy)")
show("altitude, speed, course", "\(plain.altitude) \(plain.speed) \(plain.course)")
show("floor", plain.floor as Any)

print("# circular regions")
let region = CLCircularRegion(center: paris, radius: 1000, identifier: "centre")
show("contains its middle", region.contains(paris))
show("contains 500 m north", region.contains(CLLocationCoordinate2D(latitude: 48.8611, longitude: 2.3522)))
show("contains 1100 m north", region.contains(CLLocationCoordinate2D(latitude: 48.8665, longitude: 2.3522)))
show("notifies", "\(region.notifyOnEntry) \(region.notifyOnExit)")
show("equal to one with the same name", region == CLCircularRegion(center: london, radius: 5, identifier: "centre"))

print("# map regions")
let square = MKCoordinateRegion(center: paris, latitudinalMeters: 1000, longitudinalMeters: 1000)
show("1000 m span", String(format: "%.6f, %.6f", square.span.latitudeDelta, square.span.longitudeDelta))
let whole = MKCoordinateRegion(.world)
show("world", "\(pair(whole.center)) span \(short(whole.span.latitudeDelta)), \(short(whole.span.longitudeDelta))")

print("# map points")
for (name, place) in places {
    let point = MKMapPoint(place)
    show(name, String(format: "%.1f, %.1f", point.x, point.y))
    show("\(name) and back", pair(point.coordinate))
    show("\(name) points per metre", short(MKMapPointsPerMeterAtLatitude(place.latitude)))
}
show("map distance", String(format: "%.1f", MKMapPoint(paris).distance(to: MKMapPoint(london))))
let box = MKMapRect(x: 10, y: 20, width: 30, height: 40)
show("contains a corner", "\(box.contains(MKMapPoint(x: 10, y: 20))) \(box.contains(MKMapPoint(x: 40, y: 60)))")
show("union", box.union(MKMapRect(x: 0, y: 0, width: 5, height: 5)))
show("no overlap", box.intersection(MKMapRect(x: 100, y: 100, width: 5, height: 5)).isNull)
let line = MKPolyline(coordinates: [paris, london], count: 2)
show("line", "\(line.pointCount) points, middle \(pair(line.coordinate))")
let circle = MKCircle(center: paris, radius: 1000)
show("circle", String(format: "%.1f wide", circle.boundingMapRect.width))

print("# distances as text")
let text = MKDistanceFormatter()
text.locale = Locale(identifier: "en_US")
for units in [("metric", MKDistanceFormatter.Units.metric), ("imperial", .imperial)] {
    text.units = units.1
    for meters in [5.0, 120, 999, 1000, 1520, 25_000] { show("\(units.0) \(meters)", text.string(fromDistance: meters)) }
}
