import SwiftUI
import WorldClockKit

struct AddCityView: View {
    @EnvironmentObject private var cityStore: CityStore
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var filteredCities: [CityDefinition] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return CityCatalog.all }
        return CityCatalog.all.filter {
            $0.name.localizedCaseInsensitiveContains(term) ||
            $0.englishName.localizedCaseInsensitiveContains(term) ||
            $0.country.localizedCaseInsensitiveContains(term) ||
            $0.timeZoneIdentifier.localizedCaseInsensitiveContains(term)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredCities) { city in
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(city.name).font(.headline)
                        Text("\(city.englishName) · \(city.country)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if cityStore.isAdded(city) {
                        Label("已添加", systemImage: "checkmark")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Button("添加") {
                            cityStore.add(city)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(.vertical, 3)
            }
            .searchable(text: $query, prompt: "搜索城市、国家或时区")
            .navigationTitle("添加城市")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .overlay {
                if filteredCities.isEmpty {
                    ContentUnavailableView("没有匹配城市", systemImage: "magnifyingglass", description: Text("换一个名称或时区再试试"))
                }
            }
        }
        .frame(minWidth: 460, minHeight: 520)
    }
}
