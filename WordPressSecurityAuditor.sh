#!/bin/bash
# WordPress Security Auditor
# Author: Erfan Nayeb Aghaei
# Usage: ./wp-audit.sh <url> <wpscan-api-token>

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

target=$1
token=$2

if [ -z "$target" ]; then
    echo "Usage: ./wp-audit.sh <url> <wpscan-api-token>"
    echo "Example: ./wp-audit.sh http://localhost:31337 YOUR_TOKEN"
    exit 1
fi

timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
output_dir="output_$timestamp"
mkdir -p "$output_dir"

echo "---------------- WORDPRESS INFO ----------------"

# WordPress version check
version=$(curl -s "$target" | grep -i "meta name=\"generator\"" | sed 's/.*content="//' | sed 's/".*//')
if [ -n "$version" ]; then
    echo -e "${YELLOW}[+] WordPress Version: $version${NC}"
else
    echo "[-] WordPress version not found"
fi

echo ""
echo "---------------- ENDPOINT SCAN ----------------"

endpoints=(
"/wp-admin/"
"/xmlrpc.php"
"/wp-login.php"
"/wp-content/"
"/wp-includes/"
"/?author=1"
)

for path in "${endpoints[@]}"; do
    url="$target$path"
    result=$(curl -s -o /dev/null -w "%{http_code}" "$url")

    if [ "$result" == "200" ] || [ "$result" == "403" ]; then
        echo -e "${RED}    [FOUND] $path (HTTP $result)${NC}"
    else
        echo -e "${GREEN}    [NOT FOUND] $path (HTTP $result)${NC}"
    fi
done

echo ""
echo "---------------- USER ENUMERATION ----------------"

# Extract username from author redirect
author_redirect=$(curl -s -I "$target/?author=1" | grep -i "location:" | awk '{print $2}' | tr -d '\r')
if [ -n "$author_redirect" ]; then
    username=$(echo "$author_redirect" | sed 's|.*/author/||' | tr -d '/')
    echo -e "${RED}[FOUND] Username: $username${NC}"
else
    echo "[-] No username found via author enumeration"
fi

echo ""
echo "---------------- XML-RPC CHECK ----------------"

# Check if XML-RPC is actually exploitable
xmlrpc=$(curl -s "$target/xmlrpc.php")
if echo "$xmlrpc" | grep -q "XML-RPC server accepts POST requests only"; then
    echo -e "${RED}[CRITICAL] XML-RPC is enabled and exploitable${NC}"
else
    echo "[-] XML-RPC not exploitable"
fi

echo ""
echo "---------------- WPSCAN FULL SCAN ----------------"

wpscan --url "$target" --enumerate u,p,t --api-token "$token" -o "$output_dir/wpscan.txt"

echo ""
echo "[+] Scan complete. WPScan results saved to $output_dir/wpscan.txt"