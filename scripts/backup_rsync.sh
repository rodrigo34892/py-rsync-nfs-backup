#!/bin/bash

# Carrega as variáveis de ambiente do .env
if [ -f ".env" ]; then
    source .env
fi

# Parte das variáveis

IP_SERVIDOR_REMOTO="192.168.1.7"
USUARIO_SERVIDOR_REMOTO="kali"
DIRETORIO_SERVIDOR_REMOTO="/srv/share_rocky"
DIRETORIO_BACKUP_LOCAL="/srv/enviar_email"
ARQUIVO_DE_LOG="backup_rsync.log"
DIRETORIO_ORIGINAL="$(dirname $(readlink -f $0))"
DIRETORIO_ARQUIVO_DE_LOG="$DIRETORIO_ORIGINAL/$ARQUIVO_DE_LOG"
PORTA_SSH="22"

# Verificações

echo "***** $(date) *****" >> "$DIRETORIO_ARQUIVO_DE_LOG"


[ "$UID" -ne 0 ] && {
    MSG="Você precisa ser o root para executar este script"
    echo "$MSG" >> "$DIRETORIO_ARQUIVO_DE_LOG"
    python3 "$DIRETORIO_ORIGINAL"/enviar_email.py "falha" "$MSG"
    exit 1
}

# se não estiver instalado(-x) ou não for executado(!) (! = nega)
[ ! -x "$(which rsync)" ] && {
    MSG="Você precisa instalar o rsync primeiro"
    echo "$MSG" >> "$DIRETORIO_ARQUIVO_DE_LOG"
    python3 "$DIRETORIO_ORIGINAL"/enviar_email.py "falha" "$MSG"
    exit 1
}

ping -4 -q -c 1 "$IP_SERVIDOR_REMOTO" 1> /dev/null 2>&1
[ "$?" != "0" ] && {
    MSG="Problema de conexão com o servidor remoto $IP_SERVIDOR_REMOTO."
    echo "$MSG" >> "$DIRETORIO_ARQUIVO_DE_LOG"
    python3 "$DIRETORIO_ORIGINAL"/enviar_email.py "falha" "$MSG"
    exit 1
}

nc -z "$IP_SERVIDOR_REMOTO" "$PORTA_SSH" 1> /dev/null 2>&1
[ "$?" -ne 0 ] && {
    MSG="Porta $PORTA_SSH está bloqueada no servidor remoto"
    echo "$MSG" >> "$DIRETORIO_ARQUIVO_DE_LOG"
    python3 "$DIRETORIO_ORIGINAL"/enviar_email.py "falha" "$MSG"
    exit 1
}

rsync -azv "$USUARIO_SERVIDOR_REMOTO"@"$IP_SERVIDOR_REMOTO":"$DIRETORIO_SERVIDOR_REMOTO/" \
        "$DIRETORIO_BACKUP_LOCAL" 1>> "$DIRETORIO_ARQUIVO_DE_LOG" 2>&1


if [ "$?" -eq 0 ]; then
    python3 "$DIRETORIO_ORIGINAL"/enviar_email.py "sucesso" "O rsync terminou a sincronização sem erros"
else
    python3 "$DIRETORIO_ORIGINAL"/enviar_email.py "falha" "O rsync iniciou, mas falhou ao transferir os arquivos. Por favor, verifique o arquivo de log."
fi