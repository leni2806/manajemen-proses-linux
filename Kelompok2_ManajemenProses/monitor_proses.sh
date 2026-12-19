#!/bin/bash
LOG="hasil_monitoring.log"
echo "=== MONITORING $(date) ===" | tee -a $LOG
echo "[1] Uptime & Load Average:" | tee -a $LOG
uptime | tee -a $LOG
echo "[2] Memori (RAM & Swap)" | tee -a $LOG
free -h | tee -a $LOG
echo "[3] 5 Proses CPU Tertinggi:" | tee -a $LOG
ps aux --sort=-%cpu | head -n 6 | tee -a $LOG