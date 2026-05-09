#!/usr/bin/env bash

# Simple error function
error() {
    echo "Error: $1"
    exit 1
}

# Check and install John the Ripper if missing
if ! command -v john &> /dev/null; then
    echo "[*] John the Ripper not found. Installing..."
    sudo apt update && sudo apt install john -y || error "Failed to install john"
fi

# Check zip2john
if ! command -v zip2john &> /dev/null; then
    error "zip2john is not installed! Install john package properly."
fi

# Ask for ZIP file
echo -n "Enter ZIP file path: "
read zipfile

# Check file exists
if [ ! -f "$zipfile" ]; then
    error "File not found!"
fi

# Ask for attack type
echo "Choose attack type:"
echo "1 = Simple (slow but works without extra files)"
echo "2 = Advanced (needs rockyou.txt wordlist)"
echo -n "Your choice (1 or 2): "
read choice

if [ "$choice" != "1" ] && [ "$choice" != "2" ]; then
    error "Please choose 1 or 2 only!"
fi

# Create hash file
hashfile="$zipfile.hash"
echo "[*] Extracting hash from ZIP..."
zip2john "$zipfile" > "$hashfile"

# Simple attack
if [ "$choice" = "1" ]; then
    echo "[*] Starting simple password cracking..."
    john "$hashfile"

# Advanced attack
else
    echo "[*] Checking rockyou.txt..."

    # Check local + system paths
    if [ -f "rockyou.txt" ]; then
        wordlist="rockyou.txt"

    elif [ -f "/usr/share/wordlists/rockyou.txt" ]; then
        wordlist="/usr/share/wordlists/rockyou.txt"

    else
        echo "[!] rockyou.txt not found, downloading..."
        
        wget -O rockyou.txt https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt \
        || error "Failed to download rockyou.txt"

        wordlist="rockyou.txt"
    fi

    echo "[*] Starting advanced password cracking..."
    john --wordlist="$wordlist" --rules "$hashfile"
fi

# Show results
echo ""
echo "[*] Results:"
john --show "$hashfile"
