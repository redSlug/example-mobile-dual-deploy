import SwiftUI

@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "Version \(short) (\(build))"
    }

    /// Written into the bundle by the "Inject Git Commit Hash" build phase
    private var commit: String {
        guard let url = Bundle.main.url(forResource: "commit_hash", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8)
        else { return "unknown" }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: 8) {
            Text("Demo App").font(.title)
            Text(version)
            Text(commit).monospaced()
        }
    }
}
