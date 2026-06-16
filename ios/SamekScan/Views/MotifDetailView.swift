import SwiftUI

struct MotifDetailView: View {
    let motif: Motif
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                
                // Visual Header / Banner card
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [Color.samekTerracotta, Color.samekCharcoal]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 220)
                    .cornerRadius(28)
                    
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundColor(Color.samekGold)
                        
                        Text(motif.namaMotif)
                            .font(.system(.title, design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    if let image = UIImage(named: motif.imagePath) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .cornerRadius(28)
                            .clipped()
                    }
                }
                .padding(.horizontal)
                .padding(.top, 16)
                .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
                
                // About Section (Cream Luxury Card)
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle")
                            .foregroundColor(Color.samekTerracotta)
                        Text("Tentang Motif")
                            .font(.system(.headline, design: .serif))
                            .foregroundColor(Color.samekCharcoal)
                    }
                    
                    Text(motif.deskripsi)
                        .font(.body)
                        .foregroundColor(Color.samekCharcoal.opacity(0.85))
                        .lineSpacing(6)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(28)
                .padding(.horizontal)
                .shadow(color: Color.black.opacity(0.02), radius: 8, x: 0, y: 4)
                
                // Philosophy & Cultural Storytelling Section (Terracotta Accent border Card)
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Image(systemName: "quote.opening")
                            .foregroundColor(Color.samekTerracotta)
                        Text("Filosofi & Makna Budaya")
                            .font(.system(.headline, design: .serif))
                            .foregroundColor(Color.samekCharcoal)
                    }
                    
                    Text(motif.filosofi)
                        .font(.system(.body, design: .serif))
                        .italic()
                        .foregroundColor(Color.samekCharcoal.opacity(0.9))
                        .lineSpacing(7)
                        .padding(.leading, 8)
                        .border(width: 3, edges: [.leading], color: Color.samekGold)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.samekLightGold)
                .cornerRadius(28)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.samekGold.opacity(0.25), lineWidth: 1)
                )
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .background(Color.samekCream.ignoresSafeArea())
        .navigationTitle(motif.namaMotif)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// SwiftUI Edge Border Helper Extension
extension View {
    func border(width: CGFloat, edges: [Edge], color: Color) -> some View {
        overlay(EdgeBorder(width: width, edges: edges).foregroundColor(color))
    }
}

struct EdgeBorder: Shape {
    var width: CGFloat
    var edges: [Edge]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for edge in edges {
            var x: CGFloat {
                switch edge {
                case .top, .bottom, .leading: return rect.minX
                case .trailing: return rect.maxX - width
                }
            }

            var y: CGFloat {
                switch edge {
                case .top, .leading, .trailing: return rect.minY
                case .bottom: return rect.maxY - width
                }
            }

            var w: CGFloat {
                switch edge {
                case .top, .bottom: return rect.width
                case .leading, .trailing: return width
                }
            }

            var h: CGFloat {
                switch edge {
                case .top, .bottom: return width
                case .leading, .trailing: return rect.height
                }
            }

            path.addRect(CGRect(x: x, y: y, width: w, height: h))
        }
        return path
    }
}
