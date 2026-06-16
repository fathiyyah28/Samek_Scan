// Cultural Database Seed Data
const MOTIFS_DATA = [
    {
        id: 1,
        nama: "Pucuak Rabuang",
        initials: "PR",
        deskripsi: "Motif menyerupai tunas bambu muda yang kian tumbuh tinggi. Melambangkan dinamisme kehidupan masyarakat Minangkabau.",
        filosofi: "Pertumbuhan, kerendahan hati, dan kebermanfaatan. Sebagaimana bambu yang berguna dari rebung hingga tua, manusia harus terus berkembang dan memberi manfaat bagi sesama.",
        themeColor: "linear-gradient(135deg, #5d0f17, #3b060b)"
    },
    {
        id: 2,
        nama: "Kaluak Paku",
        initials: "KP",
        deskripsi: "Motif berbentuk pakis yang meliuk melingkar ke dalam dan keluar. Menggambarkan arah tumbuh pakis yang fleksibel namun kokoh.",
        filosofi: "Tanggung jawab mendidik anak kemenakan. Kaluak paku melingkar ke dalam berarti menjaga keluarga sendiri, lalu meliuk keluar berarti berkontribusi sosial bagi masyarakat luas.",
        themeColor: "linear-gradient(135deg, #420f5d, #25063b)"
    },
    {
        id: 3,
        nama: "Sajamba Makan",
        initials: "SM",
        deskripsi: "Motif menyerupai jajaran dulang saji piring adat yang tersusun rapi. Mewakili tata cara perjamuan makan adat Minang.",
        filosofi: "Kebersamaan, keramahtamahan, dan musyawarah. Melambangkan kesetaraan dalam makan bersama dan pentingnya mufakat dalam mengambil keputusan.",
        themeColor: "linear-gradient(135deg, #0f4c5d, #062b3b)"
    }
];

const ARTISANS_DATA = [
    {
        id: 1,
        nama: "Rumah Sulam Sefni",
        lokasi: "Jalan Raya Jorong Patir, Nagari Situmbuk",
        deskripsi: "Pusat kerajinan terkemuka yang memproduksi berbagai variasi sulaman Kapalo Samek tradisional Situmbuk dengan pengerjaan tangan yang halus dan bernilai seni tinggi.",
        kontak: "@rumahsulamsefni"
    },
    {
        id: 2,
        nama: "UP2K PKK Pelangi Nagari Situmbuk",
        lokasi: "Nagari Situmbuk, Tanah Datar",
        deskripsi: "Kelompok usaha binaan PKK setempat yang menjadi pelopor pelestarian sulaman Kapalo Samek dan sukses meraih prestasi juara tingkat nasional untuk kategori kerajinan daerah.",
        kontak: "PKK Situmbuk"
    }
];

// App State
let currentUploadedImage = null;
let currentSampleType = null; // 'asli', 'mesin', or null
let recommendedMotifId = 1;

// DOM Elements
const navLinks = document.querySelectorAll('.nav-link');
const tabPanes = document.querySelectorAll('.tab-pane');
const uploadPlaceholder = document.getElementById('upload-placeholder');
const imageFileInput = document.getElementById('image-file-input');
const previewPanel = document.getElementById('preview-panel');
const scannedImagePreview = document.getElementById('scanned-image-preview');
const scanningLine = document.getElementById('scanning-line');
const scannerControls = document.getElementById('scanner-controls');
const btnRunScan = document.getElementById('btn-run-scan');
const btnCancelImage = document.getElementById('btn-cancel-image');
const sampleCards = document.querySelectorAll('.sample-card');
const resultPane = document.getElementById('result-pane');
const resultPlaceholder = document.getElementById('result-placeholder');
const resultDisplay = document.getElementById('result-display');
const resultVerdict = document.getElementById('result-verdict');
const confidenceCircle = document.getElementById('confidence-circle');
const confidenceText = document.getElementById('confidence-text');
const characteristicsList = document.getElementById('characteristics-list');
const recMotifName = document.getElementById('rec-motif-name');
const recMotifDesc = document.getElementById('rec-motif-desc');
const btnViewMotifDetails = document.getElementById('btn-view-motif-details');
const historyList = document.getElementById('history-list');
const historyEmpty = document.getElementById('history-empty');
const historyCount = document.getElementById('history-count');
const btnClearHistory = document.getElementById('btn-clear-history');
const motifsGrid = document.getElementById('motifs-grid');
const artisansList = document.getElementById('artisans-list');
const motifModal = document.getElementById('motif-modal');
const motifModalBody = document.getElementById('motif-modal-body');
const closeMotifModal = document.getElementById('close-motif-modal');

// Sidebar Badges
const badgeHistory = document.getElementById('badge-history');
const badgeMotifs = document.getElementById('badge-motifs');
const badgeArtisans = document.getElementById('badge-artisans');

// Page Load Initialization
document.addEventListener('DOMContentLoaded', () => {
    initTabs();
    initUploadActions();
    initSampleSelector();
    initDatabaseViews();
    loadHistoryFromStorage();
    updateSidebarBadges();
});

// TAB SYSTEM
function initTabs() {
    navLinks.forEach(link => {
        link.addEventListener('click', () => {
            const targetTab = link.getAttribute('data-tab');
            
            navLinks.forEach(l => l.classList.remove('active'));
            tabPanes.forEach(p => p.classList.remove('active'));
            
            link.classList.add('active');
            document.getElementById(`tab-${targetTab}`).classList.add('active');
            
            // Reload history display if navigating to history tab
            if (targetTab === 'history') {
                loadHistoryFromStorage();
            }
        });
    });
}

// DRAG & DROP / SELECT UPLOAD
function initUploadActions() {
    // Click custom large gold button triggers upload selection
    uploadPlaceholder.querySelector('.btn-large').addEventListener('click', (e) => {
        e.stopPropagation();
        imageFileInput.click();
    });
    
    uploadPlaceholder.addEventListener('click', () => imageFileInput.click());
    
    imageFileInput.addEventListener('change', (e) => {
        if (e.target.files && e.target.files[0]) {
            handleImageSelected(e.target.files[0]);
        }
    });

    // Drag and drop events
    const scannerBox = document.getElementById('scanner-box');
    ['dragenter', 'dragover'].forEach(eventName => {
        scannerBox.addEventListener(eventName, (e) => {
            e.preventDefault();
            scannerBox.classList.add('dragover');
        }, false);
    });

    ['dragleave', 'drop'].forEach(eventName => {
        scannerBox.addEventListener(eventName, (e) => {
            e.preventDefault();
            scannerBox.classList.remove('dragover');
        }, false);
    });

    scannerBox.addEventListener('drop', (e) => {
        const dt = e.dataTransfer;
        const files = dt.files;
        if (files && files[0]) {
            handleImageSelected(files[0]);
        }
    });

    btnCancelImage.addEventListener('click', resetScanner);
}

function handleImageSelected(file) {
    const reader = new FileReader();
    reader.onload = (e) => {
        currentUploadedImage = e.target.result;
        currentSampleType = null; // Custom upload
        
        scannedImagePreview.src = currentUploadedImage;
        uploadPlaceholder.style.display = 'none';
        previewPanel.style.display = 'flex';
        scannerControls.style.display = 'flex';
        
        // Reset results display
        resultDisplay.style.display = 'none';
        resultPlaceholder.style.display = 'block';
    };
    reader.readAsDataURL(file);
}

function resetScanner() {
    currentUploadedImage = null;
    currentSampleType = null;
    imageFileInput.value = '';
    
    previewPanel.style.display = 'none';
    scannerControls.style.display = 'none';
    uploadPlaceholder.style.display = 'flex';
    scanningLine.classList.remove('animate');
    
    resultDisplay.style.display = 'none';
    resultPlaceholder.style.display = 'block';
    
    // Clear sample selection highlights
    sampleCards.forEach(c => c.classList.remove('active'));
}

// SAMPLE IMAGE SELECTOR
function initSampleSelector() {
    sampleCards.forEach(card => {
        card.addEventListener('click', (e) => {
            e.stopPropagation();
            const type = card.getAttribute('data-sample');
            currentSampleType = type;
            
            // Highlight selected sample card
            sampleCards.forEach(c => c.classList.remove('active'));
            card.classList.add('active');
            
            // Populate image box depending on selection
            if (type === 'asli') {
                currentUploadedImage = 'sample_asli_texture'; // Mock value
                scannedImagePreview.src = 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300" viewBox="0 0 300 300"><rect width="300" height="300" fill="%235d0f17"/><circle cx="60" cy="80" r="14" fill="%23cfa830"/><circle cx="70" cy="88" r="8" fill="%23fae4a0"/><circle cx="210" cy="90" r="18" fill="%23cfa830"/><circle cx="150" cy="210" r="16" fill="%23cfa830"/><path d="M 60 80 Q 130 90 210 90" stroke="%23cfa830" stroke-width="4" fill="none"/><path d="M 210 90 Q 180 150 150 210" stroke="%23cfa830" stroke-width="3" fill="none"/><circle cx="155" cy="215" r="9" fill="%23fae4a0"/></svg>';
            } else {
                currentUploadedImage = 'sample_mesin_texture'; // Mock value
                scannedImagePreview.src = 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300" viewBox="0 0 300 300"><rect width="300" height="300" fill="%235d0f17"/><path d="M 0 30 L 300 30 M 0 90 L 300 90 M 0 150 L 300 150 M 0 210 L 300 210 M 0 270 L 300 270" stroke="%23cfa830" stroke-width="3"/><path d="M 30 0 L 30 300 M 90 0 L 90 300 M 150 0 L 150 300 M 210 0 L 210 300 M 270 0 L 270 300" stroke="%23cfa830" stroke-width="1.5" stroke-opacity="0.5"/></svg>';
            }
            
            uploadPlaceholder.style.display = 'none';
            previewPanel.style.display = 'flex';
            scannerControls.style.display = 'flex';
            
            resultDisplay.style.display = 'none';
            resultPlaceholder.style.display = 'block';
        });
    });

    btnRunScan.addEventListener('click', runAIScanSimulation);
    
    // Wire recommended motif button to open details modal
    btnViewMotifDetails.addEventListener('click', () => {
        const motif = MOTIFS_DATA.find(m => m.id === recommendedMotifId);
        if (motif) {
            openMotifDetailsModal(motif);
        }
    });
}

// SCAN SIMULATOR RUN
function runAIScanSimulation() {
    if (!currentUploadedImage) return;
    
    // UI state: disable buttons and turn on laser line animation
    btnRunScan.disabled = true;
    btnCancelImage.disabled = true;
    scanningLine.classList.add('animate');
    
    // Simulate CNN inference time (2.2 seconds)
    setTimeout(() => {
        scanningLine.classList.remove('animate');
        btnRunScan.disabled = false;
        btnCancelImage.disabled = false;
        
        let isAsli = true;
        let confidence = 0.94;
        
        if (currentSampleType === 'asli') {
            isAsli = true;
            confidence = 0.95;
        } else if (currentSampleType === 'mesin') {
            isAsli = false;
            confidence = 0.88;
        } else {
            // Random prediction for custom file uploads
            isAsli = Math.random() > 0.45;
            confidence = parseFloat((Math.random() * (0.97 - 0.80) + 0.80).toFixed(2));
        }
        
        displayScanResult(isAsli, confidence);
    }, 2200);
}

function displayScanResult(isAsli, confidence) {
    // Hide placeholder
    resultPlaceholder.style.display = 'none';
    
    // Apply styling themes
    resultPane.className = 'glass-card result-card ' + (isAsli ? 'asli-theme' : 'mesin-theme');
    resultVerdict.innerText = isAsli ? "Sulam Asli (Tangan)" : "Bordir Mesin";
    
    // Set circle offset based on confidence percentage
    const dashArrayVal = Math.round(confidence * 100);
    confidenceCircle.setAttribute('stroke-dasharray', `${dashArrayVal}, 100`);
    confidenceText.innerText = `${dashArrayVal}%`;
    
    // Explainable AI Features
    characteristicsList.innerHTML = '';
    
    if (isAsli) {
        // Correct handmade traits
        const traits = [
            "Simpul Kapalo Samek (bulat padat menumpuk)",
            "Kerapatan simpul dinamis (organik khas tangan)",
            "Ketegangan benang emas bervariasi (bertekstur 3D)"
        ];
        traits.forEach(trait => {
            characteristicsList.innerHTML += `<li class="trait-item success"><i class="fa-solid fa-circle-check"></i> ${trait}</li>`;
        });
        
        // Recommend a real motif
        recommendedMotifId = Math.random() > 0.5 ? 1 : 2; // Rabuang or Paku
    } else {
        // Machine traits
        const traits = [
            "Pola tusukan simetris matematis sempurna",
            "Jarak & ketebalan benang seragam secara presisi",
            "Ketiadaan simpul bertumpuk manual (pipih/rata)"
        ];
        traits.forEach(trait => {
            characteristicsList.innerHTML += `<li class="trait-item danger"><i class="fa-solid fa-circle-xmark"></i> ${trait}</li>`;
        });
        
        recommendedMotifId = 3; // Sajamba Makan
    }
    
    // Update recommendation section
    const motif = MOTIFS_DATA.find(m => m.id === recommendedMotifId);
    if (motif) {
        recMotifName.innerText = motif.nama;
        recMotifDesc.innerText = motif.deskripsi.substring(0, 100) + "...";
    }
    
    resultDisplay.style.display = 'block';
    
    // Save to LocalStorage Scan History
    saveScanToHistory({
        id: Date.now(),
        image: currentUploadedImage,
        result: isAsli ? "Asli" : "Mesin",
        confidence: parseFloat(confidence),
        date: new Date().toISOString()
    });
}

// LOCALSTORAGE SCAN HISTORY
function saveScanToHistory(record) {
    let history = JSON.parse(localStorage.getItem('samek_scan_history') || '[]');
    history.unshift(record); // Prepend to show newest first
    localStorage.setItem('samek_scan_history', JSON.stringify(history));
    loadHistoryFromStorage();
    updateSidebarBadges();
}

function loadHistoryFromStorage() {
    let history = JSON.parse(localStorage.getItem('samek_scan_history') || '[]');
    
    historyCount.innerText = history.length;
    
    if (history.length === 0) {
        historyEmpty.style.display = 'block';
        historyList.style.display = 'none';
    } else {
        historyEmpty.style.display = 'none';
        historyList.style.display = 'flex';
        
        historyList.innerHTML = ''; // Clear prior entries
        
        history.forEach(item => {
            const dateObj = new Date(item.date);
            const formattedDate = dateObj.toLocaleDateString('id-ID', {
                year: 'numeric', month: 'short', day: 'numeric',
                hour: '2-digit', minute: '2-digit'
            });
            
            const isAsli = item.result === 'Asli';
            const badgeClass = isAsli ? 'asli-badge' : 'mesin-badge';
            const verdictLabel = isAsli ? 'Sulam Asli' : 'Bordir Mesin';
            
            let imgSource = item.image;
            if (item.image === 'sample_asli_texture') {
                imgSource = 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><rect width="100" height="100" fill="%235d0f17"/><circle cx="30" cy="30" r="10" fill="%23cfa830"/><circle cx="70" cy="60" r="12" fill="%23cfa830"/><path d="M 30 30 Q 50 45 70 60" stroke="%23cfa830" stroke-width="3" fill="none"/></svg>';
            } else if (item.image === 'sample_mesin_texture') {
                imgSource = 'data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><rect width="100" height="100" fill="%235d0f17"/><path d="M 0 20 L 100 20 M 0 50 L 100 50 M 0 80 L 100 80" stroke="%23cfa830" stroke-width="3"/><path d="M 20 0 L 20 100 M 50 0 L 50 100 M 80 0 L 80 100" stroke="%23cfa830" stroke-width="1.5" stroke-opacity="0.5"/></svg>';
            }
            
            const historyItemHTML = `
                <div class="history-item">
                    <div class="history-img-thumb">
                        <img src="${imgSource}" alt="Scan Thumbnail">
                    </div>
                    <div class="history-details">
                        <div class="history-meta">
                            <span class="verdict-badge ${badgeClass}">${verdictLabel}</span>
                            <span class="date-text"><i class="fa-regular fa-calendar"></i> ${formattedDate}</span>
                        </div>
                        <div class="history-metrics">
                            <span class="history-confidence">${Math.round(item.confidence * 100)}%</span>
                            <span class="history-conf-lbl">Confidence</span>
                        </div>
                    </div>
                </div>
            `;
            
            historyList.innerHTML += historyItemHTML;
        });
    }
}

// Clear History Button Action
btnClearHistory.addEventListener('click', () => {
    if (confirm('Apakah Anda yakin ingin menghapus seluruh riwayat pemindaian?')) {
        localStorage.removeItem('samek_scan_history');
        loadHistoryFromStorage();
        updateSidebarBadges();
    }
});

// Update badge count numbers in navigation bar
function updateSidebarBadges() {
    let history = JSON.parse(localStorage.getItem('samek_scan_history') || '[]');
    badgeHistory.innerText = history.length;
    badgeHistory.style.display = history.length > 0 ? 'inline-block' : 'none';
    
    badgeMotifs.innerText = MOTIFS_DATA.length;
    badgeArtisans.innerText = ARTISANS_DATA.length;
}

// DATABASE VIEW RENDERING
function initDatabaseViews() {
    // Populate Motifs Grid
    motifsGrid.innerHTML = '';
    MOTIFS_DATA.forEach(motif => {
        const cardHTML = `
            <div class="glass-card motif-card" data-motif-id="${motif.id}">
                <div class="motif-image-container" style="background: ${motif.themeColor}">
                    <span class="motif-initials">${motif.initials}</span>
                </div>
                <div class="motif-card-info">
                    <h3>${motif.nama}</h3>
                    <p>${motif.deskripsi.substring(0, 80)}...</p>
                </div>
            </div>
        `;
        motifsGrid.innerHTML += cardHTML;
    });

    // Populate Artisans List
    artisansList.innerHTML = '';
    ARTISANS_DATA.forEach(artisan => {
        const cardHTML = `
            <div class="glass-card artisan-card">
                <div class="artisan-avatar">
                    <i class="fa-solid fa-house-chimney-window"></i>
                </div>
                <div class="artisan-info">
                    <h3>${artisan.nama}</h3>
                    <div class="artisan-meta">
                        <span><i class="fa-solid fa-location-dot"></i> ${artisan.lokasi}</span>
                        <span><i class="fa-solid fa-phone"></i> ${artisan.kontak}</span>
                    </div>
                    <p class="artisan-bio">${artisan.deskripsi}</p>
                </div>
            </div>
        `;
        artisansList.innerHTML += cardHTML;
    });

    // Motif Details Modal triggers
    document.querySelectorAll('.motif-card').forEach(card => {
        card.addEventListener('click', () => {
            const id = parseInt(card.getAttribute('data-motif-id'));
            const motif = MOTIFS_DATA.find(m => m.id === id);
            openMotifDetailsModal(motif);
        });
    });

    closeMotifModal.addEventListener('click', () => {
        motifModal.style.display = 'none';
    });

    window.addEventListener('click', (e) => {
        if (e.target === motifModal) {
            motifModal.style.display = 'none';
        }
    });
}

function openMotifDetailsModal(motif) {
    motifModalBody.innerHTML = `
        <div class="modal-banner" style="background: ${motif.themeColor}">
            <span class="motif-initials" style="font-size: 4rem;">${motif.initials}</span>
        </div>
        <h2 class="modal-title">${motif.nama}</h2>
        <div class="modal-section">
            <h4>Tentang Motif</h4>
            <p>${motif.deskripsi}</p>
        </div>
        <div class="modal-section">
            <h4>Filosofi & Makna Budaya</h4>
            <p><em>"${motif.filosofi}"</em></p>
        </div>
    `;
    motifModal.style.display = 'flex';
}
