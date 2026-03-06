#!/bin/bash

# ╔══════════════════════════════════════════════════╗
# ║           SHOCKBYTE LITE - Hosting Manager       ║
# ║           Redesigned with modern UI              ║
# ╚══════════════════════════════════════════════════╝

# ── Colors ────────────────────────────────────────────
BLUE='\033[0;34m'
LBLUE='\033[1;34m'
CYAN='\033[0;36m'
LCYAN='\033[1;36m'
PURPLE='\033[0;35m'
LPURPLE='\033[1;35m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

# ── Gradient line ──────────────────────────────────────
divider() {
    echo -e "${PURPLE}━━━━━━━━━━━━${BLUE}━━━━━━━━━━━━${CYAN}━━━━━━━━━━━━${BLUE}━━━━━━━━━━━━${PURPLE}━━━━━━━━━━━━${NC}"
}

thin_divider() {
    echo -e "${DIM}${PURPLE}─────────────────────────────────────────────────────${NC}"
}

# ── Typing effect ──────────────────────────────────────
type_text() {
    local text="$1"
    local color="${2:-$WHITE}"
    local delay="${3:-0.03}"
    echo -ne "${color}"
    for ((i=0; i<${#text}; i++)); do
        echo -ne "${text:$i:1}"
        sleep "$delay"
    done
    echo -e "${NC}"
}

# ── Loading bar ────────────────────────────────────────
loading_bar() {
    local label="${1:-Loading}"
    local duration="${2:-1.5}"
    local width=40
    local steps=40
    local delay
    delay=$(echo "scale=4; $duration / $steps" | bc)

    echo -ne "  ${LPURPLE}${label}${NC} "
    echo -ne "${DIM}["

    for ((i=0; i<=steps; i++)); do
        local filled=$i
        local empty=$((steps - i))
        local pct=$(( (i * 100) / steps ))

        # Build bar string
        local bar=""
        for ((f=0; f<filled; f++)); do
            if (( f < steps/3 )); then
                bar+="${PURPLE}█"
            elif (( f < 2*steps/3 )); then
                bar+="${BLUE}█"
            else
                bar+="${CYAN}█"
            fi
        done
        for ((e=0; e<empty; e++)); do
            bar+="${DIM}░"
        done

        echo -ne "\r  ${LPURPLE}${label}${NC} ${DIM}[${NC}${bar}${DIM}]${NC} ${LCYAN}${pct}%${NC}  "
        sleep "$delay"
    done

    echo -e "\r  ${LPURPLE}${label}${NC} ${DIM}[${NC}${CYAN}$(printf '█%.0s' $(seq 1 $steps))${DIM}]${NC} ${GREEN}✔ Done${NC}   "
}

# ── Spinner ────────────────────────────────────────────
spinner() {
    local pid=$1
    local label="${2:-Working}"
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0
    while kill -0 "$pid" 2>/dev/null; do
        echo -ne "\r  ${CYAN}${frames[$i]}${NC} ${LPURPLE}${label}...${NC}  "
        i=$(( (i+1) % ${#frames[@]} ))
        sleep 0.08
    done
    echo -ne "\r  ${GREEN}✔${NC} ${LPURPLE}${label}${NC} — ${GREEN}Complete!${NC}     \n"
}

# ── Status helpers ─────────────────────────────────────
print_info()    { echo -e "  ${CYAN}ℹ${NC}  ${WHITE}$1${NC}"; }
print_ok()      { echo -e "  ${GREEN}✔${NC}  ${GREEN}$1${NC}"; }
print_fail()    { echo -e "  ${RED}✘${NC}  ${RED}$1${NC}"; }
print_warn()    { echo -e "  ${YELLOW}⚠${NC}  ${YELLOW}$1${NC}"; }
print_step()    { echo -e "  ${PURPLE}›${NC}  ${LBLUE}$1${NC}"; }

# ── Check curl ─────────────────────────────────────────
check_curl() {
    if ! command -v curl &>/dev/null; then
        print_warn "curl not found — installing..."
        if command -v apt-get &>/dev/null; then
            sudo apt-get update -qq && sudo apt-get install -y -qq curl
        elif command -v yum &>/dev/null; then
            sudo yum install -y curl &>/dev/null
        elif command -v dnf &>/dev/null; then
            sudo dnf install -y curl &>/dev/null
        else
            print_fail "Cannot install curl automatically. Please install it manually."
            exit 1
        fi
        print_ok "curl installed."
    fi
}

# ── Run remote script ──────────────────────────────────
run_remote_script() {
    local url=$1
    local label
    label=$(basename "$url" .sh | tr '_-' ' ' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) tolower(substr($i,2)); print}')

    clear
    divider
    echo -e ""
    type_text "  ⚡ Running: $label" "$LPURPLE" 0.025
    echo -e ""
    divider
    echo ""

    check_curl

    local tmp
    tmp=$(mktemp /tmp/shockbyte_XXXXXX.sh)

    loading_bar "Fetching script" 1.2

    if curl -fsSL "$url" -o "$tmp" 2>/dev/null; then
        print_ok "Script downloaded."
        chmod +x "$tmp"
        echo ""
        thin_divider
        bash "$tmp"
        local code=$?
        thin_divider
        echo ""
        rm -f "$tmp"
        if [ $code -eq 0 ]; then
            print_ok "Finished successfully."
        else
            print_fail "Exited with code: $code"
        fi
    else
        print_fail "Download failed. Check the URL or your network."
        rm -f "$tmp"
    fi

    echo ""
    echo -ne "  ${DIM}${PURPLE}Press Enter to return to menu...${NC}"
    read -r
}

# ── Blueprint + Theme + Extensions submenu ─────────────
blueprint_theme_menu() {
    while true; do
        clear
        divider
        echo ""
        echo -e "  ${LPURPLE}${BOLD}🔧  Blueprint · Theme · Extensions${NC}"
        echo ""
        thin_divider
        echo ""
        echo -e "  ${CYAN}1${NC}  ${WHITE}Blueprint Setup${NC}"
        echo -e "  ${CYAN}2${NC}  ${WHITE}Themes & Extensions${NC}"
        echo ""
        thin_divider
        echo -e "  ${DIM}0  Back${NC}"
        echo ""
        divider
        echo -ne "  ${LPURPLE}›${NC} ${WHITE}Select option: ${NC}"
        read -r sub

        case $sub in
            1) run_remote_script "https://raw.githubusercontent.com/JishnuTheGamer/Vps/refs/heads/main/cd/Blueprint2.sh" ;;
            2)
                clear
                divider
                echo ""
                type_text "  🎨 Installing Themes & Extensions" "$LPURPLE" 0.025
                echo ""
                loading_bar "Preparing" 0.8
                bash <(curl -s https://raw.githubusercontent.com/nobita329/The-Coding-Hub/refs/heads/main/srv/thame/chang.sh)
                print_ok "Themes & Extensions installed."
                echo ""
                echo -ne "  ${DIM}${PURPLE}Press Enter to continue...${NC}"; read -r
                ;;
            0) return 0 ;;
            *) print_fail "Invalid option."; sleep 1 ;;
        esac
    done
}

# ── System Info ────────────────────────────────────────
system_info() {
    clear
    divider
    echo ""
    type_text "  📊 System Information" "$LPURPLE" 0.03
    echo ""
    divider
    echo ""

    local hostname user dir os uptime mem disk
    hostname=$(hostname)
    user=$(whoami)
    dir=$(pwd)
    os=$(uname -srm)
    uptime=$(uptime -p 2>/dev/null | sed 's/up //' || uptime | awk -F',' '{print $1}' | awk '{print $3,$4}')
    mem=$(free -h 2>/dev/null | awk '/Mem:/ {print $3"/"$2}')
    disk=$(df -h / 2>/dev/null | awk 'NR==2 {print $3"/"$2" ("$5")"}')

    local lpad="    "
    echo -e "${lpad}${PURPLE}╔══════════════════════════════════════════╗${NC}"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "Hostname"  "$hostname"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "User"      "$user"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "Directory" "$dir"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "OS"        "$os"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "Uptime"    "$uptime"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "Memory"    "$mem"
    printf "${lpad}${PURPLE}║${NC}  %-10s ${CYAN}%-29s${PURPLE}║${NC}\n" "Disk"      "$disk"
    echo -e "${lpad}${PURPLE}╚══════════════════════════════════════════╝${NC}"
    echo ""
    echo -ne "  ${DIM}${PURPLE}Press Enter to return...${NC}"; read -r
}

# ── Database Setup ─────────────────────────────────────
database_setup() {
    clear
    divider
    echo ""
    type_text "  🗄  Database Setup" "$LPURPLE" 0.03
    echo ""
    thin_divider
    echo ""

    echo -ne "  ${CYAN}Username: ${NC}"; read -r DB_USER
    echo -ne "  ${CYAN}Password: ${NC}"; read -rs DB_PASS; echo ""
    echo ""

    loading_bar "Configuring MySQL/MariaDB" 1.8

    mysql -u root -p <<MYSQL_SCRIPT 2>/dev/null
CREATE USER '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON *.* TO '${DB_USER}'@'%' WITH GRANT OPTION;
FLUSH PRIVILEGES;
MYSQL_SCRIPT

    local CONF="/etc/mysql/mariadb.conf.d/50-server.cnf"
    if [ -f "$CONF" ]; then
        sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' "$CONF"
        print_ok "bind-address set to 0.0.0.0"
    else
        print_warn "Config file not found: $CONF"
    fi

    systemctl restart mysql   2>/dev/null
    systemctl restart mariadb 2>/dev/null
    print_ok "Services restarted."

    if command -v ufw &>/dev/null; then
        ufw allow 3306/tcp &>/dev/null
        print_ok "Port 3306 opened via UFW."
    fi

    echo ""
    print_ok "User '${DB_USER}' created with remote access."
    echo ""
    echo -ne "  ${DIM}${PURPLE}Press Enter to return...${NC}"; read -r
}

# ── Welcome splash ─────────────────────────────────────
welcome_splash() {
    clear
    echo ""
    echo -e "${PURPLE}"
cat <<'LOGO'
  ███████╗██╗  ██╗ ██████╗  ██████╗██╗  ██╗██████╗ ██╗   ██╗████████╗███████╗
  ██╔════╝██║  ██║██╔═══██╗██╔════╝██║ ██╔╝██╔══██╗╚██╗ ██╔╝╚══██╔══╝██╔════╝
  ███████╗███████║██║   ██║██║     █████╔╝ ██████╔╝ ╚████╔╝    ██║   █████╗  
  ╚════██║██╔══██║██║   ██║██║     ██╔═██╗ ██╔══██╗  ╚██╔╝     ██║   ██╔══╝  
  ███████║██║  ██║╚██████╔╝╚██████╗██║  ██╗██████╔╝   ██║      ██║   ███████╗
  ╚══════╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝╚═╝  ╚═╝╚═════╝    ╚═╝      ╚═╝   ╚══════╝
LOGO
    echo -e "${NC}"
    echo -e "               ${BLUE}${BOLD}L I T E${NC}  ${DIM}${GRAY}— Hosting Manager${NC}"
    echo -e "         ${DIM}         made by nobita · jishnu${NC}"
    echo ""
    divider
    sleep 1.5
}

# ── Main menu ──────────────────────────────────────────
show_menu() {
    clear
    divider
    echo ""
    echo -e "  ${LPURPLE}${BOLD}⚡ SHOCKBYTE LITE${NC}  ${DIM}${GRAY}Hosting Manager${NC}"
    echo ""
    thin_divider
    echo ""
    echo -e "  ${CYAN}${BOLD}1${NC}  ${WHITE}Panel Installation${NC}"
    echo -e "  ${CYAN}${BOLD}2${NC}  ${WHITE}Wings Installation${NC}"
    echo -e "  ${CYAN}${BOLD}3${NC}  ${WHITE}Uninstall Tools${NC}"
    echo -e "  ${CYAN}${BOLD}4${NC}  ${WHITE}Blueprint · Theme · Extensions${NC}"
    echo -e "  ${CYAN}${BOLD}5${NC}  ${WHITE}Cloudflare Setup${NC}"
    echo -e "  ${CYAN}${BOLD}6${NC}  ${WHITE}System Information${NC}"
    echo -e "  ${CYAN}${BOLD}7${NC}  ${WHITE}Tailscale${NC}"
    echo -e "  ${CYAN}${BOLD}8${NC}  ${WHITE}Database Setup${NC}"
    echo ""
    thin_divider
    echo -e "  ${DIM}0  Exit${NC}"
    echo ""
    divider
    echo -ne "  ${LPURPLE}›${NC} ${WHITE}Select an option ${DIM}[0-8]${NC}: "
}

# ── Entry point ────────────────────────────────────────
welcome_splash

while true; do
    show_menu
    read -r choice

    case $choice in
        1) run_remote_script "https://raw.githubusercontent.com/JishnuTheGamer/Vps/refs/heads/main/cd/panel2.sh" ;;
        2) run_remote_script "https://raw.githubusercontent.com/JishnuTheGamer/Vps/refs/heads/main/cd/wing2.sh" ;;
        3) run_remote_script "https://raw.githubusercontent.com/JishnuTheGamer/Vps/refs/heads/main/cd/uninstall2.sh" ;;
        4) blueprint_theme_menu ;;
        5) run_remote_script "https://raw.githubusercontent.com/JishnuTheGamer/Vps/refs/heads/main/cd/cloudflare.sh" ;;
        6) system_info ;;
        7) run_remote_script "https://raw.githubusercontent.com/nobita329/The-Coding-Hub/refs/heads/main/srv/tools/Tailscale.sh" ;;
        8) database_setup ;;
        0)
            clear
            divider
            echo ""
            type_text "  👋 Thanks for using Shockbyte Lite!" "$LPURPLE" 0.03
            echo ""
            divider
            sleep 1
            exit 0
            ;;
        *) print_fail "Invalid option. Choose 0–8."; sleep 1 ;;
    esac
done