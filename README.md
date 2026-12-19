# Proyek Kelompok 2: Manajemen Proses dan Monitoring Kinerja Sistem Linux

Repositori/folder ini berisi dokumentasi lengkap praktikum mata kuliah **Sistem Operasi Linux** yang membahas mulai dari persiapan lingkungan, instalasi paket, manajemen proses (hierarki, *thread*, sinyal `kill`, penjadwalan prioritas `nice`/`renice`), pengujian beban (`stress`), hingga pembuatan skrip otomatisasi monitoring kinerja sistem (`monitor_proses.sh`) pada **Debian 13 (Trixie)**.

## 👥 Identitas Kelompok
* **Kelompok:** Kelompok 2
* **Mata Kuliah:** Sistem Operasi (FE305 / TIF502) — Teknik Informatika (Semester 5)
* **Dosen Pengampu:** Donny Maulana, S.Kom., M.M.S.I.
* **Tahun Akademik:** 2026/2027

### Anggota Kelompok
1. M. Hafizh Alfauzi — 312410501 (Koordinator & Pendahuluan)
2. Dira Rohmaeni — 312410465 (Landasan Teori & Perancangan)
3. Leni — 312410442 (Implementasi & Script Bash)


---

## 🖥️ Lingkungan & Spesifikasi VM
* **Hypervisor:** Oracle VM VirtualBox
* **Nama VM / Hostname:** `kelompok2-proses`
* **Sistem Operasi:** Debian 13 (Trixie) Linux
* **Spesifikasi:** 2 vCPU, 2048 MB RAM, Swap ±1.1 GB
* **Utilitas yang Digunakan:** `ps`, `pstree`, `top`, `htop`, `free`, `uptime`, `pgrep`, `kill`, `nice`, `renice`, `stress`, `nano`, dan `bash`

---

## 📁 Struktur Berkas Pengumpulan
```text
Kelompok2_ManajemenProses/
├── Laporan_Kelompok2.pdf       # Laporan lengkap praktikum (Bab 1–7) beserta 15 screenshot
├── monitor_proses.sh           # Skrip Bash otomatisasi monitoring kinerja sistem
├── hasil_monitoring.log        # File log hasil eksekusi skrip monitor_proses.sh
├── README.md                   # Dokumentasi & panduan lengkap dari awal sampai akhir (file ini)
└── screenshot/                 # Kumpulan 15 tangkapan layar bukti pengujian (Skenario 1–4)
    ├── Melihat 10 proses dengan konsumsi CPU & RAM tertinggi.png
    ├── ps -eLf.png
    ├── pstree.png
    ├── Cek kondisi awal (sebelum diberi beban) di Tab 1.png
    ├── htop awal.png
    ├── htop stress.png
    ├── uptime.png
    ├── Muncul dua nomor PID beserta nama perintah yes.png
    ├── mati.png
    ├── cpu.png
    ├── y.png
    ├── ini.png
    ├── -15.png
    ├── monitoring.png
    └── hasil_monitor.png
```

---

## ⚙️ Tahap 0: Persiapan & Instalasi Paket
Masuk sebagai administrator (`root`) di terminal VM Debian dan pastikan seluruh paket pengujian tersedia:

```bash
sudo su -
apt update && apt install -y htop stress psmisc
```

---

## 🧪 Panduan Lengkap Skenario Praktikum (Awal hingga Akhir)

### Skenario 1: Analisis Proses, Thread, dan Hierarki
Melihat 10 proses dengan konsumsi CPU & RAM tertinggi, rincian *thread* (`LWP`/`NLWP`), serta pohon hierarki proses induk-anak (`systemd` sebagai PID 1):

```bash
# 1. Melihat 10 proses pemakan CPU & RAM tertinggi
ps aux --sort=-%cpu | head -n 11

# 2. Melihat daftar proses beserta thread (LWP & NLWP)
ps -eLf | head -n 15

# 3. Melihat pohon hierarki proses lengkap dengan PID
pstree -p | head -n 20
```
* **Bukti Screenshot:** `Melihat 10 proses dengan konsumsi CPU & RAM tertinggi.png`, `ps -eLf.png`, `pstree.png`.

---

### Skenario 2: Monitoring Kinerja & Pengujian Beban (`stress`)
Membandingkan kondisi sistem saat *idle* (normal) dan saat diberi beban kerja CPU & memori:

```bash
# 1. Cek kondisi awal (sebelum diberi beban)
free -h
uptime
htop

# 2. Jalankan simulasi beban di latar belakang (2 core CPU + 256MB RAM selama 120 detik)
stress --cpu 2 --vm 1 --vm-bytes 256M --timeout 120s &

# 3. Pantau lonjakan beban CPU dan load average
htop
uptime
```
* **Hasil Pengamatan:** Saat beban aktif, kedua core CPU di `htop` melonjak hingga **100.0%** dan nilai *load average* pada `uptime` naik dari `0.06, 0.56, 0.39` menjadi `3.86, 1.41, 0.69`.
* **Bukti Screenshot:** `Cek kondisi awal (sebelum diberi beban) di Tab 1.png`, `htop awal.png`, `htop stress.png`, `uptime.png`.

---

### Skenario 3: Manajemen Proses & Sinyal Terminasi (`kill`)
Menjalankan proses *background*, mencari PID-nya dengan `pgrep`, dan menghentikannya menggunakan sinyal `SIGTERM` (`-15`) serta `SIGKILL` (`-9`):

```bash
# 1. Jalankan 2 proses latar belakang
yes > /dev/null &
yes > /dev/null &

# 2. Cari PID kedua proses yes
pgrep -a yes

# 3. Hentikan proses pertama secara halus (SIGTERM / -15) dan proses kedua secara paksa (SIGKILL / -9)
kill -15 <PID_1>   # Contoh pada pengujian: kill -15 2627 (Terminated)
kill -9 <PID_2>    # Contoh pada pengujian: kill -9 2632 (Killed)

# 4. Pastikan tidak ada lagi proses yes yang berjalan
pgrep -a yes
```
* **Bukti Screenshot:** `Muncul dua nomor PID beserta nama perintah yes.png`, `mati.png`.

---

### Skenario 4: Pengaturan Prioritas Proses (`nice` & `renice`)
Membuktikan pengaruh nilai *niceness* (`-20` prioritas tertinggi hingga `19` prioritas terendah) terhadap jatah waktu CPU:

```bash
# 1. Jalankan beban dengan prioritas rendah (NI = 19)
nice -n 19 stress --cpu 2 --timeout 300s &

# 2. Jalankan beban pembanding dengan prioritas normal (NI = 0)
nice -n 0 stress --cpu 2 --timeout 300s &

# 3. Pantau perbandingan jatah CPU di terminal lain
top

# 4. Ubah prioritas salah satu proses NI 19 menjadi prioritas tinggi (NI = -15)
renice -n -15 -p <PID_TARGET>   # Contoh pada pengujian: PID 2719 naik ke 71.6% CPU

# 5. Bersihkan seluruh proses stress setelah pengujian selesai
killall stress
```
* **Bukti Screenshot:** `cpu.png`, `y.png`, `ini.png`, `-15.png`.

---

## 🤖 Tahap Akhir: Skrip Otomatisasi Monitoring (`monitor_proses.sh`)

### 1. Membuat File Skrip
Buat file `monitor_proses.sh` menggunakan editor `nano` (di VM Linux) atau **VS Code** (di Windows):

```bash
nano monitor_proses.sh
```

Isi dengan kode berikut:

```bash
#!/bin/bash
LOG="hasil_monitoring.log"
echo "=== MONITORING $(date) ===" | tee -a $LOG
echo "[1] Uptime & Load Average:" | tee -a $LOG
uptime | tee -a $LOG
echo "[2] Memori (RAM & Swap)" | tee -a $LOG
free -h | tee -a $LOG
echo "[3] 5 Proses CPU Tertinggi:" | tee -a $LOG
ps aux --sort=-%cpu | head -n 6 | tee -a $LOG
```

### 2. Memberi Izin & Menjalankan Skrip
```bash
chmod +x monitor_proses.sh
./monitor_proses.sh
```

### 3. Verifikasi File Log (`hasil_monitoring.log`)
```bash
ls -la
cat hasil_monitoring.log
```
Contoh isi log yang berhasil tercatat:
```text
=== MONITORING Fri Dec 18 01:57:35 AM EST 2026 ===
[1] Uptime & Load Average:
 01:57:35 up 43 min,  2 users,  load average: 0.25, 0.81, 1.76
[2] Memori (RAM & Swap)
               total        used        free      shared  buff/cache   available
Mem:           1.9Gi       1.0Gi       333Mi       9.1Mi       800Mi       963Mi
Swap:          1.1Gi          0B       1.1Gi
[3] 5 Proses CPU Tertinggi:
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root        2817  700  0.2   9504  4388 pts/1    R+   01:57   0:00 ps aux --sort=-%cpu
root        2803 19.0  0.1   7012  3312 pts/1    S+   01:57   0:00 /bin/bash ./monitor_proses.sh
leni        1627  3.8 14.5 3872952 293196 ?      Ssl  01:15   1:38 /usr/bin/gnome-shell
leni        2394  0.6  2.4 548336 50436 ?        Ssl  01:15   0:17 /usr/libexec/gnome-terminal-server
leni        1737  0.3  7.6 1005828 155004 ?      Sl   01:15   0:09 /usr/bin/gnome-software --gapplication-service
```
* **Bukti Screenshot:** `monitoring.png`, `hasil_monitor.png`.

---
