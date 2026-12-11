import SwiftUI
import SwiftData

@main
struct SamzyOfflinePaymentApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: PaymentRecord.self)
    }
}
