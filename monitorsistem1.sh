#!/bin/bash
# ========================================================================
# SKRIP PEMANTAU CPU + GUI TIMER NOTIFIKASI - PRAKTIKUM SO (TOPIK 6)
# ========================================================================

# 1. Masukkan batas waktu awal melalui pop-up input (dalam hitungan detik)
DURATION=$(zenity --entry --title="Set Batas Waktu" --text="Masukkan batas waktu berjalan program (detik):" --entry-text="30")

# Pengaman: Jika user menekan tombol 'Cancel' atau menyilangkan window di awal, hentikan skrip
if [ -z "$DURATION" ]; then
    echo "[INFO] Program dibatalkan oleh pengguna sebelum dimulai."
    exit 0
fi

# Menghitung target waktu selesai awal (Waktu Sekarang + Durasi dalam format epoch)
START_TIME=$(date +%s)
END_TIME=$((START_TIME + DURATION))
THRESHOLD=80

echo "[INFO] Skrip dimulai. Memantau CPU dengan batas waktu awal $DURATION detik..."

while true; do
    CURRENT_TIME=$(date +%s)

    # KONDISI 1: Jika waktu berjalan sudah mencapai atau melewati batas target
    if [ "$CURRENT_TIME" -ge "$END_TIME" ]; then
        
        # Pemicu Suara Notifikasi Beep (Frekuensi 1000Hz selama 1 detik)
        (speaker-test -t sine -f 1000 -l 1 &> /dev/null) &
        
        # Pop-up Pilihan Interaktif (Yes = Tambah Waktu, No = Hentikan)
        zenity --question \
            --title="Peringatan: Batas Waktu Tercapai!" \
            --text="Waktu berjalan ($DURATION detik) telah habis.\n\nApakah Anda ingin menambah batas waktu atau menghentikan program?" \
            --ok-label="Tambah Waktu" \
            --cancel-label="Hentikan Program"
        
        PILIHAN=$?

        if [ $PILIHAN -eq 0 ]; then
            # JIKA MEMILIH "TAMBAH WAKTU"
            TAMBAHAN=$(zenity --entry --title="Tambah Waktu" --text="Masukkan tambahan waktu baru (detik):" --entry-text="30")
            
            # Validasi input tambahan waktu (jika kosong atau di-cancel)
            if [ -z "$TAMBAHAN" ] || [ "$TAMBAHAN" -eq 0 2>/dev/null ]; then
                zenity --info --text="Input tidak valid atau dibatalkan. Program terpaksa dihentikan."
                echo "[INFO] Input perpanjangan waktu tidak valid. Skrip berhenti."
                exit 0
            fi
            
            # Reset ulang komponen timer dengan durasi baru yang dimasukkan
            DURATION=$TAMBAHAN
            START_TIME=$(date +%s)
            END_TIME=$((START_TIME + DURATION))
            echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') - Waktu diperpanjang $DURATION detik."
        else
            # JIKA MEMILIH "HENTIKAN PROGRAM"
            zenity --info --text="Program dihentikan oleh pengguna. Sampai jumpa!"
            echo "[INFO] Skrip dihentikan secara normal oleh pengguna melalui tombol GUI."
            exit 0
        fi
    fi

    # KONDISI 2: Logika Pemantauan CPU Utama
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
    CPU_INT=${CPU_USAGE%.*}

    # Deteksi apakah penggunaan CPU melebihi ambang batas (Threshold)
    if [ "$CPU_INT" -gt "$THRESHOLD" ]; then
        echo "[WARN] $(date '+%Y-%m-%d %H:%M:%S') - CPU Kritis! Penggunaan: $CPU_USAGE%"
    else
        echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') - Sistem Normal. CPU: $CPU_USAGE%"
    fi

    # Jeda waktu pengecekan ulang (setiap 5 detik)
    sleep 5
done