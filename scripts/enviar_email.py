import smtplib
import sys
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

from dotenv import load_dotenv


class NotificadorEmail:

    def __init__(self):

        load_dotenv()

        self.smtp_server = "smtp.gmail.com"
        self.smtp_port = 587
        self.remetente = "(email remetente)"
        self.senha = "(chave app do email remetente)"
        self.destinatario = "(email destinatario)"

    def construir_mensagem(self, status, mensagem):
        msg = MIMEMultipart()
        msg["From"] = self.remetente
        msg["To"] = self.destinatario

        # O sh do backup em minúsculo, por isso do .lower
        if status.lower() == "sucesso":
            msg["Subject"] = "Sucesso na Execução"
            corpo = f"O backup incremental foi executado com sucesso.\n\nDetalhes:\n{mensagem}"
        else:
            msg["Subject"] = "FALHA DETECTADA"
            corpo = (
                f"Atenção Blue Team! Ocorreu uma falha no backup.\n\nErro:\n{mensagem}"
            )

        msg.attach(MIMEText(corpo, "plain"))
        return msg

    def enviar(self, status, mensagem):
        msg = self.construir_mensagem(status, mensagem=mensagem)
        try:
            server = smtplib.SMTP(self.smtp_server, self.smtp_port)
            server.starttls()
            server.login(self.remetente, self.senha)
            server.sendmail(self.remetente, self.destinatario, msg.as_string())
            server.quit()  # Adicionado os parênteses () para fechar a conexão de fato
            print("E-mail de notificação enviado com sucesso!")
        except Exception as error:
            print(f"Falha ao enviar o e-mail: {error}")


# parte de execução do script

if __name__ == "__main__":

    if len(sys.argv) < 3:
        print(
            "Erro: Parâmetros insuficientes. Use: python script.py <status> <mensagem>"
        )
        sys.exit(1)

    status_backup = sys.argv[1]  # sucesso ou falha
    mensagem_log = sys.argv[2]  # detalhes
    notificador = NotificadorEmail()
    notificador.enviar(status_backup, mensagem_log)
