import Foundation
import AppKit

/// ViewModel for the App Selector tab.
@MainActor
class AppListViewModel: ObservableObject {
    @Published var apps: [InstalledApp] = []
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false

    private let discoveryService = AppDiscoveryService.shared

    var filteredApps: [InstalledApp] {
        if searchText.isEmpty {
            return apps
        }
        return apps.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.bundleID.localizedCaseInsensitiveContains(searchText)
        }
    }

    var selectedCount: Int {
        apps.filter { $0.isSelectedForBlocking }.count
    }

    var selectedApps: [InstalledApp] {
        apps.filter { $0.isSelectedForBlocking }
    }

    var selectedBundleIDs: Set<String> {
        Set(selectedApps.map { $0.bundleID })
    }

    func loadApps() async {
        isLoading = true
        let discovered = await discoveryService.discoverApps()
        apps = discovered
        isLoading = false
    }

    func refreshApps() async {
        isLoading = true
        discoveryService.clearCache()
        let discovered = await discoveryService.discoverApps(forceRefresh: true)
        apps = discovered
        isLoading = false
    }

    func toggleSelection(for appID: String) {
        if let index = apps.firstIndex(where: { $0.id == appID }) {
            apps[index].isSelectedForBlocking.toggle()
        }
    }

    func selectAll() {
        for i in apps.indices {
            apps[i].isSelectedForBlocking = true
        }
    }

    func deselectAll() {
        for i in apps.indices {
            apps[i].isSelectedForBlocking = false
        }
    }
}
