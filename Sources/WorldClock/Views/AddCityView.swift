import SwiftUI
import WorldClockKit

struct AddCityView: View {
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService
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
                HStack(spacing: 11) {
                    CityFlagView(city: city)
                        .font(.title2)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 7) {
                            Text(city.name)
                                .font(.system(size: 14, weight: .semibold))
                            Text(city.englishName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Text(city.country)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 8)

                    Text(TimeFormatter.utcOffsetString(for: timeService.currentDate(), in: city.timeZone))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(minWidth: 74, alignment: .trailing)

                    if cityStore.isAdded(city) {
                        Label("已添加", systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                            .frame(width: 74, alignment: .trailing)
                    } else {
                        Button {
                            cityStore.add(city)
                        } label: {
                            Label("添加", systemImage: "plus")
                                .labelStyle(.titleAndIcon)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .frame(width: 74, alignment: .trailing)
                    }
                }
                .padding(.vertical, 3)
            }
            .listStyle(.inset)
            .searchable(text: $query, prompt: "搜索城市、国家或时区")
            .navigationTitle("添加城市")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                        .buttonStyle(.borderedProminent)
                }
            }
            .overlay {
                if filteredCities.isEmpty {
                    ContentUnavailableView("没有匹配城市", systemImage: "magnifyingglass", description: Text("换一个名称或时区再试试"))
                }
            }
        }
        .frame(minWidth: 520, minHeight: 540)
    }
}
