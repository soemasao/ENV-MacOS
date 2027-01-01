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

# Helper function for checklist status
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
# 1. SYSTEM TOOLS, HOMEBREW & INTEGRITY
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 1. SYSTEM TOOLS & HOMEBREW INTEGRITY ]${NC}"

print_status "Homebrew" "brew --version 2>/dev/null | head -n1 || echo -e '${RED}Not Installed${NC}'"
print_status "Git" "git --version 2>/dev/null || echo -e '${RED}Not Installed${NC}'"
print_status "CL Tools" "(xcode-select -p >/dev/null 2>&1 && echo -e '${GREEN}Installed (Xcode CLI Tools)${NC}') || echo -e '${RED}Not Installed${NC}'"

if command -v brew >/dev/null 2>&1; then
    printf "  ${GRAY}%-13s:${NC} " "Brew Doctor"
    brew_doc=$(brew doctor 2>&1)
    if echo "$brew_doc" | grep -q "Your system is ready to brew"; then
        echo -e "${GREEN}✅ Your system is ready to brew.${NC}"
    else
        echo -e "${YELLOW}⚠️  Warnings found (run 'brew doctor' to inspect)${NC}"
    fi

    echo -e "\n  ${GRAY}Homebrew Leaves (Top-level Packages):${NC}"
    leaves=$(brew leaves)
    if [ -n "$leaves" ]; then
        echo "$leaves" | tr '\n' ' ' | sed 's/^/    /;s/ $/\n/'
    else
        echo -e "    ${GRAY}(none)${NC}"
    fi

    echo -e "  ${GRAY}Homebrew Casks (GUI Applications):${NC}"
    casks=$(brew list --cask 2>/dev/null)
    if [ -n "$casks" ]; then
        echo "$casks" | tr '\n' ' ' | sed 's/^/    /;s/ $/\n/'
    else
        echo -e "    ${GRAY}(no casks installed)${NC}"
    fi
fi

# ------------------------------------------------------------------------------
# 2. PYENV CONFIGURATION
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 2. PYENV & SHELL INTEGRATION ]${NC}"

print_status "Pyenv Ver" "pyenv --version 2>/dev/null || echo -e '${RED}Not Installed${NC}'"
print_status "Pyenv Path" "command -v pyenv || echo -e '${RED}Not Found${NC}'"
print_status "PATH Check" "(echo \$PATH | grep -q 'pyenv' && echo -e '${GREEN}✅ Pyenv is configured in \$PATH${NC}') || echo -e '${RED}⚠️  Pyenv not found in \$PATH${NC}'"

echo -e "\n  ${GRAY}Installed Python Versions (Pyenv):${NC}"
if command -v pyenv >/dev/null 2>&1; then
    pyenv versions | sed 's/^/    /'
else
    echo -e "    ${RED}Pyenv is not active${NC}"
fi

# ------------------------------------------------------------------------------
# 3. PYTHON, PIP & GLOBAL CLEANLINESS
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 3. PYTHON & PIP ENVIRONMENT (ACTIVE) ]${NC}"

print_status "Python" "python --version 2>/dev/null || echo -e '${RED}Command not found${NC}'"
print_status "Location" "which python 2>/dev/null || echo -e '${RED}Not Found${NC}'"
print_status "Pip" "pip --version 2>/dev/null | cut -d' ' -f1,2 || echo -e '${RED}Not Found${NC}'"
print_status "Pip Path" "which pip 2>/dev/null || echo -e '${RED}Not Found${NC}'"

echo -e "\n  ${GRAY}Global Python Cleanliness Audit (pip list --not-required):${NC}"
if command -v pip >/dev/null 2>&1; then
    global_pkgs=$(pip list --not-required --format=freeze 2>/dev/null | cut -d'=' -f1)
    extra_pkgs=$(echo "$global_pkgs" | grep -vE '^(pip|setuptools|wheel)$' | grep -v '^$')
    if [ -z "$extra_pkgs" ]; then
        echo -e "    ${GREEN}✅ CLEAN — No third-party packages in global (only: $(echo "$global_pkgs" | tr '\n' ' '))${NC}"
    else
        echo -e "    ${YELLOW}⚠️  Extra packages found in global (consider using venv/pipx):${NC}"
        echo "$extra_pkgs" | sed 's/^/      - /'
    fi
else
    echo -e "    ${RED}pip not found${NC}"
fi

# ------------------------------------------------------------------------------
# 4. MODULES & EXTENSION VERIFICATION
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 4. CORE MODULES & C-EXTENSION CHECK ]${NC}"

printf "  ${GRAY}%-13s:${NC} " "Virtualenv"
python -c "import venv" 2>/dev/null \
    && echo -e "${GREEN}✅ 'venv' module is ready to use${NC}" \
    || echo -e "${RED}❌ 'venv' module failed / not found${NC}"

printf "  ${GRAY}%-13s:${NC} " "Core Modules"
python -c "
import sqlite3, ssl, zlib, ctypes, readline
print('${GREEN}✅ SSL, SQLite, Zlib, Ctypes, Readline OK${NC}')
" 2>/dev/null || echo -e "${RED}❌ Failed to load one or more core modules${NC}"

printf "  ${GRAY}%-13s:${NC} " "SSL Version"
python -c "import ssl; print(ssl.OPENSSL_VERSION)" 2>/dev/null || echo -e "${RED}Error${NC}"

printf "  ${GRAY}%-13s:${NC} " "SQLite Ver"
python -c "import sqlite3; print(sqlite3.sqlite_version)" 2>/dev/null || echo -e "${RED}Error${NC}"

# ------------------------------------------------------------------------------
# 5. PIPX & GIT GLOBAL CONFIG
# ------------------------------------------------------------------------------
echo -e "\n${YELLOW}[ 5. PIPX (ISOLATED CLI) & GIT CONFIG ]${NC}"

print_status "Pipx Ver" "pipx --version 2>/dev/null || echo -e '${RED}Not Installed / Not in PATH${NC}'"
if command -v pipx >/dev/null 2>&1; then
    echo -e "  ${GRAY}Installed CLI apps in pipx:${NC}"
    pipx_apps=$(pipx list --short 2>/dev/null)
    if [ -n "$pipx_apps" ]; then
        echo "$pipx_apps" | sed 's/^/    - /'
    else
        echo -e "    ${GRAY}(no apps installed in pipx)${NC}"
    fi
fi

echo ""
print_status "Git User" "git config --global user.name 2>/dev/null || echo -e '${YELLOW}Not set${NC}'"
print_status "Git Email" "git config --global user.email 2>/dev/null || echo -e '${YELLOW}Not set${NC}'"

echo -e "\n${CYAN}====================================================================${NC}"
echo -e "${GREEN}                       DIAGNOSTIC COMPLETE                          ${NC}"
echo -e "${CYAN}====================================================================${NC}\n"