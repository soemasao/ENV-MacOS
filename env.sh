#!/bin/bash

# ==============================================================================
# COLOR DEFINITIONS (ANSI Escape Codes)
# ==============================================================================
BOLD='\033[1m'
CYAN='\033[1;36m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
BLUE='\033[1;34m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color / Reset

# Helper function untuk status checklist
print_status() {
    local label="$1"
    local command="$2"
    printf "  ${GRAY}%-13s:${NC} " "$label"
    eval "$command"
}

clear

echo -e "${CYAN}====================================================================${NC}"
echo -e "${CYAN}                DEV ENVIRONMENT DIAGNOSTIC ( MAC )                  ${NC}"
echo -e "${CYAN}====================================================================${NC}"

# ------------------------------------------------------------------------------
# 1. SYSTEM TOOLS & CORE DEPENDENCIES
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 1. SYSTEM TOOLS & INTEGRITY ]${NC}"

print_status "Homebrew" "brew --version 2>/dev/null | head -n1 || echo -e '${RED}Not Installed${NC}'"
print_status "Git" "git --version 2>/dev/null || echo -e '${RED}Not Installed${NC}'"
print_status "CL Tools" "(xcode-select -p >/dev/null 2>&1 && echo -e '${GREEN}Installed (Xcode CLI Tools)${NC}') || echo -e '${RED}Not Installed${NC}'"

# ------------------------------------------------------------------------------
# 2. PYENV CONFIGURATION
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 2. PYENV & SHELL INTEGRATION ]${NC}"

print_status "Pyenv Ver" "pyenv --version 2>/dev/null || echo -e '${RED}Not Installed${NC}'"
print_status "Pyenv Path" "command -v pyenv || echo -e '${RED}Not Found${NC}'"
print_status "PATH Check" "(echo \$PATH | grep -q 'pyenv' && echo -e '${GREEN}✅ Pyenv terhubung ke \$PATH${NC}') || echo -e '${RED}⚠️  Pyenv belum masuk ke \$PATH${NC}'"

echo -e "\n  ${GRAY}Daftar Versi Python Terinstall (Pyenv):${NC}"
if command -v pyenv >/dev/null 2>&1; then
    pyenv versions | sed 's/^/    /'
else
    echo -e "    ${RED}Pyenv tidak aktif${NC}"
fi

# ------------------------------------------------------------------------------
# 3. PYTHON & PIP ACTIVE ENVIRONMENT
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 3. PYTHON & PIP ENVIRONMENT (ACTIVE) ]${NC}"

print_status "Python" "python --version 2>/dev/null || echo -e '${RED}Command not found${NC}'"
print_status "Location" "which python 2>/dev/null || echo -e '${RED}Not Found${NC}'"
print_status "Pip" "pip --version 2>/dev/null | cut -d' ' -f1,2 || echo -e '${RED}Not Found${NC}'"
print_status "Pip Path" "which pip 2>/dev/null || echo -e '${RED}Not Found${NC}'"

# ------------------------------------------------------------------------------
# 4. MODULES & EXTENSION VERIFICATION
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 4. MODUL KRUSIAL & C-EXTENSION CHECK ]${NC}"

# Cek venv
printf "  ${GRAY}%-13s:${NC} " "Virtualenv"
python -c "import venv" 2>/dev/null \
    && echo -e "${GREEN}✅ Modul 'venv' Siap digunakan${NC}" \
    || echo -e "${RED}❌ Modul 'venv' Gagal/Tidak ditemukan${NC}"

# Cek modul krusial
printf "  ${GRAY}%-13s:${NC} " "Core Modules"
python -c "
import sqlite3, ssl, zlib, ctypes, readline
print('${GREEN}✅ SSL, SQLite, Zlib, Ctypes, Readline OK${NC}')
" 2>/dev/null || echo -e "${RED}❌ Salah satu modul krusial gagal di-load${NC}"

echo -e "\n${CYAN}====================================================================${NC}"
echo -e "${GREEN}                       DIAGNOSTIC COMPLETE                          ${NC}"
echo -e "${CYAN}====================================================================${NC}\n"