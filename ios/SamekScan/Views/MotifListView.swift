import SwiftUI

struct MotifListView: View {
    @State private var motifs: [Motif] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color.samekCream
                    .ignoresSafeArea()
                
                if motifs.isEmpty {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color.samekTerracotta))
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(motifs) { motif in
                                NavigationLink(destination: MotifDetailView(motif: motif)) {
                                    MotifRow(motif: motif)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Motif Minangkabau")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadMotifs()
            }
        }
    }
    
    private func loadMotifs() {
        self.motifs = DatabaseManager.shared.fetchMotifs()
    }
}

struct MotifRow: View {
    let motif: Motif
    
    var body: some View {
        HStack(spacing: 20) {
            // Motif Image Placeholder/Asset
            ZStack {
                Color.samekTerracotta.opacity(0.1) // Terracotta base
                    .frame(width: 84, height: 84)
                    .cornerRadius(20)
                
                // Overlay text showing initials of motif
                Text(String(motif.namaMotif.prefix(2)).uppercased())
                    .font(.system(.title3, design: .serif))
                    .fontWeight(.bold)
                    .foregroundColor(Color.samekTerracotta)
                
                if let image = UIImage(named: motif.imagePath) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 84, height: 84)
                        .cornerRadius(20)
                        .clipped()
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(motif.namaMotif)
                    .font(.system(.headline, design: .serif))
                    .fontWeight(.bold)
                    .foregroundColor(Color.samekCharcoal)
                
                Text(motif.deskripsi)
                    .font(.caption)
                    .foregroundColor(Color.samekSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(3)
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
