import SwiftUI

/// Tab 1: Displays all installed macOS apps with search, selection toggles.
struct AppSelectorView: View {
    @ObservedObject var viewModel: AppListViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
                .padding()
                .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            // App List
            if viewModel.isLoading {
                Spacer()
                ProgressView("Scanning applications...")
                    .progressViewStyle(.circular)
                    .scaleEffect(1.2)
                Spacer()
            } else if viewModel.filteredApps.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(viewModel.searchText.isEmpty ? "No applications found" : "No matching applications")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                Spacer()
            } else {
                List {
                    ForEach(viewModel.filteredApps) { app in
                        appRow(app)
                    }
                }
                .listStyle(.inset(alternatesRowBackgrounds: true))
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Filter apps by name or bundle ID")
        .task {
            if viewModel.apps.isEmpty {
                await viewModel.loadApps()
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Installed Applications")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("\(viewModel.selectedCount) app\(viewModel.selectedCount == 1 ? "" : "s") selected for blocking")
                    .font(.subheadline)
                    .foregroundColor(viewModel.selectedCount > 0 ? .purple : .secondary)
            }

            Spacer()

            HStack(spacing: 12) {
                Button("Select All") {
                    viewModel.selectAll()
                }
                .buttonStyle(.bordered)

                Button("Deselect All") {
                    viewModel.deselectAll()
                }
                .buttonStyle(.bordered)

                Button {
                    Task { await viewModel.refreshApps() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .help("Refresh application list")
            }
        }
    }

    // MARK: - App Row

    private func appRow(_ app: InstalledApp) -> some View {
        HStack(spacing: 12) {
            // App icon
            if let icon = app.icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .cornerRadius(6)
            } else {
                Image(systemName: "app.fill")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.secondary)
            }

            // App info
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.body)
                    .fontWeight(.medium)
                    .lineLimit(1)
                Text(app.bundleID)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            // Selection toggle
            Toggle("", isOn: Binding(
                get: { app.isSelectedForBlocking },
                set: { _ in viewModel.toggleSelection(for: app.id) }
            ))
            .toggleStyle(.switch)
            .tint(.purple)
        }
        .padding(.vertical, 4)
    }
}
