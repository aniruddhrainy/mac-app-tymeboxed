import SwiftUI

/// Tab 2: URL input and smart domain expansion with per-variant checkboxes.
struct URLSelectorView: View {
    @ObservedObject var viewModel: URLBlockViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Input area
            inputArea
                .padding()
                .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            // Expanded domains list
            if viewModel.blockedURLs.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "globe")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("No URLs added yet")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Enter domains above and click \"Add URLs\" to get started")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            } else {
                // Summary bar
                HStack {
                    Label(
                        "\(viewModel.totalSelectedDomainCount) domain\(viewModel.totalSelectedDomainCount == 1 ? "" : "s") will be blocked",
                        systemImage: "checkmark.shield.fill"
                    )
                    .font(.subheadline)
                    .foregroundColor(.purple)

                    Spacer()

                    Button("Clear All") {
                        viewModel.clearAll()
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)

                Divider()

                // Domain groups
                List {
                    ForEach(viewModel.blockedURLs) { blockedURL in
                        domainSection(blockedURL)
                    }
                }
                .listStyle(.inset(alternatesRowBackgrounds: true))
            }
        }
    }

    // MARK: - Input Area

    private var inputArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Block Websites")
                .font(.title2)
                .fontWeight(.semibold)

            HStack(alignment: .top, spacing: 12) {
                TextEditor(text: $viewModel.urlInput)
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 80)
                    .border(Color(nsColor: .separatorColor), width: 1)
                    .overlay(
                        Group {
                            if viewModel.urlInput.isEmpty {
                                Text("Enter URLs to block (one per line)...\ne.g. youtube.com, reddit.com")
                                    .foregroundColor(.secondary)
                                    .padding(8)
                                    .allowsHitTesting(false)
                            }
                        },
                        alignment: .topLeading
                    )

                VStack(spacing: 8) {
                    Button {
                        viewModel.addURLs()
                    } label: {
                        Label("Add URLs", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                    .controlSize(.large)
                    .disabled(viewModel.urlInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .frame(width: 140)
            }

            if let error = viewModel.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }

    // MARK: - Domain Section

    private func domainSection(_ blockedURL: BlockedURL) -> some View {
        DisclosureGroup {
            ForEach(blockedURL.expandedDomains, id: \.self) { domain in
                HStack {
                    Toggle(
                        domain,
                        isOn: Binding(
                            get: { blockedURL.selectedDomains.contains(domain) },
                            set: { _ in viewModel.toggleDomain(domain, in: blockedURL) }
                        )
                    )
                    .toggleStyle(.checkbox)
                    .font(.system(.body, design: .monospaced))
                }
                .padding(.leading, 8)
            }

            HStack(spacing: 12) {
                Button("Select All") {
                    viewModel.selectAllDomains(in: blockedURL)
                }
                .buttonStyle(.borderless)
                .font(.caption)

                Button("Deselect All") {
                    viewModel.deselectAllDomains(in: blockedURL)
                }
                .buttonStyle(.borderless)
                .font(.caption)
            }
            .padding(.leading, 8)
            .padding(.top, 4)
        } label: {
            HStack {
                Image(systemName: "globe")
                    .foregroundColor(.purple)

                Text(blockedURL.originalInput)
                    .fontWeight(.medium)

                Text("(\(blockedURL.selectedDomains.count)/\(blockedURL.expandedDomains.count) selected)")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Button {
                    viewModel.removeURL(blockedURL)
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.borderless)
                .help("Remove this URL group")
            }
        }
    }
}
