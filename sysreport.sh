#!/bin/bash
# Tac gia: Ngoc
# MSSV: 2400625
# Mo ta: Cong cu thu thap thong tin he thong Linux va xuat bao cao

if [ $# -ne 1 ]; then
    echo "Usage: ./sysreport.sh <output_file>"
    exit 1
fi

OUTPUT_FILE="$1"

generate_report() {
    echo "=========================================="
    echo "BAO CAO HE THONG LINUX"
    echo "Thoi diem tao: $(date)"
    echo "Ten may (Hostname): $(hostname)"
    echo "Phien ban Kernel: $(uname -r)"
    echo "=========================================="
    
    local sections=("RAM" "DISK" "PROCESSES" "USERS")
    for sec in "${sections[@]}"; do
        echo ""
        case $sec in
            "RAM")
                echo "--- DUNG LUONG RAM ---"
                free -h
                ;;
            "DISK")
                echo "--- DUNG LUONG O DIA (/) ---"
                df -h /
                ;;
            "PROCESSES")
                echo "--- TIEN TRINH DANG CHAY ---"
                echo "Tong so tien trinh: $(ps -e --no-headers | wc -l)"
                echo "Top 5 tien trinh chiem nhieu RAM nhat:"
                ps aux --sort=-%mem | head -n 6
                ;;
            "USERS")
                echo "--- NGUOI DUNG CO UID >= 1000 ---"
                awk -F: '$3 >= 1000 {print $1 " (UID: " $3 ")"}' /etc/passwd
                ;;
        esac
    done
}

# Ghi bao cao ra tep
generate_report > "$OUTPUT_FILE"

# Kiem tra dung luong o dia /
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -gt 80 ]; then
    echo "CẢNH BÁO: Ổ đĩa sắp đầy (${DISK_USAGE}%)"
else
    echo "Ổ đĩa ổn định (${DISK_USAGE}%)"
fi

echo "--- THONG TIN MANG ---"
ip -br addr
ss -tuln
uptime -p
