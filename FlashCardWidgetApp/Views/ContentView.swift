import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DeckListView()
                .tabItem {
                    Label("Bộ thẻ", systemImage: "rectangle.stack.fill")
                }

            StudyHubView()
                .tabItem {
                    Label("Ôn tập", systemImage: "graduationcap.fill")
                }

            WidgetSettingsView()
                .tabItem {
                    Label("Widget", systemImage: "rectangle.grid.1x2.fill")
                }
        }
    }
}
