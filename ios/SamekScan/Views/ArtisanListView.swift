import SwiftUI

struct ArtisanListView: View {
    @State private var artisans: [Artisan] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color.samekCream
                    .ignoresSafeArea()
                
                if artisans.isEmpty {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color.samekTerracotta))
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(artisans) { artisan in
                                NavigationLink(destination: ArtisanDetailView(artisan: artisan)) {
                                    ArtisanRow(artisan: artisan)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Pengrajin Lokal")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadArtisans()
            }
        }
    }
    
    private func loadArtisans() {
        self.artisans = DatabaseManager.shared.fetchArtisans()
    }
}

struct ArtisanRow: View {
    let artisan: Artisan
    
    var body: some View {
        HStack(spacing: 20) {
            // Artisan avatar badge (Luxury Terracotta circle)
            ZStack {
                Circle()
                    .fill(Color.samekTerracotta.opacity(0.12))
                    .frame(width: 60, height: 60)
                
                Image(systemName: "hand.raised.fill")
                    .foregroundColor(Color.samekTerracotta)
                    .font(.system(size: 20))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(artisan.nama)
                    .font(.system(.headline, design: .serif))
                    .fontWeight(.bold)
                    .foregroundColor(Color.samekCharcoal)
                
                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.caption2)
                        .foregroundColor(Color.samekTerracotta)
                    Text(artisan.lokasi)
                        .font(.caption)
                        .foregroundColor(Color.samekSecondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "arrow.right")
                .foregroundColor(Color.samekTerracotta)
                .font(.system(size: 14, weight: .semibold))
        }
        .padding(18)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.02), radius: 10, x: 0, y: 5)
    }
}
