import SwiftUI

struct ScanView: View {
    @StateObject private var viewModel = ScanViewModel()
    @State private var showingImagePicker = false
    @State private var pickerSourceType: UIImagePickerController.SourceType = .photoLibrary
    @State private var showingSourceSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Editorial Cream Background
                Color.samekCream
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 36) {
                        
                        if let image = viewModel.scannedImage {
                            // Active Scan View
                            VStack(spacing: 28) {
                                // Close-up viewfinder / Preview card
                                ZStack {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 340)
                                        .cornerRadius(28)
                                        .clipped()
                                    
                                    // Camera Focus Guide Overlay
                                    if !viewModel.showResult && !viewModel.isScanning {
                                        FocusGuideOverlay()
                                    }
                                    
                                    // Laser scanning line animation
                                    if viewModel.isScanning {
                                        ScanningLineView()
                                            .frame(height: 340)
                                            .cornerRadius(28)
                                    }
                                }
                                .padding(.horizontal)
                                .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 6)
                                
                                // Action Controls
                                if !viewModel.isScanning {
                                    VStack(spacing: 16) {
                                        if !viewModel.showResult {
                                            Button(action: {
                                                viewModel.analyzeImage(image)
                                            }) {
                                                HStack {
                                                    Image(systemName: "wand.magic.sparkles")
                                                    Text("Jalankan Analisis AI")
                                                }
                                                .font(.headline)
                                                .fontWeight(.bold)
                                                .foregroundColor(.white)
                                                .padding(.vertical, 16)
                                                .frame(maxWidth: .infinity)
                                                .background(Color.samekTerracotta)
                                                .cornerRadius(28)
                                            }
                                        }
                                        
                                        Button(action: {
                                            showingSourceSheet = true
                                        }) {
                                            Text(viewModel.showResult ? "Pindai Kain Baru" : "Ganti Gambar")
                                                .font(.subheadline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(Color.samekCharcoal)
                                                .padding(.vertical, 14)
                                                .frame(maxWidth: .infinity)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 28)
                                                        .stroke(Color.samekSecondary.opacity(0.3), lineWidth: 1.5)
                                                )
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                                
                                // Scanning State
                                if viewModel.isScanning {
                                    VStack(spacing: 16) {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: Color.samekTerracotta))
                                        Text("Menganalisis struktur simpul sulaman...")
                                            .font(.caption)
                                            .foregroundColor(Color.samekSecondary)
                                    }
                                    .padding(.vertical, 24)
                                }
                                
                                // prediction results
                                if viewModel.showResult {
                                    ResultCard(result: viewModel.predictionResult, confidence: viewModel.confidence)
                                        .transition(.move(edge: .bottom).combined(with: .opacity))
                                        .padding(.horizontal)
                                }
                            }
                        } else {
                            // Home / Hero Editorial layout
                            VStack(alignment: .leading, spacing: 28) {
                                
                                // App Branding
                                HStack {
                                    Image(systemName: "camera.macro")
                                        .foregroundColor(Color.samekTerracotta)
                                        .font(.title3)
                                    Text("SAMEK-SCAN")
                                        .font(.system(.subheadline, design: .serif))
                                        .fontWeight(.bold)
                                        .tracking(2)
                                        .foregroundColor(Color.samekCharcoal)
                                }
                                .padding(.horizontal)
                                .padding(.top, 12)
                                
                                // Macro Hero Image (Luxury editorial style)
                                ZStack(alignment: .bottomLeading) {
                                    // Custom visual representation for hero
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.samekTerracotta, Color.samekCharcoal]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    .frame(height: 380)
                                    .cornerRadius(28)
                                    
                                    // Simulated macro embroidery texture
                                    VStack {
                                        Spacer()
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 60))
                                            .foregroundColor(Color.samekGold.opacity(0.4))
                                            .padding(.bottom, 60)
                                        Spacer()
                                    }
                                    .frame(maxWidth: .infinity)
                                    
                                    // Soft overlay text
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("KERAJINAN TANGAN WARISAN")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(Color.samekGold)
                                            .tracking(1.5)
                                        
                                        Text("Sulam Kapalo Samek")
                                            .font(.system(.title, design: .serif))
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    }
                                    .padding(28)
                                }
                                .padding(.horizontal)
                                .shadow(color: Color.black.opacity(0.05), radius: 15, x: 0, y: 8)
                                
                                // Headline text section
                                VStack(alignment: .leading, spacing: 14) {
                                    Text("Discover Authentic\nCraftsmanship")
                                        .font(.system(size: 34, weight: .semibold, design: .serif))
                                        .foregroundColor(Color.samekCharcoal)
                                        .lineSpacing(4)
                                    
                                    Text("Gunakan pemindai makro AI kami untuk mendeteksi keaslian rajutan benang emas tradisional Kapalo Samek dan selamatkan kelangsungan ekonomi para pengrajin lokal.")
                                        .font(.subheadline)
                                        .foregroundColor(Color.samekSecondary)
                                        .lineSpacing(6)
                                }
                                .padding(.horizontal)
                                .padding(.top, 8)
                                
                                // CTA Button
                                Button(action: {
                                    showingSourceSheet = true
                                }) {
                                    HStack {
                                        Image(systemName: "camera.fill")
                                        Text("Scan Authenticity")
                                    }
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.vertical, 18)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.samekTerracotta)
                                    .cornerRadius(28)
                                    .shadow(color: Color.samekTerracotta.opacity(0.3), radius: 10, x: 0, y: 5)
                                }
                                .padding(.horizontal)
                                .padding(.top, 8)
                                
                                // Cultural Showcase card
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Warisan & Filosofi Minang")
                                        .font(.system(.headline, design: .serif))
                                        .foregroundColor(Color.samekCharcoal)
                                        .padding(.horizontal)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 16) {
                                            CulturalPreviewCard(title: "Motif Pucuak Rabuang", desc: "Melambangkan awal pertumbuhan dan kemanfaatan hidup.")
                                            CulturalPreviewCard(title: "Simpul Kapalo Samek", desc: "Rajutan kepala peniti 3D yang dibuat manual dengan ketelitian tinggi.")
                                        }
                                        .padding(.horizontal)
                                    }
                                }
                                .padding(.bottom, 32)
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .confirmationDialog("Pilih Sumber Gambar", isPresented: $showingSourceSheet, titleVisibility: .visible) {
                Button("Kamera") {
                    pickerSourceType = .camera
                    showingImagePicker = true
                }
                Button("Galeri Foto") {
                    pickerSourceType = .photoLibrary
                    showingImagePicker = true
                }
                Button("Batal", role: .cancel) {}
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(sourceType: pickerSourceType, selectedImage: $viewModel.scannedImage)
            }
        }
    }
}

// MARK: - Focus Guide Overlay Helper
struct FocusGuideOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.25)
            
            // Central focus guide
            Circle()
                .blendMode(.destinationOut)
                .frame(width: 200, height: 200)
            
            Circle()
                .stroke(Color.samekGold, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [15, 10]))
                .frame(width: 200, height: 200)
                .shadow(color: Color.samekGold.opacity(0.5), radius: 8)
            
            VStack {
                Text("Sejajarkan Simpul Sulaman")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(Color.samekLightGold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.samekCharcoal.opacity(0.7))
                    .cornerRadius(10)
                    .padding(.top, 240)
            }
        }
        .compositingGroup()
    }
}

// MARK: - Cultural Preview Card Helper
struct CulturalPreviewCard: View {
    let title: String
    let desc: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.subheadline, design: .serif))
                .fontWeight(.bold)
                .foregroundColor(Color.samekCharcoal)
            Text(desc)
                .font(.caption)
                .foregroundColor(Color.samekSecondary)
                .lineLimit(2)
        }
        .padding(20)
        .frame(width: 240, height: 110, alignment: .leading)
        .background(Color.samekIvory)
        .cornerRadius(24)
    }
}

// MARK: - Result Card Redesign
struct ResultCard: View {
    let result: String
    let confidence: Double
    
    var body: some View {
        VStack(spacing: 24) {
            // Authentic / Machine Badge & Score
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("AUTHENTICITY SCORE")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(Color.samekSecondary)
                        .tracking(1.5)
                    
                    Text(result == "Asli" ? "Sulam Autentik (Tangan)" : "Bordir Imitasi (Mesin)")
                        .font(.system(.title3, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(result == "Asli" ? Color.samekTerracotta : Color.red)
                }
                
                Spacer()
                
                // Score circular representation
                ZStack {
                    Circle()
                        .stroke(Color.samekIvory, lineWidth: 6)
                        .frame(width: 65, height: 65)
                    
                    Circle()
                        .trim(from: 0.0, to: CGFloat(confidence))
                        .stroke(result == "Asli" ? Color.samekTerracotta : Color.red, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 65, height: 65)
                        .rotationEffect(.degrees(-90))
                    
                    Text(String(format: "%.0f%%", confidence * 100))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color.samekCharcoal)
                }
            }
            
            Divider()
                .background(Color.samekSecondary.opacity(0.15))
            
            // Explainability Section (AI Findings)
            VStack(alignment: .leading, spacing: 14) {
                Text("AI Findings & Texture Analysis")
                    .font(.system(.headline, design: .serif))
                    .foregroundColor(Color.samekCharcoal)
                
                VStack(alignment: .leading, spacing: 10) {
                    if result == "Asli" {
                        CharacteristicRow(isTrue: true, text: "Kepadatan simpul Kapalo Samek organik")
                        CharacteristicRow(isTrue: true, text: "Ketegangan benang emas bervariasi (3D)")
                        CharacteristicRow(isTrue: true, text: "Jarak rajutan tidak matematis khas tangan")
                    } else {
                        CharacteristicRow(isTrue: false, text: "Pola jahitan presisi industri komputerisasi")
                        CharacteristicRow(isTrue: false, text: "Jarak antar simpul benar-benar seragam")
                        CharacteristicRow(isTrue: false, text: "Ketiadaan struktur rajutan bertumpuk")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .background(Color.samekSecondary.opacity(0.15))
            
            // Cultural Significance Section
            VStack(alignment: .leading, spacing: 12) {
                Text("CULTURAL SIGNIFICANCE")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(Color.samekSecondary)
                    .tracking(1.5)
                
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(result == "Asli" ? "Rekomendasi Motif: Kaluak Paku" : "Motif Terkait: Sajamba Makan")
                            .font(.system(.subheadline, design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(Color.samekCharcoal)
                        Text(result == "Asli" ? "Melambangkan ajaran adat Minang agar manusia belajar dari alam dan selalu mawas diri sejak usia rebung hingga dewasa." : "Melambangkan tradisi kebersamaan makan bersama saat upacara adat Minangkabau.")
                            .font(.caption)
                            .foregroundColor(Color.samekSecondary)
                            .lineSpacing(4)
                    }
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .foregroundColor(Color.samekTerracotta)
                        .font(.title2)
                        .padding(.top, 4)
                }
                .padding(16)
                .background(Color.samekIvory)
                .cornerRadius(20)
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.03), radius: 15, x: 0, y: 8)
    }
}
