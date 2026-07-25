# 🔄 Remote Rsync Backup & Email Notification Automation

Solução automatizada em Shell Script e Python para execução de backups incrementais remotos via `rsync` sobre SSH, com validações de conectividade de rede e notificações de status por e-mail.

---

## 📁 Estrutura do Repositório

```text
.
├── scripts/
│   ├── backup_rsync.sh   # Script Shell principal (orquestração e sincronização)
│   └── enviar_email.py   # Script Python (envio de alertas por e-mail via SMTP)
└── README.md             # Documentação principal do projeto