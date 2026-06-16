# Samek-Scan: AI-Powered Authenticity Scanner for Sulam Kapalo Samek

**Samek-Scan** adalah aplikasi pendeteksi keaslian kerajinan tradisional **Sulam Kapalo Samek** (sulam khas Minangkabau) berbasis Artificial Intelligence (AI). Aplikasi ini memanfaatkan teknologi *Computer Vision* untuk membedakan detail simpul sulaman buatan tangan (autentik) dengan sulaman mesin/komputer (imitasi) melalui analisis citra makro. Selain itu, aplikasi ini terintegrasi dengan database budaya berisi informasi makna motif dan profil pengrajin lokal guna melestarikan warisan budaya Minangkabau.

---

## 1. Teknologi yang Digunakan (Tech Stack)

### **A. Machine Learning Pipeline (Python)**
* **TensorFlow / Keras**: Digunakan untuk membangun, melatih, dan mengevaluasi model Convolutional Neural Network (CNN) untuk klasifikasi tekstur makro.
* **CoreMLTools**: Library converter untuk mengubah model terlatih Keras (`.keras`) menjadi format CoreML (`.mlmodel`) agar dapat berjalan secara lokal di perangkat iOS tanpa koneksi internet.
* **Pillow (PIL)**: Digunakan untuk prapemrosesan citra makro dan pembuatan data sintetis.

### **B. Mobile Application (iOS / SwiftUI)**
* **SwiftUI**: Framework UI modern deklaratif untuk menyusun tampilan antarmuka mobile yang responsif.
* **Vision & CoreML Frameworks**: Framework bawaan iOS untuk menjalankan inferensi model klasifikasi gambar secara lokal di perangkat.
* **SQLite3 (Native C Library)**: Sistem manajemen database lokal bawaan iOS untuk menyimpan riwayat pemindaian, data motif, dan profil pengrajin tanpa dependensi eksternal.

### **C. Interactive Web Simulator (HTML/CSS/JS)**
* **HTML5 & Vanilla CSS**: Struktur antarmuka premium dengan desain *glassmorphism* modern serta palet warna adat Minang (Merah Maroon, Kuning Emas, dan Hitam Charcoal).
* **JavaScript & LocalStorage**: Pengontrol navigasi halaman, simulasi deteksi AI, serta mock database persisten untuk riwayat pemindaian.

---

## 2. Struktur Folder Proyek

```
Samek-Scan/
├── README.md                       # Dokumentasi panduan utama proyek ini
├── artifacts/                      # Berkas analisis & walkthrough sistem
│   ├── implementation_plan.md      # Perancangan arsitektur dan database
│   └── walkthrough.md              # Langkah-langkah detail eksekusi
├── ml/                             # Kode pipeline Machine Learning (Python)
│   ├── requirements.txt            # Dependensi library Python yang dibutuhkan
│   ├── dataset_generator.py        # Pembuat gambar sampel/sintetis untuk uji coba awal
│   ├── train.py                    # Script pelatihan model CNN Keras
│   └── convert_to_coreml.py        # Script konversi Keras -> Apple CoreML (.mlmodel)
├── ios/                            # Kode sumber aplikasi iOS (SwiftUI)
│   └── SamekScan/
│       ├── SamekScanApp.swift      # Entry point aplikasi SwiftUI
│       ├── Models/                 # Struktur data objek (ScanRecord, Motif, Artisan)
│       ├── ViewModels/             # Logika bisnis & interaksi DB (DatabaseManager, ScanViewModel)
│       └── Views/                  # Desain antarmuka (Scanner, Riwayat, Motif, Pengrajin)
└── web-prototype/                  # Prototipe interaktif untuk Windows/Web preview
    ├── index.html                  # Halaman utama prototipe
    ├── styles.css                  # Gaya tampilan (Minang-themed glassmorphism)
    └── app.js                      # Logika simulator AI & mock database
```

---

## 3. Alur Kerja Sistem (System Flow)

```mermaid
graph TD
    A[Ambil Gambar Makro Simpul] --> B[Prapemrosesan & Resize ke 224x224]
    B --> C[Model CNN / CoreML Classifier]
    C --> D{Prediksi Model}
    D -->|Kelas 0| E[Autentik / Asli - Tangan]
    D -->|Kelas 1| F[Imitasi / Mesin - Bordir]
    E --> G[Tampilkan Hasil & Confidence Score]
    F --> G
    G --> H[Simpan ke Database SQLite]
    G --> I[Rekomendasi Edukasi Motif & Profil Pengrajin]
```

---

## 4. Cara Menjalankan Proyek

### **Langkah 1: Menjalankan Prototipe Web (Windows/Mac/Linux)**
Prototipe ini berguna untuk menguji fungsionalitas UI, alur kamera AI, dan database lokal langsung dari browser.
1. Server lokal saat ini sudah aktif berjalan di komputer Anda pada port `8000`.
2. Buka browser Anda dan akses: **[http://localhost:8000/](http://localhost:8000/)**
3. Anda dapat mengunggah foto sendiri atau menekan kartu **Contoh Asli / Contoh Mesin** untuk mencoba simulasi deteksi AI.

---

### **Langkah 2: Menyiapkan Pipeline ML & Melatih Model (Python)**
Untuk membangun model klasifikasi riil menggunakan foto kain Anda sendiri:
1. Pastikan Python 3.8+ terinstal di komputer.
2. Buka terminal (PowerShell/CMD) di dalam folder `ml/` dan instal pustaka:
   ```bash
   pip install -r requirements.txt
   ```
3. Kumpulkan foto detail sulaman (makro). Tempatkan file gambar ke dalam folder yang sesuai:
   * **Autentik (Tangan)**: `ml/dataset/asli/`
   * **Imitasi (Mesin)**: `ml/dataset/mesin/`
   *(Catatan: Jika belum memiliki foto, jalankan `python dataset_generator.py` untuk membuat data sintetis untuk pengujian).*
4. Jalankan pelatihan model:
   ```bash
   python train.py
   ```
   *Proses ini menghasilkan file `model.keras`.*
5. Konversikan model ke format Apple CoreML:
   ```bash
   python convert_to_coreml.py
   ```
   *Proses ini menghasilkan file `SamekScanClassifier.mlmodel`.*

---

### **Langkah 3: Menjalankan Aplikasi Mobile (iOS / Xcode)**
Untuk menguji aplikasi di perangkat iOS (memerlukan macOS dan Xcode):
1. Buka Xcode dan pilih **Create a new project** -> **SwiftUI App** -> beri nama `SamekScan`.
2. Hapus file template bawaan, lalu salin/drag folder `Models`, `ViewModels`, dan `Views` dari direktori `ios/SamekScan/` proyek ini ke dalam navigasi proyek Xcode Anda.
3. Salin/drag file `SamekScanClassifier.mlmodel` yang dihasilkan pada Langkah 2 ke dalam proyek Xcode.
4. Hubungkan iPhone atau jalankan Simulator, lalu klik tombol **Run/Play** di Xcode.

---

## 5. Hubungan Antar Data (Desain Database SQLite)

Aplikasi mobile menggunakan SQLite secara lokal untuk mengelola tiga tabel:
1. **`ScanHistory`**: Menyimpan metadata gambar hasil pemindaian, keputusan klasifikasi ("Asli" / "Mesin"), tingkat kepercayaan (*confidence score*), dan tanggal scan.
2. **`Motif`**: Berisi kamus motif sulaman Minang (*Pucuak Rabuang, Kaluak Paku*, dll.) beserta makna filosofisnya.
3. **`Pengrajin`**: Profil kelompok pengrajin tradisional lokal untuk memudahkan pembeli menghubungi mereka guna mendukung UMKM daerah.
