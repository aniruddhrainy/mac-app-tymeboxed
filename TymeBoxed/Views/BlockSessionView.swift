import SwiftUI

/// Tab 3: Block Session — review selections and start/stop blocking.
struct BlockSessionView: View {
    @ObservedObject var viewModel: BlockSessionViewModel
    @ObservedObject var appListVM: AppListViewModel
    @ObservedObject var urlBlockVM: URLBlockViewModel

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isBlocking {
                activeSessionView
            } else {
                inactiveSessionView
            }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") { viewModel.dismissError() }
        } message: {
            Text(viewModel.errorMessage ?? "An unknown error occurred.")
        }
    }

    // MARK: - Active Session

    private var activeSessionView: some View {
        VStack(spacing: 0) {
            // Red blocking banner
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(.red)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .fill(.red.opacity(0.5))
                                .frame(width: 20, height: 20)
                        )

                    Text("BLOCKING ACTIVE")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("—")
                        .foregroundColor(.white.opacity(0.7))

                    Text(viewModel.elapsedTimeString)
                        .font(.system(.title2, design: .monospaced))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                Text("\(viewModel.blockedAppCount) app\(viewModel.blockedAppCount == 1 ? "" : "s") blocked · \(viewModel.blockedDomainCount) domain\(viewModel.blockedDomainCount == 1 ? "" : "s") blocked")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                LinearGradient(
                    colors: [Color.red.opacity(0.9), Color.red.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            Spacer()

            // Stop button
            Button {
                Task { await viewModel.stopBlocking() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                    Text("STOP BLOCKING SESSION")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: 400)
                .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .controlSize(.large)

            Spacer()
        }
    }

    // MARK: - Inactive Session

    private var inactiveSessionView: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 4) {
                Text("Block Session")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Review your selections and start blocking")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            // Two-column summary
            HStack(alignment: .top, spacing: 0) {
                // Apps column
                VStack(alignment: .leading, spacing: 8) {
                    Label("Apps (\(appListVM.selectedCount))", systemImage: "square.grid.2x2.fill")
                        .font(.headline)
                        .foregroundColor(.purple)

                    Divider()

                    if appListVM.selectedApps.isEmpty {
                        Text("No apps selected")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 6) {
                                ForEach(appListVM.selectedApps) { app in
                                    HStack(spacing: 8) {
                                        if let icon = app.icon {
                                            Image(nsImage: icon)
                                                .resizable()
                                                .frame(width: 20, height: 20)
                                                .cornerRadius(4)
                                        }
                                        Text(app.name)
                                            .font(.body)
                                            .lineLimit(1)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                Divider()

                // URLs column
                VStack(alignment: .leading, spacing: 8) {
                    Label("URLs (\(urlBlockVM.totalSelectedDomainCount) domains)", systemImage: "link")
                        .font(.headline)
                        .foregroundColor(.purple)

                    Divider()

                    if urlBlockVM.allSelectedDomains.isEmpty {
                        Text("No URLs selected")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 4) {
                                ForEach(urlBlockVM.allSelectedDomains, id: \.self) { domain in
                                    HStack(spacing: 6) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.caption)
                                            .foregroundColor(.green)
                                        Text(domain)
                                            .font(.system(.body, design: .monospaced))
                                            .lineLimit(1)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }

            Divider()

            // Start button
            VStack(spacing: 8) {
                let hasSelection = appListVM.selectedCount > 0 || urlBlockVM.totalSelectedDomainCount > 0

                Button {
                    Task {
                        await viewModel.startBlocking(
                            appBundleIDs: appListVM.selectedBundleIDs,
                            domains: urlBlockVM.allSelectedDomains
                        )
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "nosign")
                            .font(.title3)
                        Text("START BLOCKING SESSION")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: 400)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)
                .controlSize(.large)
                .disabled(!hasSelection)

                if !hasSelection {
                    Text("Select apps or URLs in the other tabs to get started")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(nsColor: .windowBackgroundColor))
        }
    }
}
