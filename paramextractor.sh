#!/bin/bash

# =========================================================
# Param Extractor v1.0
# Intelligent URL Parameter Classification Tool
# =========================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

banner() {
    echo -e "${CYAN}"
    echo "██████╗  █████╗ ██████╗  █████╗ ███╗   ███╗"
    echo "██╔══██╗██╔══██╗██╔══██╗██╔══██╗████╗ ████║"
    echo "██████╔╝███████║██████╔╝███████║██╔████╔██║"
    echo "██╔═══╝ ██╔══██║██╔══██╗██╔══██║██║╚██╔╝██║"
    echo "██║     ██║  ██║██║  ██║██║  ██║██║ ╚═╝ ██║"
    echo "╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝     ╚═╝"
    echo -e "${NC}"
    echo -e "${YELLOW}            Param Extractor v1.0${NC}"
    echo -e "${BLUE} Intelligent URL Parameter Classification Tool${NC}"
    echo -e "${BLUE}      Developed By Cipher17${NC}"
    echo "------------------------------------------------------------"
}

usage() {
    echo "Usage: ./paramextractor.sh <url_file>"
    echo
    echo "Options:"
    echo "  -h        Show help"
    echo "  -v        Show version"
    exit 0
}

version() {
    echo "Param Extractor v1.0"
    exit 0
}

if [[ $1 == "-h" ]]; then
    usage
fi

if [[ $1 == "-v" ]]; then
    version
fi

if [ $# -eq 0 ]; then
    echo -e "${RED}[-] No input file supplied.${NC}"
    usage
fi

INPUT=$1
OUTPUT="output"

if [ ! -f "$INPUT" ]; then
    echo -e "${RED}[-] Input file '$INPUT' not found.${NC}"
    exit 1
fi

banner

echo -e "${GREEN}[+] Input File : $INPUT${NC}"
echo -e "${GREEN}[+] Output Dir : $OUTPUT${NC}"
echo -e "${GREEN}[+] Scanning...${NC}"
echo

START=$(date +%s)

mkdir -p "$OUTPUT"

grep -E "\\?.+=" "$INPUT" | sort -u > "$OUTPUT/urls_with_params.txt"

grep -iE "(\\?|&)(url|redirect|redirect_uri|callback_url|redirect_url|input_uri|return|goto|input_url|redir|returnurl|dest|destination|continue|target|out|view|to|link)=" "$INPUT" | sort -u > "$OUTPUT/possible_redirect_ssrf.txt"

grep -iE "(\\?|&)(file|path|page|doc|folder|load|include|inc|template|filename|filepath|download)=" "$INPUT" | sort -u > "$OUTPUT/possible_lfi.txt"

grep -iE "(\\?|&)(id|uid|userid|user_id|UUID|pid|cid|cat|category|item|product|invoice|order|search|query|sort|filter|lang)=" "$INPUT" | sort -u > "$OUTPUT/possible_sqli.txt"

grep -iE "admin|administrator|dashboard|controlpanel|debugcpanel|manage|console|portal" "$INPUT" | sort -u > "$OUTPUT/admin_panels.txt"

grep -iE "/api/|/v1/|/v2/|/v3/|graphql|swagger|openapi" "$INPUT" | sort -u > "$OUTPUT/api_endpoints.txt"

grep -iE "upload|download|import|export|attach" "$INPUT" | sort -u > "$OUTPUT/upload_download.txt"

grep -iE "login|signin|signup|logout|forgot|reset|oauth|token|jwt|auth" "$INPUT" | sort -u > "$OUTPUT/auth_endpoints.txt"

grep -iE "\\.(env|git|bak|backup|old|sql|zip|tar|tar\\.gz|log|swp|config|cfg|ini|yml|yaml|json|xml|xlsx|xls|csv|pdf|docx|doc|sql|sqlite|db|bak|zip|tar|gz|7z|key|pem|ppk|ovpn|rdp|p12|pfx)(\\?|$)" "$INPUT" | sort -u > "$OUTPUT/possible_sensitive_files.txt"

grep -iE "debug|test|staging|dev|sandbox|internal|beta|qa\\." "$INPUT" | sort -u > "$OUTPUT/debug_staging.txt"

grep -iE "\\.js(\\?|$)" "$INPUT" | sort -u > "$OUTPUT/js_files.txt"

grep -iE "(\\?|&)(id|user_id|uid|userid|account|acct|account_id|profile|profile_id|order|order_id|invoice|invoice_id|ticket|ticket_id|doc|doc_id|file_id|customer|customer_id|member|member_id|ref|reference)=" "$INPUT" | sort -u > "$OUTPUT/possible_idor.txt"

TOTAL=$(wc -l < "$INPUT")
PARAMS=$(wc -l < "$OUTPUT/urls_with_params.txt")
SQLI=$(wc -l < "$OUTPUT/possible_sqli.txt")
LFI=$(wc -l < "$OUTPUT/possible_lfi.txt")
REDIR=$(wc -l < "$OUTPUT/possible_redirect_ssrf.txt")
IDOR=$(wc -l < "$OUTPUT/possible_idor.txt")
ADMIN=$(wc -l < "$OUTPUT/admin_panels.txt")
API=$(wc -l < "$OUTPUT/api_endpoints.txt")
AUTH=$(wc -l < "$OUTPUT/auth_endpoints.txt")
SENSITIVE=$(wc -l < "$OUTPUT/sensitive_files.txt")

cat > "$OUTPUT/summary.txt" <<EOF
========================================
        Param Extractor Report
========================================
Input File              : $INPUT
Total URLs              : $TOTAL
URLs with Parameters    : $PARAMS
Possible SQLi           : $SQLI
Possible LFI            : $LFI
Possible Redirect/SSRF  : $REDIR
Possible IDOR           : $IDOR
Admin Panels            : $ADMIN
API Endpoints           : $API
Authentication URLs     : $AUTH
Sensitive Files         : $SENSITIVE
Generated On            : $(date)
========================================
EOF

echo -e "${GREEN}[✓] URLs with Parameters .......... $PARAMS${NC}"
echo -e "${GREEN}[✓] Possible SQLi ................. $SQLI${NC}"
echo -e "${GREEN}[✓] Possible LFI .................. $LFI${NC}"
echo -e "${GREEN}[✓] Possible Redirect/SSRF ........ $REDIR${NC}"
echo -e "${GREEN}[✓] Possible IDOR ................. $IDOR${NC}"
echo -e "${GREEN}[✓] Authentication URLs ........... $AUTH${NC}"
echo -e "${GREEN}[✓] API Endpoints ................. $API${NC}"
echo -e "${GREEN}[✓] Admin Panels .................. $ADMIN${NC}"
echo -e "${GREEN}[✓] Sensitive Files ............... $SENSITIVE${NC}"

END=$(date +%s)
RUNTIME=$((END - START))

echo
echo -e "${YELLOW}[+] Summary report saved to: $OUTPUT/summary.txt${NC}"
echo -e "${YELLOW}[+] Scan completed in ${RUNTIME} seconds.${NC}"
