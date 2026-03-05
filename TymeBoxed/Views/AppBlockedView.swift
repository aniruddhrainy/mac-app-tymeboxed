import SwiftUI

/// A full-screen view displayed when a blocked application is prevented from opening.
struct AppBlockedView: View {
    let appName: String

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "nosign")
                .font(.system(size: 80))
                .foregroundColor(.red)

            VStack(spacing: 8) {
                Text("App Blocked")
                    .font(.system(size: 32, weight: .bold))
                
                Text("\(appName) has been blocked by TymeBoxed.")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
        .frame(width: 500, height: 350)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
