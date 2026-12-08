# 🔍 Recon Automático - Kali Linux

![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Kali Linux](https://img.shields.io/badge/Kali_Linux-557C94?style=for-the-badge&logo=kali-linux&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

Script em Bash para automação de reconhecimento em alvos web, integrando **theHarvester**, **Nmap**, **WhatWeb** e **FFUF** em um único fluxo, com resumo organizado no terminal e relatório consolidado.

> ⚠️ **Use apenas em alvos que você possui ou tem autorização explícita para testar.**

---

## 📋 Índice

- [Ferramentas utilizadas](#-ferramentas-utilizadas)
- [Pré-requisitos](#-pré-requisitos)
- [Passo 1 - Atualizar o sistema](#-passo-1---atualizar-o-sistema)
- [Passo 2 - Instalar as ferramentas principais](#️-passo-2---instalar-as-ferramentas-principais)
- [Passo 3 - Instalar as wordlists](#-passo-3---instalar-as-wordlists)
- [Passo 4 - Verificar a instalação](#-passo-4---verificar-a-instalação)
- [Passo 5 - Preparar o script](#-passo-5---preparar-o-script)
- [Passo 6 - Executar o script](#️-passo-6---executar-o-script)
- [Passo 7 - Configurar API keys (opcional)](#-passo-7---configurar-api-keys-do-theharvester-opcional)
- [Passo 8 - Arquivos gerados](#-passo-8---arquivos-gerados-pelo-script)
- [Passo 9 - Problemas e soluções](#-passo-9---possíveis-problemas-e-soluções)
- [Estrutura do repositório](#-estrutura-do-repositório)
- [Como contribuir](#-como-contribuir)
- [Aviso legal](#️-aviso-legal)
- [Licença](#-licença)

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
```

---

## 🛠️ Passo 2 - Instalar as ferramentas principais

O script depende de cinco pacotes. Instale todos de uma vez:

```bash
sudo apt install -y theharvester nmap whatweb ffuf jq
```

**Explicação de cada pacote:**

| Pacote | Para que serve |
|--------|----------------|
| `theharvester` | Coleta OSINT (e-mails, subdomínios, hosts) |
| `nmap` | Escaneia portas e serviços |
| `whatweb` | Identifica tecnologias web |
| `ffuf` | Enumera diretórios e arquivos |
| `jq` | Processa a saída JSON das ferramentas |

Se preferir instalar uma por uma:

```bash
sudo apt install -y theharvester
sudo apt install -y nmap
sudo apt install -y whatweb
sudo apt install -y ffuf
sudo apt install -y jq
```

---

## 📚 Passo 3 - Instalar as wordlists

O script oferece duas opções de wordlist:

### Opção 1 - Rápida (`common.txt`)

Vem com o pacote `dirb`:

```bash
sudo apt install -y dirb
```

Caminho usado pelo script:

```text
/usr/share/wordlists/dirb/common.txt
```

### Opção 2 - Padrão (`directory-list-2.3-medium.txt`)

Vem com o pacote `seclists` (aproximadamente 1.8 GB):

```bash
sudo apt install -y seclists
```

Caminho usado pelo script:

```text
/usr/share/wordlists/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt
```

> 💡 **Recomendação:** instale os dois pacotes para ter as duas opções disponíveis no script.

---

## 🔎 Passo 4 - Verificar a instalação

Rode o comando abaixo para confirmar que as ferramentas estão disponíveis:

```bash
which theHarvester nmap whatweb ffuf jq
```

A saída deve mostrar o caminho de cada ferramenta, algo como:

```text
/usr/bin/theHarvester
/usr/bin/nmap
/usr/bin/whatweb
/usr/bin/ffuf
/usr/bin/jq
```

Se alguma linha não aparecer, a ferramenta correspondente não foi instalada corretamente. Repita o **Passo 2**.

Para checar as wordlists:

```bash
ls -lh /usr/share/wordlists/dirb/common.txt
ls -lh /usr/share/wordlists/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt
```

---

## 📝 Passo 5 - Preparar o script

1. Clone o repositório (ou baixe o `recon.sh`):

   ```bash
   git clone https://github.com/SEU_USUARIO/recon-automatico.git
   cd recon-automatico
   ```

2. Dê permissão de execução:

   ```bash
   chmod +x recon.sh
   ```

> Se você criou o script manualmente com `nano recon.sh`, pule o `git clone` e apenas rode o `chmod`.

---

## ▶️ Passo 6 - Executar o script

Rode com:

```bash
./recon.sh
```

O script vai:

1. Pedir a URL do alvo
2. Perguntar qual wordlist usar (`1` = rápida, `2` = padrão)
3. Rodar automaticamente:
   - **theHarvester** (OSINT passivo)
   - **Nmap** (portas e serviços)
   - **WhatWeb** (tecnologias)
   - **Análise extra de React** no HTML
   - **FFUF** (diretórios e arquivos)
4. Exibir um resumo organizado no terminal
5. Salvar um relatório completo em `relatorio_<alvo>.txt`

**Exemplo de uso:**

```text
==========================================
        RECON AUTOMÁTICO - KALI LINUX
==========================================
Digite a URL do alvo (ex: http://exemplo.com): http://exemplo.com

Escolha a wordlist para o FFUF:
  1) Rápida    -> common.txt (~4.600 entradas)
  2) Padrão    -> directory-list-2.3-medium.txt (~220.000 entradas)
Opção [1/2] (padrão: 2): 2
```

---

## 🔑 Passo 7 - Configurar API keys do theHarvester (opcional)

O theHarvester funciona **sem API keys** para fontes passivas como `crt.sh`, `DuckDuckGo`, `Bing` e `DNSDumpster`.

Para usar fontes adicionais (`Shodan`, `Hunter.io`, `VirusTotal`, etc.), crie o arquivo de configuração:

```bash
nano ~/.theHarvester/api-keys.yaml
```

Adicione as chaves no formato:

```yaml
shodan:
  - SUA_CHAVE_AQUI

hunter:
  - SUA_CHAVE_AQUI

virustotal:
  - SUA_CHAVE_AQUI
```

Salve com `Ctrl + X`, `Y`, `Enter`.

> Sem esse arquivo, o script continua funcionando normalmente e simplesmente ignora as fontes que exigem chave.

---

## 📂 Passo 8 - Arquivos gerados pelo script

Após a execução, os seguintes arquivos estarão na pasta onde o script foi rodado:

| Arquivo | Conteúdo |
|---------|----------|
| `harvester_<alvo>.json` / `.xml` | Dados OSINT brutos |
| `nmap_<alvo>.txt` | Resultado do Nmap |
| `whatweb_<alvo>.txt` | Tecnologias detectadas |
| `react_check_<alvo>.txt` | Análise de React |
| `ffuf_<alvo>.json` | Diretórios encontrados |
| `relatorio_<alvo>.txt` | **Relatório final consolidado** |

Para ler o relatório final:

```bash
less relatorio_<alvo>.txt
```

Ou para ver rapidamente apenas as portas abertas:

```bash
grep -A 20 "PORTAS ABERTAS" relatorio_<alvo>.txt
```

---

## 🧯 Passo 9 - Possíveis problemas e soluções

| Problema | Solução |
|----------|---------|
| `command not found` ao rodar o script | Refaça o **Passo 2** e o **Passo 4** |
| `Wordlist não encontrada` | Refaça o **Passo 3** (instale `dirb` e/ou `seclists`) |
| FFUF não retorna resultados | Verifique se o alvo responde em HTTP/HTTPS: `curl -I http://alvo.com` |
| theHarvester não retorna dados | Normal em domínios pequenos. Configure API keys (**Passo 7**) |
| `Permissão negada` ao rodar `./recon.sh` | Rode novamente: `chmod +x recon.sh` |
| FFUF demora muito com a wordlist padrão | Use a opção `1` (`common.txt`) ou reduza threads no script (`-t 50` para `-t 20`) |

---

## 📁 Estrutura do repositório

```text
recon-automatico/
├── recon.sh          # Script principal
├── README.md         # Este arquivo
├── instrucao.txt     # Versão em texto puro das instruções
├── LICENSE           # Licença MIT
└── .gitignore        # Arquivos ignorados pelo Git
```

---

## 🤝 Como contribuir

1. Faça um **fork** do projeto
2. Crie uma branch para sua feature:

   ```bash
   git checkout -b feature/minha-melhoria
   ```

3. Faça o commit das mudanças:

   ```bash
   git commit -m "Adiciona minha melhoria"
   ```

4. Faça o push para a branch:

   ```bash
   git push origin feature/minha-melhoria
   ```

5. Abra um **Pull Request** no GitHub

**Ideias de contribuição:**

- Adicionar novas ferramentas ao fluxo (ex: `nikto`, `feroxbuster`, `subfinder`)
- Melhorar o parsing dos resultados
- Adicionar suporte a múltiplos alvos
- Criar testes automatizados
- Traduzir o README para inglês

---

## ⚠️ Aviso legal

Use este script **apenas em alvos que você possui ou tem autorização explícita para testar**. Escaneamento não autorizado pode ser crime, dependendo da jurisdição.

Ferramentas como **Nmap**, **FFUF** e **theHarvester** fazem requisições ativas/passivas ao alvo. Tenha sempre permissão por escrito antes de executar.

O autor não se responsabiliza pelo uso indevido desta ferramenta.

---

## 📜 Licença

Este projeto está sob a licença **MIT**. Veja o arquivo [`LICENSE`](LICENSE) para mais detalhes.

---

<p align="center">
  Feito com 💻 e ☕ para a comunidade de segurança
</p>