import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.samekIvory)
        
        // Unselected item tint (Secondary Warm Grey)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.samekSecondary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(Color.samekSecondary)]
        
        // Selected item tint (Terracotta Accent)
        let accentColor = UIColor(Color.samekTerracotta)
        appearance.stackedLayoutAppearance.selected.iconColor = accentColor
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: accentColor]
        
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().standardAppearance = appearance
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ScanView()
                .tabItem {
                    Label("Pindai", systemImage: "qrcode.viewfinder")
                }
                .tag(0)
            
            HistoryView()
                .tabItem {
                    Label("Riwayat", systemImage: "clock.arrow.circlepath")
                }
                .tag(1)
            
            MotifListView()
                .tabItem {
                    Label("Motif", systemImage: "book.closed")
                }
                .tag(2)
            
            ArtisanListView()
                .tabItem {
                    Label("Pengrajin", systemImage: "person.2")
                }
                .tag(3)
        }
        .accentColor(Color.samekTerracotta)
        .preferredColorScheme(.light) // Elegant editorial light mode
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
