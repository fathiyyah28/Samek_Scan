import SwiftUI

struct ArtisanDetailView: View {
    let artisan: Artisan
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                
                // Profile Headline Header
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(Color.samekIvory)
                            .frame(width: 120, height: 120)
                            .overlay(
                                Circle()
                                    .stroke(Color.samekTerracotta.opacity(0.4), lineWidth: 2)
                            )
                        
                        Image(systemName: "house.and.flag.fill")
                            .font(.system(size: 44))
                            .foregroundColor(Color.samekTerracotta)
                    }
                    
                    VStack(spacing: 8) {
                        Text(artisan.nama)
                            .font(.system(.title2, design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(Color.samekCharcoal)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.caption)
                                .foregroundColor(Color.samekTerracotta)
                            Text(artisan.lokasi)
                                .font(.subheadline)
                                .foregroundColor(Color.samekSecondary)
                        }
                    }
                }
                .padding(.top, 28)
                .frame(maxWidth: .infinity)
                
                // Story Card (Editorial Magazine Bio)
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Image(systemName: "hand.raised.fill")
                            .foregroundColor(Color.samekTerracotta)
                        Text("Kisah & Dedikasi")
                            .font(.system(.headline, design: .serif))
                            .foregroundColor(Color.samekCharcoal)
                    }
                    
                    Text(artisan.deskripsi)
                        .font(.body)
                        .foregroundColor(Color.samekCharcoal.opacity(0.85))
                        .lineSpacing(7)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .cornerRadius(28)
                .padding(.horizontal)
                .shadow(color: Color.black.opacity(0.02), radius: 10, x: 0, y: 5)
                
                // Contact Card
                VStack(alignment: .leading, spacing: 18) {
                    Text("Hubungi Lokakarya")
                        .font(.system(.headline, design: .serif))
                        .foregroundColor(Color.samekCharcoal)
                    
                    HStack {
                        Image(systemName: "phone.fill")
                            .foregroundColor(Color.samekTerracotta)
                            .frame(width: 24)
                        Text(artisan.kontak)
                            .foregroundColor(Color.samekCharcoal)
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        Button(action: {
                            UIPasteboard.general.string = artisan.kontak
                        }) {
                            Text("Salin")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.samekTerracotta)
                                .cornerRadius(16)
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.samekLightGold)
                .cornerRadius(28)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.samekGold.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .background(Color.samekCream.ignoresSafeArea())
        .navigationTitle("Profil Pengrajin")
        .navigationBarTitleDisplayMode(.inline)
    }
}
