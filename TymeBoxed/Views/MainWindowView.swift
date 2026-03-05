import SwiftUI

/// Main window with a 3-tab layout: Apps, URLs, Block Session.
struct MainWindowView: View {
    @StateObject private var appListVM = AppListViewModel()
    @StateObject private var urlBlockVM = URLBlockViewModel()
    @StateObject private var blockSessionVM = BlockSessionViewModel()

    var body: some View {
        TabView {
            AppSelectorView(viewModel: appListVM)
                .tabItem {
                    Label("Apps", systemImage: "square.grid.2x2")
                }
                .tag(0)

            URLSelectorView(viewModel: urlBlockVM)
                .tabItem {
                    Label("URLs", systemImage: "link")
                }
                .tag(1)

            BlockSessionView(
                viewModel: blockSessionVM,
                appListVM: appListVM,
                urlBlockVM: urlBlockVM
            )
            .tabItem {
                Label("Block Session", systemImage: "nosign")
            }
            .tag(2)
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}
