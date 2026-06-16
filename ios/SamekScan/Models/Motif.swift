import Foundation

struct Motif: Identifiable, Codable {
    var id: Int?
    var namaMotif: String
    var deskripsi: String
    var filosofi: String
    var imagePath: String // Local asset image name or path
}
