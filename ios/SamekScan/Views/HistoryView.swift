import SwiftUI

struct HistoryView: View {
    @State private var scanRecords: [ScanRecord] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                // Luxury Cream background
                Color.samekCream
                    .ignoresSafeArea()
                
                if scanRecords.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock")
                            .font(.system(size: 40))
                            .foregroundColor(Color.samekSecondary)
                        Text("Belum Ada Riwayat")
                            .font(.system(.headline, design: .serif))
                            .foregroundColor(Color.samekCharcoal)
                        Text("Hasil pemindaian kain Sulam Kapalo Samek Anda akan diarsipkan secara lokal di sini.")
                            .font(.caption)
                            .foregroundColor(Color.samekSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 48)
                            .lineSpacing(4)
                    }
                } else {
                    List {
                        ForEach(scanRecords) { record in
                            HistoryRow(record: record)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .padding(.vertical, 8)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Riwayat Pindai")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadHistory()
            }
        }
    }
    
    private func loadHistory() {
        self.scanRecords = DatabaseManager.shared.fetchScanHistory()
    }
}

struct HistoryRow: View {
    let record: ScanRecord
    
    var body: some View {
        HStack(spacing: 16) {
            // Scanned image thumbnail
            if let uiImage = loadImage(named: record.imagePath) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 76, height: 76)
                    .cornerRadius(16)
                    .clipped()
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.samekIvory)
                    .frame(width: 76, height: 76)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(Color.samekSecondary)
                    )
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(record.result == "Asli" ? "Sulam Autentik" : "Bordir Mesin")
                        .font(.system(.subheadline, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(record.result == "Asli" ? Color.samekTerracotta : Color.red)
                    
                    Spacer()
                    
                    Text(record.confidencePercentageString)
                        .font(.system(.subheadline, design: .sansSerif))
                        .fontWeight(.bold)
                        .foregroundColor(Color.samekCharcoal)
                }
                
                Text(formatDate(record.scannedAt))
                    .font(.system(size: 10))
                    .foregroundColor(Color.samekSecondary)
                
                Text(record.result == "Asli" ? "Autentik (Teknik Tradisional)" : "Imitasi (Produksi Mesin)")
                    .font(.system(size: 11))
                    .foregroundColor(Color.samekSecondary)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.02), radius: 8, x: 0, y: 4)
    }
    
    private func loadImage(named filename: String) -> UIImage? {
        let fileManager = FileManager.default
        guard let documentsURL = try? fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false) else { return nil }
        let fileURL = documentsURL.appendingPathComponent(filename)
        return UIImage(contentsOfFile: fileURL.path)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "id_ID")
        return formatter.string(from: date)
    }
}
