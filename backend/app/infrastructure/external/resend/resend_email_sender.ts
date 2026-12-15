import env from '#start/env'
import type { EmailSenderPort } from '#core/application/ports/services/email_sender_port'

export class ResendEmailSender implements EmailSenderPort {
  async sendPasswordReset(email: string, resetUrl: string): Promise<void> {
    const apiKey = env.get('MAIL_API_KEY')
    const fromEmail = env.get('MAIL_FROM_EMAIL')
    const fromName = env.get('MAIL_FROM_NAME')

    if (!apiKey || !fromEmail) {
      throw new Error('La configuración de Resend está incompleta.')
    }

    const response = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: `${fromName} <${fromEmail}>`,
        to: [email],
        subject: 'Restablece tu contraseña de CineHUB',
        html: `
          <div style="font-family:Arial,sans-serif;max-width:600px;margin:auto">
            <h2>Restablecer contraseña</h2>
            <p>Recibimos una solicitud para cambiar tu contraseña de CineHUB.</p>
            <p><a href="${resetUrl}" style="background:#e50914;color:#fff;padding:12px 18px;text-decoration:none;border-radius:6px">Restablecer contraseña</a></p>
            <p>Este enlace expira en 30 minutos y solo puede utilizarse una vez.</p>
            <p>Si no solicitaste este cambio, puedes ignorar este correo.</p>
          </div>
        `,
      }),
    })

    if (!response.ok) {
      const body = await response.text()
      throw new Error(`Resend rechazó el correo (${response.status}): ${body}`)
    }
  }
}
