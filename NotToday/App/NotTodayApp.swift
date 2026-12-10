import SwiftData
import SwiftUI

enum ModelContainerFactory {
    static func makeProductionContainer(storeFilename: String = "NotTodayLocal.store") throws -> ModelContainer {
        let schema = Schema([
            SavingsGoal.self,
            DepositLog.self
        ])

        let fileManager = FileManager.default
        let appSupport = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        if !fileManager.fileExists(atPath: appSupport.path) {
            try fileManager.createDirectory(at: appSupport, withIntermediateDirectories: true)
        }

        let storeURL = appSupport.appendingPathComponent(storeFilename)
        // Explicitly disable automatic CloudKit database sync (`cloudKitDatabase: .none`)
        // because our iCloud entitlement is for iCloud Drive (`CloudDocuments`) JSON backups,
        // whereas `.automatic` triggers NSPersistentCloudKitContainer and fails with `loadIssueModelContainer`.
        let config = ModelConfiguration(
            schema: schema,
            url: storeURL,
            allowsSave: true,
            cloudKitDatabase: .none
        )

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Recover gracefully if an incompatible/corrupted store file exists from an older build
            removeStoreFiles(at: storeURL, fileManager: fileManager)
            return try ModelContainer(for: schema, configurations: [config])
        }
    }

    static func removeStoreFiles(at storeURL: URL, fileManager: FileManager = .default) {
        let paths = [
            storeURL.path,
            storeURL.path + "-shm",
            storeURL.path + "-wal"
        ]
        for path in paths where fileManager.fileExists(atPath: path) {
            try? fileManager.removeItem(atPath: path)
        }
    }
}

@main
struct NotTodayApp: App {
    @State private var appState = AppState()

    var sharedModelContainer: ModelContainer = {
        do {
            return try ModelContainerFactory.makeProductionContainer()
        } catch {
            // Last-resort fallback so the app never crashes on launch
            let schema = Schema([SavingsGoal.self, DepositLog.self])
            let memoryConfig = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
            // swiftlint:disable:next force_try
            return try! ModelContainer(for: schema, configurations: [memoryConfig])
        }
    }()

    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView()

                if appState.isShowingSplash {
                    SplashView {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            appState.isShowingSplash = false
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 1.03)))
                    .zIndex(100)
                }
            }
            .environment(appState)
            .preferredColorScheme(appState.isDarkMode ? .dark : .light)
            .dismissKeyboardOnTapOutside()
            .task {
                await appState.exchangeRateService.refreshRatesIfNeeded()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
