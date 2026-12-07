import SwiftUI
import UIKit

@main
struct CanvasTransferTestApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()  // the Gallery, or the open project
                #if targetEnvironment(macCatalyst)
                .onAppear {
                    // Smaller than this and the bars overlap.
                    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                        scene.sizeRestrictions?.minimumSize = CGSize(width: 1000, height: 700)
                    }
                }
                #endif
        }
    }
}
