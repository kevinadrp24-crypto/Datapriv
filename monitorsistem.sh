#!/bin/bash
# ========================================================================
# SKRIP PEMANTAU CPU + GUI TIMER NOTIFIKASI - PRAKTIKUM SO (TOPIK 6)
# ========================================================================

# Masukkan batas waktu awal melalui pop-up input (dalam hitungan detik)
DURATION=$(zenity --entry --title="Set Batas Waktu" --text="Masukkan batas waktu berjalan program (detik):" --entry-text="30")

# Pengaman: Jika user menekan tombol 'Cancel' di awal, batalkan program
if [ -z "$DURATION" ]; then 
    exit 0
fi

# Menghitung target waktu selesai (Waktu Sekarang + Durasi)
START_TIME=$(date +%s)
END_TIME=$((START_TIME + DURATION))
THRESHOLD=80

while true; do
    CURRENT_TIME=$(date +%s)

    # KONDISI 1: Jika waktu berjalan sudah mencapai batas target
    if [ "$CURRENT_TIME" -ge "$END_TIME" ]; then
        
        # Pemicu Suara Notifikasi (Frekuensi 1000Hz selama 1 detik)
        (speaker-test -t sine -f 1000 -l 1 &> /dev/null) &
        
        # Pop-up Pilihan (Yes = Tambah Waktu, No = Hentikan)
        zenity --question \
            --title="Peringatan: Batas Waktu Tercapai!" \
            --text="Waktu berjalan ($DURATION detik) telah habis.\n\nApakah Anda ingin menambah batas waktu?" \
            --ok-label="Tambah Waktu" \
            --cancel-label="Hentikan Program"
        
        PILIHAN=$?

        if [ $PILIHAN -eq 0 ]; then
            # Jika memilih "Tambah Waktu"
            TAMBAHAN=$(zenity --entry --title="Tambah Waktu" --text="Masukkan tambahan waktu baru (detik):" --entry-text="30")
            
            if [ -z "$TAMBAHAN" ] || [ "$TAMBAHAN" -eq 0 2>/dev/null ]; then
                zenity --info --text="Input tidak valid. Program terpaksa dihentikan."
                exit 0
            fi
            
            # Reset ulang timer dengan durasi baru
            DURATION=$TAMBAHAN
            START_TIME=$(date +%s)
            END_TIME=$((START_TIME + DURATION))
            echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') - Waktu diperpanjang $DURATION detik."
        else
            # Jika memilih "Hentikan Program"
            zenity --info --text="Program dihentikan oleh pengguna. Sampai jumpa!"
            exit 0
        fi
    fi

    # KONDISI 2: Logika Pemantauan CPU Utama
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
    CPU_INT=${CPU_USAGE%.*}

    if [ "$CPU_INT" -gt "$THRESHOLD" ]; then
        echo "[WARN] $(date '+%Y-%m-%d %H:%M:%S') - CPU Kritis! Penggunaan: $CPU_USAGE%"
    else
        echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') - Sistem Normal. CPU: $CPU_USAGE%"
    fi

    sleep 5
done
