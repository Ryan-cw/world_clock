import Combine
import Foundation

@MainActor
public final class CityStore: ObservableObject {
    @Published public private(set) var cities: [CityDefinition]

    private let defaults: UserDefaults
    private let storageKey = "WorldClock.cityIDs"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let catalog = Dictionary(uniqueKeysWithValues: CityCatalog.all.map { ($0.id, $0) })
        let savedIDs = defaults.stringArray(forKey: storageKey)
        var ids = savedIDs?.isEmpty == false ? savedIDs! : ["local", "london", "new-york", "tokyo", "shenzhen"]
        if ids.contains("local") {
            ids.removeAll { $0 == "beijing" }
        }
        self.cities = ids.compactMap { id in
            if id == "local" { return CityCatalog.localCity() }
            return catalog[id]
        }

        if cities.isEmpty {
            cities = [CityCatalog.localCity()]
        }
        persist()
    }

    public func isAdded(_ city: CityDefinition) -> Bool {
        cities.contains { $0.id == city.id }
    }

    public func add(_ city: CityDefinition) {
        guard !isAdded(city) else { return }
        cities.append(city)
        persist()
    }

    public func remove(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            cities.remove(at: index)
        }
        if cities.isEmpty { cities = [CityCatalog.localCity()] }
        persist()
    }

    public func remove(_ city: CityDefinition) {
        guard city.id != "local" else { return }
        cities.removeAll { $0.id == city.id }
        persist()
    }

    public func move(fromOffsets offsets: IndexSet, toOffset destination: Int) {
        let moving = offsets.sorted().map { cities[$0] }
        for index in offsets.sorted(by: >) {
            cities.remove(at: index)
        }
        let adjustedDestination = destination - offsets.filter { $0 < destination }.count
        cities.insert(contentsOf: moving, at: max(0, min(adjustedDestination, cities.count)))
        persist()
    }

    public func move(_ city: CityDefinition, by offset: Int) {
        guard let index = cities.firstIndex(where: { $0.id == city.id }) else { return }
        let destination = index + offset
        guard cities.indices.contains(destination) else { return }
        cities.swapAt(index, destination)
        persist()
    }

    public func move(cityID: String, before targetID: String) {
        guard cityID != targetID,
              let source = cities.firstIndex(where: { $0.id == cityID }),
              let target = cities.firstIndex(where: { $0.id == targetID }) else { return }

        let city = cities.remove(at: source)
        let destination = cities.firstIndex(where: { $0.id == targetID }) ?? target
        cities.insert(city, at: destination)
        persist()
    }

    private func persist() {
        defaults.set(cities.map(\.id), forKey: storageKey)
    }
}
