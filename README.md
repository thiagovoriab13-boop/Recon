# 🔍 Recon Automático - Kali Linux

Script em Bash para automação de reconhecimento em alvos web, integrando **theHarvester**, **Nmap**, **WhatWeb** e **FFUF** em um único fluxo, com resumo organizado no terminal e relatório consolidado.

---

## 📋 Índice

- [Ferramentas utilizadas](#-ferramentas-utilizadas)
- [Pré-requisitos](#-pré-requisitos)
- [Passo 1 - Atualizar o sistema](#-passo-1---atualizar-o-sistema)
- [Passo 2 - Instalar as ferramentas principais](#-passo-2---instalar-as-ferramentas-principais)
- [Passo 3 - Instalar as wordlists](#-passo-3---instalar-as-wordlists)
- [Passo 4 - Verificar a instalação](#-passo-4---verificar-a-instalação)
- [Passo 5 - Preparar o script](#-passo-5---preparar-o-script)
- [Passo 6 - Executar o script](#-passo-6---executar-o-script)
- [Passo 7 - Configurar API keys (opcional)](#-passo-7---configurar-api-keys-do-theharvester-opcional)
- [Passo 8 - Arquivos gerados](#-passo-8---arquivos-gerados-pelo-script)
- [Passo 9 - Problemas e soluções](#-passo-9---possíveis-problemas-e-soluções)
- [Aviso legal](#️-aviso-legal)

---

## ⚙️ Ferramentas utilizadas

| Ferramenta | Função |
|------------|--------|
| **theHarvester** | Coleta OSINT (e-mails, subdomínios, hosts) |
| **Nmap** | Escaneia portas e serviços |
| **WhatWeb** | Identifica tecnologias web |
| **FFUF** | Enumera diretórios e arquivos |
| **jq** | Processa a saída JSON das ferramentas |

---

## ✅ Pré-requisitos

- Kali Linux (ou derivado Debian com os repositórios do Kali)
- Acesso à internet
- Permissão de `sudo`
- Autorização explícita para testar o alvo

---

## 🚀 Passo 1 - Atualizar o sistema

Antes de instalar qualquer coisa, atualize a lista de pacotes e os pacotes já instalados:

```bash
sudo apt update
sudo apt upgrade -y