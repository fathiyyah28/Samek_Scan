import Foundation

struct ScanRecord: Identifiable, Codable {
    var id: Int?
    var imagePath: String
    var result: String // "Asli" or "Mesin"
    var confidence: Double // e.g., 0.95 (representing 95%)
    var scannedAt: Date
    
    var confidencePercentageString: String {
        return String(format: "%.0f%%", confidence * 100)
    }
}
