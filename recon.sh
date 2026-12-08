#!/bin/bash

# ==========================================================
# RECON AUTOMÁTICO - KALI LINUX
# Ferramentas: theHarvester, Nmap, WhatWeb, FFUF
# ==========================================================

# ---------- CORES ----------
VERDE="\e[32m"
VERMELHO="\e[31m"
AMARELO="\e[33m"
AZUL="\e[36m"
NEGRITO="\e[1m"
RESET="\e[0m"

# ---------- BANNER ----------
echo -e "${AMARELO}"
echo "=========================================="
echo "        RECON AUTOMÁTICO - KALI LINUX     "
echo "=========================================="
echo -e "${RESET}"

# ---------- ENTRADA ----------
read -p "Digite a URL do alvo (ex: http://exemplo.com): " URL
if [ -z "$URL" ]; then
    echo -e "${VERMELHO}[-] Nenhuma URL informada. Encerrando.${RESET}"
    exit 1
fi

# Normaliza a URL (remove barra final)
URL="${URL%/}"
HOST=$(echo "$URL" | sed -e 's|^[^/]*//||' -e 's|/.*$||')

# ---------- VERIFICAÇÃO DE DEPENDÊNCIAS ----------
echo -e "\n${AMARELO}[*] Verificando dependências...${RESET}"

DEPS_FALTANDO=0
for cmd in theHarvester nmap whatweb ffuf jq; do
    if ! command -v "$cmd" &> /dev/null; then
        echo -e "${VERMELHO}[-] $cmd não encontrado.${RESET}"
        DEPS_FALTANDO=1
    fi
done

if [ "$DEPS_FALTANDO" -eq 1 ]; then
    echo -e "${AMARELO}[*] Instale as ferramentas faltantes:${RESET}"
    echo "    sudo apt install theharvester nmap whatweb ffuf jq"
    exit 1
fi
echo -e "${VERDE}[+] Todas as dependências encontradas.${RESET}"

# ---------- ESCOLHA DA WORDLIST ----------
echo -e "\n${AMARELO}Escolha a wordlist para o FFUF:${RESET}"
echo "  1) Rápida    -> common.txt (~4.600 entradas)"
echo "  2) Padrão    -> directory-list-2.3-medium.txt (~220.000 entradas)"
read -p "Opção [1/2] (padrão: 2): " OPCAO_WORDLIST

if [ "$OPCAO_WORDLIST" = "1" ]; then
    WORDLIST="/usr/share/wordlists/dirb/common.txt"
    NOME_WORDLIST="common.txt (rápida)"
else
    WORDLIST="/usr/share/wordlists/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt"
    NOME_WORDLIST="directory-list-2.3-medium.txt (padrão)"
fi

# Verifica se a wordlist existe
if [ ! -f "$WORDLIST" ]; then
    echo -e "${VERMELHO}[-] Wordlist não encontrada em: $WORDLIST${RESET}"
    if [ "$OPCAO_WORDLIST" != "1" ]; then
        echo -e "${AMARELO}[*] Instale a SecLists com: sudo apt install seclists${RESET}"
    else
        echo -e "${AMARELO}[*] Instale o Dirb com: sudo apt install dirb${RESET}"
    fi
    exit 1
fi

# ---------- DEFINIÇÃO DE ARQUIVOS ----------
HARVESTER_BASE="harvester_$HOST"
NMAP_OUT="nmap_$HOST.txt"
WHATWEB_OUT="whatweb_$HOST.txt"
REACT_CHECK="react_check_$HOST.txt"
FFUF_OUT="ffuf_$HOST.json"
RELATORIO="relatorio_$HOST.txt"

echo -e "\n${VERDE}[*] Alvo: $HOST${RESET}"
echo -e "${VERDE}[*] Wordlist: $NOME_WORDLIST${RESET}"
echo -e "${VERDE}[*] Iniciando reconhecimento...${RESET}\n"

# ==========================================================
# 1. THEHARVESTER (OSINT PASSIVO)
# ==========================================================
echo -e "${AMARELO}[+] [1/5] Executando theHarvester (OSINT passivo)...${RESET}"
# -b all: todas as fontes passivas disponíveis
# -l 200: limite por fonte para evitar demora excessiva
# -f: salva em JSON e XML
# -q: suprime avisos de API keys ausentes
theHarvester -d "$HOST" -b all -l 200 -f "$HARVESTER_BASE" -q > /dev/null 2>&1
echo -e "${VERDE}[+] theHarvester concluído.${RESET}"

# ==========================================================
# 2. NMAP
# ==========================================================
echo -e "${AMARELO}[+] [2/5] Executando Nmap (portas e serviços)...${RESET}"
# -sV: detecção de versão
# -T4: velocidade agressiva
# -Pn: trata host como online (ignora ping)
nmap -sV -T4 -Pn "$HOST" -oN "$NMAP_OUT" > /dev/null 2>&1
echo -e "${VERDE}[+] Nmap concluído.${RESET}"

# ==========================================================
# 3. WHATWEB (TECNOLOGIAS)
# ==========================================================
echo -e "${AMARELO}[+] [3/5] Identificando tecnologias com WhatWeb (-a 3)...${RESET}"
# -a 3: modo agressivo, faz requisições adicionais quando detecta algo [citation:3]
# --log-brief: saída limpa de uma linha por alvo
whatweb -a 3 --log-brief="$WHATWEB_OUT" "$URL" > /dev/null 2>&1
echo -e "${VERDE}[+] WhatWeb concluído.${RESET}"

# ==========================================================
# 4. DETECÇÃO EXTRA DE REACT (COMPLEMENTAR AO WHATWEB)
# ==========================================================
echo -e "${AMARELO}[+] [4/5] Verificando indicadores de React no HTML...${RESET}"
{
    echo "=== ANÁLISE DE REACT ==="
    echo "Alvo: $URL"
    echo "Data: $(date '+%d/%m/%Y %H:%M:%S')"
    echo ""
    
    # Baixa o HTML da página
    HTML_TEMP=$(mktemp)
    if curl -sL --max-time 15 -A "Mozilla/5.0" "$URL" -o "$HTML_TEMP" 2>/dev/null; then
        # Procura por assinaturas conhecidas de React [citation:5]
        INDICADORES=0
        
        if grep -qE '_reactRootContainer|data-reactroot|__REACT_DEVTOOLS_GLOBAL_HOOK__' "$HTML_TEMP"; then
            echo "[!] Encontrado: Atributos DOM de React (_reactRootContainer, data-reactroot)"
            INDICADORES=$((INDICADORES + 1))
        fi
        
        if grep -qE 'react\.production\.min\.js|react\.development\.js|react-dom' "$HTML_TEMP"; then
            echo "[!] Encontrado: Referência a react.production.min.js / react-dom"
            INDICADORES=$((INDICADORES + 1))
        fi
        
        if grep -qE '__NEXT_DATA__' "$HTML_TEMP"; then
            echo "[!] Encontrado: __NEXT_DATA__ (Next.js/React)"
            INDICADORES=$((INDICADORES + 1))
        fi
        
        if grep -qE 'createRoot|ReactDOM\.render' "$HTML_TEMP"; then
            echo "[!] Encontrado: createRoot / ReactDOM.render no código"
            INDICADORES=$((INDICADORES + 1))
        fi
        
        if [ "$INDICADORES" -eq 0 ]; then
            echo "[-] Nenhum indicador direto de React encontrado no HTML inicial."
            echo "    (Nota: SPAs podem carregar React via JavaScript externo)"
        else
            echo ""
            echo "[+] Total de indicadores encontrados: $INDICADORES"
        fi
    else
        echo "[-] Não foi possível baixar o HTML para análise."
    fi
    rm -f "$HTML_TEMP"
} > "$REACT_CHECK" 2>&1
echo -e "${VERDE}[+] Análise de React concluída.${RESET}"

# ==========================================================
# 5. FFUF (DIRETÓRIOS E ARQUIVOS)
# ==========================================================
if grep -qE "80/tcp\s+open|443/tcp\s+open" "$NMAP_OUT"; then
    echo -e "${AMARELO}[+] [5/5] Serviço web detectado! Rodando FFUF...${RESET}"
    # Flags essenciais para automação [citation:4]:
    # -mc: match codes relevantes
    # -ac: auto-calibration
    # -noninteractive: evita que o ffuf entre em modo interativo
    # -of json: saída estruturada para parsing
    ffuf -u "$URL/FUZZ" \
         -w "$WORDLIST" \
         -mc 200,204,301,302,307,401,403,405 \
         -ac \
         -t 50 \
         -timeout 10 \
         -noninteractive \
         -of json \
         -o "$FFUF_OUT" > /dev/null 2>&1
    echo -e "${VERDE}[+] FFUF concluído.${RESET}"
else
    echo -e "${VERMELHO}[-] [5/5] Nenhuma porta web (80/443) aberta. Pulando FFUF.${RESET}"
    FFUF_OUT=""
fi

# ==========================================================
# MONTAGEM DO RESUMO ORGANIZADO
# ==========================================================
echo -e "\n${NEGRITO}${AZUL}=========================================="
echo "         RESUMO DO RECONHECIMENTO"
echo -e "==========================================${RESET}"
echo -e "${NEGRITO}Alvo:${RESET} $HOST"
echo -e "${NEGRITO}Wordlist:${RESET} $NOME_WORDLIST"
echo -e "${NEGRITO}Data:${RESET} $(date '+%d/%m/%Y %H:%M:%S')\n"

# ---------- PORTAS ABERTAS ----------
echo -e "${NEGRITO}${VERDE}🔓 PORTAS ABERTAS (Nmap)${RESET}"
echo "------------------------------------------"
# awk para extrair linhas de porta com estado open [citation:6]
PORTAS=$(awk '$2 == "open" {print}' "$NMAP_OUT")
if [ -n "$PORTAS" ]; then
    echo "$PORTAS" | while read -r linha; do echo "  $linha"; done
else
    echo "  Nenhuma porta aberta encontrada."
fi
echo ""

# ---------- TECNOLOGIAS ----------
echo -e "${NEGRITO}${VERDE}🧬 TECNOLOGIAS DETECTADAS (WhatWeb)${RESET}"
echo "------------------------------------------"
if [ -s "$WHATWEB_OUT" ]; then
    # Extrai conteúdo entre colchetes (onde WhatWeb coloca as tecnologias)
    TECHS=$(grep -oE '\[[^]]+\]' "$WHATWEB_OUT" | tr -d '[]' | tr ',' '\n' | sed 's/^ *//; s/ *$//' | sort -u | grep -v '^$')
    if [ -n "$TECHS" ]; then
        echo "$TECHS" | while read -r t; do echo "  - $t"; done
    else
        echo "  Nenhuma tecnologia identificada."
    fi
else
    echo "  WhatWeb não retornou dados."
fi
echo ""

# ---------- REACT ----------
echo -e "${NEGRITO}${VERDE}⚛️  INDICADORES DE REACT${RESET}"
echo "------------------------------------------"
if [ -f "$REACT_CHECK" ]; then
    grep -E '^\[!\]|^\[\+\]|^\[-\]' "$REACT_CHECK" | while read -r linha; do echo "  $linha"; done
else
    echo "  Análise não executada."
fi
echo ""

# ---------- OSINT ----------
echo -e "${NEGRITO}${VERDE}📧 OSINT (theHarvester)${RESET}"
echo "------------------------------------------"
HARVESTER_JSON="${HARVESTER_BASE}.json"
EMAILS=""
HOSTS_OSINT=""
if [ -f "$HARVESTER_JSON" ]; then
    EMAILS=$(jq -r '.emails[]?' "$HARVESTER_JSON" 2>/dev/null | sort -u)
    HOSTS_OSINT=$(jq -r '.hosts[]?' "$HARVESTER_JSON" 2>/dev/null | cut -d: -f1 | sort -u)
    
    if [ -n "$EMAILS" ]; then
        echo "  E-mails encontrados:"
        echo "$EMAILS" | while read -r e; do echo "    - $e"; done
    else
        echo "  Nenhum e-mail encontrado."
    fi
    
    if [ -n "$HOSTS_OSINT" ]; then
        echo "  Subdomínios/Hosts encontrados:"
        echo "$HOSTS_OSINT" | while read -r h; do echo "    - $h"; done
    else
        echo "  Nenhum subdomínio/host encontrado."
    fi
else
    echo "  theHarvester não retornou dados (possível bloqueio ou falta de API keys)."
fi
echo ""

# ---------- DIRETÓRIOS (FFUF) ----------
echo -e "${NEGRITO}${VERDE}📂 DIRETÓRIOS/PÁGINAS ENCONTRADOS (FFUF)${RESET}"
echo "------------------------------------------"
DIRS=""
if [ -n "$FFUF_OUT" ] && [ -f "$FFUF_OUT" ] && [ -s "$FFUF_OUT" ]; then
    DIRS=$(jq -r '.results[] | "\(.url) [Status: \(.status), Tamanho: \(.length)]"' "$FFUF_OUT" 2>/dev/null)
    if [ -n "$DIRS" ]; then
        echo "$DIRS" | while read -r linha; do echo "  $linha"; done
    else
        echo "  Nenhum diretório relevante encontrado."
    fi
else
    echo "  FFUF não foi executado ou não retornou resultados."
fi
echo ""

# ==========================================================
# SALVA RELATÓRIO COMPLETO
# ==========================================================
{
    echo "=========================================="
    echo "   RELATÓRIO DE RECONHECIMENTO"
    echo "=========================================="
    echo "Alvo: $HOST"
    echo "Wordlist: $NOME_WORDLIST"
    echo "Data: $(date '+%d/%m/%Y %H:%M:%S')"
    echo ""
    echo "--- PORTAS ABERTAS ---"
    echo "$PORTAS"
    echo ""
    echo "--- TECNOLOGIAS ---"
    echo "$TECHS"
    echo ""
    echo "--- INDICADORES DE REACT ---"
    cat "$REACT_CHECK" 2>/dev/null | grep -E '^\[!\]|^\[\+\]|^\[-\]'
    echo ""
    echo "--- E-MAILS (theHarvester) ---"
    echo "$EMAILS"
    echo ""
    echo "--- SUBDOMÍNIOS/HOSTS (theHarvester) ---"
    echo "$HOSTS_OSINT"
    echo ""
    echo "--- DIRETÓRIOS (FFUF) ---"
    echo "$DIRS"
} > "$RELATORIO"

# ---------- FINAL ----------
echo -e "${NEGRITO}${AZUL}==========================================${RESET}"
echo -e "${VERDE}[+] Relatório completo salvo em:${RESET} ${NEGRITO}$RELATORIO${RESET}"
echo -e "${AMARELO}[*] Arquivos individuais gerados:${RESET}"
echo "    - ${HARVESTER_BASE}.json / .xml (OSINT)"
echo "    - $NMAP_OUT (portas)"
echo "    - $WHATWEB_OUT (tecnologias)"
echo "    - $REACT_CHECK (análise React)"
[ -n "$FFUF_OUT" ] && [ -f "$FFUF_OUT" ] && echo "    - $FFUF_OUT (diretórios)"
echo -e "${NEGRITO}${AZUL}==========================================${RESET}"