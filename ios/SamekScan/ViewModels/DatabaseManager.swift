import Foundation
import SQLite3

class DatabaseManager {
    static let shared = DatabaseManager()
    private var db: OpaquePointer?
    
    private init() {
        openDatabase()
        createTables()
        seedInitialData()
    }
    
    deinit {
        if db != nil {
            sqlite3_close(db)
        }
    }
    
    private func openDatabase() {
        do {
            let fileManager = FileManager.default
            let documentsURL = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            let dbURL = documentsURL.appendingPathComponent("samek_scan.sqlite")
            
            if sqlite3_open(dbURL.path, &db) != SQLITE_OK {
                print("Error: Could not open database at path: \(dbURL.path)")
            } else {
                print("Database opened successfully at: \(dbURL.path)")
            }
        } catch {
            print("Error finding document directory: \(error)")
        }
    }
    
    private func createTables() {
        let scanHistoryQuery = """
        CREATE TABLE IF NOT EXISTS ScanHistory (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            image_path TEXT,
            result TEXT,
            confidence REAL,
            scanned_at TEXT
        );
        """
        
        let motifQuery = """
        CREATE TABLE IF NOT EXISTS Motif (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama_motif TEXT,
            deskripsi TEXT,
            filosofi TEXT,
            image_path TEXT
        );
        """
        
        let pengrajinQuery = """
        CREATE TABLE IF NOT EXISTS Pengrajin (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT,
            lokasi TEXT,
            deskripsi TEXT,
            kontak TEXT
        );
        """
        
        executeSQL(scanHistoryQuery, label: "ScanHistory Table")
        executeSQL(motifQuery, label: "Motif Table")
        executeSQL(pengrajinQuery, label: "Pengrajin Table")
    }
    
    private func executeSQL(_ query: String, label: String) {
        var statement: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            if sqlite3_step(statement) == SQLITE_DONE {
                // Success
            } else {
                print("Error executing: \(label)")
            }
        } else {
            print("Error preparing: \(label)")
        }
        sqlite3_finalize(statement)
    }
    
    private func seedInitialData() {
        // Seed Motifs if empty
        if fetchMotifs().isEmpty {
            let motifs = [
                Motif(
                    namaMotif: "Pucuak Rabuang",
                    deskripsi: "Motif menyerupai tunas bambu muda yang kian tumbuh tinggi. Melambangkan dinamisme kehidupan masyarakat Minangkabau.",
                    filosofi: "Pertumbuhan, kerendahan hati, dan kebermanfaatan. Sebagaimana bambu yang berguna dari rebung hingga tua, manusia harus terus berkembang dan memberi manfaat bagi sesama.",
                    imagePath: "pucuak_rabuang"
                ),
                Motif(
                    namaMotif: "Kaluak Paku",
                    deskripsi: "Motif berbentuk pakis yang meliuk melingkar ke dalam dan keluar. Menggambarkan arah tumbuh pakis yang fleksibel namun kokoh.",
                    filosofi: "Tanggung jawab mendidik anak kemenakan. Kaluak paku melingkar ke dalam berarti menjaga keluarga sendiri, lalu meliuk keluar berarti berkontribusi sosial bagi masyarakat luas.",
                    imagePath: "kaluak_paku"
                ),
                Motif(
                    namaMotif: "Sajamba Makan",
                    deskripsi: "Motif menyerupai jajaran dulang saji piring adat yang tersusun rapi. Mewakili tata cara perjamuan makan adat Minang.",
                    filosofi: "Kebersamaan, keramahtamahan, dan musyawarah. Melambangkan kesetaraan dalam makan bersama dan pentingnya mufakat dalam mengambil keputusan.",
                    imagePath: "sajamba_makan"
                )
            ]
            
            for motif in motifs {
                insertMotif(motif)
            }
            print("Seeded Motifs successfully.")
        }
        
        // Seed Pengrajin if empty
        if fetchArtisans().isEmpty {
            let artisans = [
                Artisan(
                    nama: "Rumah Sulam Sefni",
                    lokasi: "Jalan Raya Jorong Patir, Nagari Situmbuk",
                    deskripsi: "Pusat kerajinan terkemuka yang memproduksi berbagai variasi sulaman Kapalo Samek tradisional Situmbuk dengan pengerjaan tangan yang halus dan bernilai seni tinggi.",
                    kontak: "@rumahsulamsefni"
                ),
                Artisan(
                    nama: "UP2K PKK Pelangi Nagari Situmbuk",
                    lokasi: "Nagari Situmbuk, Tanah Datar",
                    deskripsi: "Kelompok usaha binaan PKK setempat yang menjadi pelopor pelestarian sulaman Kapalo Samek dan sukses meraih prestasi juara tingkat nasional untuk kategori kerajinan daerah.",
                    kontak: "PKK Situmbuk"
                )
            ]
            
            for artisan in artisans {
                insertArtisan(artisan)
            }
            print("Seeded Artisans successfully.")
        }
    }
    
    // MARK: - Scan History Operations
    
    func saveScan(record: ScanRecord) {
        let query = "INSERT INTO ScanHistory (image_path, result, confidence, scanned_at) VALUES (?, ?, ?, ?);"
        var statement: OpaquePointer?
        
        let dateFormatter = ISO8601DateFormatter()
        let dateString = dateFormatter.string(from: record.scannedAt)
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (record.imagePath as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 2, (record.result as NSString).utf8String, -1, nil)
            sqlite3_bind_double(statement, 3, record.confidence)
            sqlite3_bind_text(statement, 4, (dateString as NSString).utf8String, -1, nil)
            
            if sqlite3_step(statement) != SQLITE_DONE {
                print("Error inserting scan record")
            }
        }
        sqlite3_finalize(statement)
    }
    
    func fetchScanHistory() -> [ScanRecord] {
        var records: [ScanRecord] = []
        let query = "SELECT id, image_path, result, confidence, scanned_at FROM ScanHistory ORDER BY id DESC;"
        var statement: OpaquePointer?
        
        let dateFormatter = ISO8601DateFormatter()
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(statement, 0))
                let imagePath = String(cString: sqlite3_column_text(statement, 1))
                let result = String(cString: sqlite3_column_text(statement, 2))
                let confidence = sqlite3_column_double(statement, 3)
                let dateStr = String(cString: sqlite3_column_text(statement, 4))
                let scannedAt = dateFormatter.date(from: dateStr) ?? Date()
                
                records.append(ScanRecord(id: id, imagePath: imagePath, result: result, confidence: confidence, scannedAt: scannedAt))
            }
        }
        sqlite3_finalize(statement)
        return records
    }
    
    // MARK: - Motif Operations
    
    private func insertMotif(_ motif: Motif) {
        let query = "INSERT INTO Motif (nama_motif, deskripsi, filosofi, image_path) VALUES (?, ?, ?, ?);"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (motif.namaMotif as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 2, (motif.deskripsi as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 3, (motif.filosofi as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 4, (motif.imagePath as NSString).utf8String, -1, nil)
            
            if sqlite3_step(statement) != SQLITE_DONE {
                print("Error inserting motif")
            }
        }
        sqlite3_finalize(statement)
    }
    
    func fetchMotifs() -> [Motif] {
        var motifs: [Motif] = []
        let query = "SELECT id, nama_motif, deskripsi, filosofi, image_path FROM Motif;"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(statement, 0))
                let nama = String(cString: sqlite3_column_text(statement, 1))
                let deskripsi = String(cString: sqlite3_column_text(statement, 2))
                let filosofi = String(cString: sqlite3_column_text(statement, 3))
                let imagePath = String(cString: sqlite3_column_text(statement, 4))
                
                motifs.append(Motif(id: id, namaMotif: nama, deskripsi: deskripsi, filosofi: filosofi, imagePath: imagePath))
            }
        }
        sqlite3_finalize(statement)
        return motifs
    }
    
    // MARK: - Artisan Operations
    
    private func insertArtisan(_ artisan: Artisan) {
        let query = "INSERT INTO Pengrajin (nama, lokasi, deskripsi, kontak) VALUES (?, ?, ?, ?);"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            sqlite3_bind_text(statement, 1, (artisan.nama as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 2, (artisan.lokasi as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 3, (artisan.deskripsi as NSString).utf8String, -1, nil)
            sqlite3_bind_text(statement, 4, (artisan.kontak as NSString).utf8String, -1, nil)
            
            if sqlite3_step(statement) != SQLITE_DONE {
                print("Error inserting artisan")
            }
        }
        sqlite3_finalize(statement)
    }
    
    func fetchArtisans() -> [Artisan] {
        var artisans: [Artisan] = []
        let query = "SELECT id, nama, lokasi, deskripsi, kontak FROM Pengrajin;"
        var statement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK {
            while sqlite3_step(statement) == SQLITE_ROW {
                let id = Int(sqlite3_column_int(statement, 0))
                let nama = String(cString: sqlite3_column_text(statement, 1))
                let lokasi = String(cString: sqlite3_column_text(statement, 2))
                let deskripsi = String(cString: sqlite3_column_text(statement, 3))
                let kontak = String(cString: sqlite3_column_text(statement, 4))
                
                artisans.append(Artisan(id: id, nama: nama, lokasi: lokasi, deskripsi: deskripsi, kontak: kontak))
            }
        }
        sqlite3_finalize(statement)
        return artisans
    }
}
