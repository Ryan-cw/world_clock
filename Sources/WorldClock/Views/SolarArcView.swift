import SwiftUI
import WorldClockKit

struct SolarArcView: View {
    let city: CityDefinition
    let date: Date

    private var coordinate: (latitude: Double, longitude: Double)? {
        Self.coordinates[city.id]
    }

    var body: some View {
        if let coordinate,
           let daylight = solarWindow(for: date, latitude: coordinate.latitude, longitude: coordinate.longitude, timeZone: city.timeZone) {
            HStack(spacing: 6) {
                Text("日出 \(timeText(daylight.sunrise))")
                    .frame(width: 47, alignment: .leading)
                GeometryReader { geometry in
                    let width = geometry.size.width
                    let sunriseX = width * daylight.sunrise / 1_440
                    let sunsetX = width * daylight.sunset / 1_440
                    let nowX = width * currentMinutes(for: date, in: city.timeZone) / 1_440

                    ZStack(alignment: .leading) {
                        Capsule().fill(.primary.opacity(0.12))
                        Capsule()
                            .fill(LinearGradient(
                                colors: [Color.orange.opacity(0.65), Color.yellow.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: max(0, sunsetX - sunriseX), height: 5)
                            .offset(x: sunriseX)
                        Circle()
                            .fill(.primary)
                            .frame(width: 5, height: 5)
                            .position(x: min(max(nowX, 2.5), width - 2.5), y: 3)
                    }
                }
                .frame(height: 6)
                .accessibilityHidden(true)
                Text("日落 \(timeText(daylight.sunset))")
                    .frame(width: 47, alignment: .trailing)
            }
            .font(.system(size: 8, weight: .medium, design: .rounded).monospacedDigit())
            .foregroundStyle(.secondary)
            .accessibilityElement(children: .combine)
        }
    }

    private func currentMinutes(for date: Date, in timeZone: TimeZone) -> CGFloat {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return CGFloat((components.hour ?? 0) * 60 + (components.minute ?? 0))
    }

    private func timeText(_ minutes: Double) -> String {
        let value = Int(minutes.rounded()) % 1_440
        return String(format: "%02d:%02d", value / 60, value % 60)
    }

    private func solarWindow(for date: Date, latitude: Double, longitude: Double, timeZone: TimeZone) -> SolarWindow? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        guard let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) else { return nil }

        let gamma = 2 * Double.pi / 365 * Double(dayOfYear - 1)
        let equationOfTime = 229.18 * (
            0.000075 + 0.001868 * cos(gamma) - 0.032077 * sin(gamma)
                - 0.014615 * cos(2 * gamma) - 0.040849 * sin(2 * gamma)
        )
        let declination = 0.006918 - 0.399912 * cos(gamma) + 0.070257 * sin(gamma)
            - 0.006758 * cos(2 * gamma) + 0.000907 * sin(2 * gamma)
            - 0.002697 * cos(3 * gamma) + 0.00148 * sin(3 * gamma)
        let latitudeRadians = latitude * .pi / 180
        let zenithRadians = 90.833 * .pi / 180
        let cosineHourAngle = (cos(zenithRadians) / (cos(latitudeRadians) * cos(declination)))
            - tan(latitudeRadians) * tan(declination)
        guard (-1...1).contains(cosineHourAngle) else { return nil }

        let hourAngleDegrees = acos(cosineHourAngle) * 180 / .pi
        let localNoon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
        let utcOffsetMinutes = Double(timeZone.secondsFromGMT(for: localNoon)) / 60
        let solarNoon = 720 - 4 * longitude - equationOfTime + utcOffsetMinutes
        return SolarWindow(
            sunrise: solarNoon - 4 * hourAngleDegrees,
            sunset: solarNoon + 4 * hourAngleDegrees
        )
    }

    private static let coordinates: [String: (latitude: Double, longitude: Double)] = [
        "local": (39.9042, 116.4074),
        "beijing": (39.9042, 116.4074), "shanghai": (31.2304, 121.4737),
        "shenzhen": (22.5431, 114.0579), "guangzhou": (23.1291, 113.2644),
        "chengdu": (30.5728, 104.0668), "hong-kong": (22.3193, 114.1694), "taipei": (25.0330, 121.5654),
        "tokyo": (35.6762, 139.6503), "osaka": (34.6937, 135.5023), "seoul": (37.5665, 126.9780),
        "singapore": (1.3521, 103.8198), "bangkok": (13.7563, 100.5018), "kuala-lumpur": (3.1390, 101.6869),
        "jakarta": (-6.2088, 106.8456), "manila": (14.5995, 120.9842), "ho-chi-minh": (10.8231, 106.6297),
        "new-delhi": (28.6139, 77.2090), "dhaka": (23.8103, 90.4125), "kathmandu": (27.7172, 85.3240),
        "colombo": (6.9271, 79.8612), "yangon": (16.8661, 96.1951), "dubai": (25.2048, 55.2708),
        "riyadh": (24.7136, 46.6753), "tehran": (35.6892, 51.3890), "jerusalem": (31.7683, 35.2137),
        "istanbul": (41.0082, 28.9784), "baghdad": (33.3152, 44.3661), "karachi": (24.8607, 67.0011),
        "almaty": (43.2383, 76.9450), "tashkent": (41.2995, 69.2401), "moscow": (55.7558, 37.6173),
        "vladivostok": (43.1155, 131.8855),
        "london": (51.5072, -0.1276), "dublin": (53.3498, -6.2603), "paris": (48.8566, 2.3522),
        "berlin": (52.5200, 13.4050), "amsterdam": (52.3676, 4.9041), "brussels": (50.8503, 4.3517),
        "madrid": (40.4168, -3.7038), "lisbon": (38.7223, -9.1393), "rome": (41.9028, 12.4964),
        "zurich": (47.3769, 8.5417), "vienna": (48.2082, 16.3738), "copenhagen": (55.6761, 12.5683),
        "oslo": (59.9139, 10.7522), "stockholm": (59.3293, 18.0686), "helsinki": (60.1699, 24.9384),
        "athens": (37.9838, 23.7275), "warsaw": (52.2297, 21.0122), "prague": (50.0755, 14.4378),
        "budapest": (47.4979, 19.0402), "bucharest": (44.4268, 26.1025), "kyiv": (50.4501, 30.5234),
        "belgrade": (44.7866, 20.4489),
        "new-york": (40.7128, -74.0060), "boston": (42.3601, -71.0589), "washington": (38.9072, -77.0369),
        "chicago": (41.8781, -87.6298), "denver": (39.7392, -104.9903), "los-angeles": (34.0522, -118.2437),
        "san-francisco": (37.7749, -122.4194), "phoenix": (33.4484, -112.0740), "anchorage": (61.2181, -149.9003),
        "honolulu": (21.3099, -157.8581), "toronto": (43.6532, -79.3832), "vancouver": (49.2827, -123.1207),
        "montreal": (45.5019, -73.5673), "mexico-city": (19.4326, -99.1332), "bogota": (4.7110, -74.0721),
        "lima": (-12.0464, -77.0428), "santiago": (-33.4489, -70.6693), "buenos-aires": (-34.6037, -58.3816),
        "sao-paulo": (-23.5505, -46.6333), "caracas": (10.4806, -66.9036),
        "cairo": (30.0444, 31.2357), "johannesburg": (-26.2041, 28.0473), "cape-town": (-33.9249, 18.4241),
        "nairobi": (-1.2921, 36.8219), "lagos": (6.5244, 3.3792), "casablanca": (33.5731, -7.5898),
        "accra": (5.6037, -0.1870), "addis-ababa": (8.9806, 38.7578),
        "sydney": (-33.8688, 151.2093), "melbourne": (-37.8136, 144.9631), "brisbane": (-27.4698, 153.0251),
        "perth": (-31.9505, 115.8605), "adelaide": (-34.9285, 138.6007), "auckland": (-36.8485, 174.7633),
        "fiji": (-18.1248, 178.4501), "guam": (13.4443, 144.7937)
    ]
}

private struct SolarWindow {
    let sunrise: Double
    let sunset: Double
}
