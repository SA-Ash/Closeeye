import { env } from '../env.js'
import { AuthError } from '../auth/tokens.js'

export type Delivery = { to: string; code: string; ttlMin: number }
export type Sender = (d: Delivery) => Promise<void>

/**
 * The dev sender. Prints the code where you are already looking instead of
 * sending it, so every route works end to end before any provider account
 * exists. Refuses to load outside development — a production server that
 * quietly logged live codes would be worse than one that failed to boot.
 */
const consoleSender =
  (kind: string): Sender =>
  async ({ to, code, ttlMin }) => {
    console.log(
      `\n  ┌─ ${kind} code ─────────────────────\n` +
        `  │  to    ${to}\n` +
        `  │  code  ${code}\n` +
        `  │  good for ${ttlMin} min\n` +
        `  └────────────────────────────────\n`,
    )
  }

const need = (value: string | undefined, name: string): string => {
  if (!value) throw new AuthError(`${name} is not set`, 503, 'sender_not_configured')
  return value
}

/**
 * MSG91 generates its own code unless you hand it one, so `otp` is passed
 * explicitly — the code has to be the one we hashed into Postgres.
 *
 * Reaching Indian numbers at all requires the template to be registered
 * under DLT with TRAI first; MSG91 rejects unregistered templates outright.
 */
const msg91: Sender = async ({ to, code }) => {
  const res = await fetch('https://control.msg91.com/api/v5/otp', {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      authkey: need(env.MSG91_AUTH_KEY, 'MSG91_AUTH_KEY'),
    },
    body: JSON.stringify({
      template_id: need(env.MSG91_TEMPLATE_ID, 'MSG91_TEMPLATE_ID'),
      mobile: to.replace(/^\+/, ''),
      otp: code,
    }),
  })
  if (!res.ok) {
    throw new AuthError(`MSG91 refused the message: ${await res.text()}`, 502, 'sms_failed')
  }
}

const twilio: Sender = async ({ to, code }) => {
  const sid = need(env.TWILIO_ACCOUNT_SID, 'TWILIO_ACCOUNT_SID')
  const auth = Buffer.from(
    `${sid}:${need(env.TWILIO_AUTH_TOKEN, 'TWILIO_AUTH_TOKEN')}`,
  ).toString('base64')

  const res = await fetch(`https://api.twilio.com/2010-04-01/Accounts/${sid}/Messages.json`, {
    method: 'POST',
    headers: {
      authorization: `Basic ${auth}`,
      'content-type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams({
      To: to,
      From: need(env.TWILIO_FROM, 'TWILIO_FROM'),
      Body: `${code} is your Close Eye code.`,
    }),
  })
  if (!res.ok) {
    throw new AuthError(`Twilio refused the message: ${await res.text()}`, 502, 'sms_failed')
  }
}

const resend: Sender = async ({ to, code, ttlMin }) => {
  const res = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: {
      authorization: `Bearer ${need(env.RESEND_API_KEY, 'RESEND_API_KEY')}`,
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      from: env.RESEND_FROM,
      to,
      subject: `${code} is your Close Eye code`,
      text:
        `${code}\n\nThat is your Close Eye sign-in code. It works for the ` +
        `next ${ttlMin} minutes.\n\nIf you did not ask for it, you can ignore ` +
        `this — nobody can get in without the code.`,
    }),
  })
  if (!res.ok) {
    throw new AuthError(`Resend refused the message: ${await res.text()}`, 502, 'email_failed')
  }
}

const guardConsole = (kind: string): Sender => {
  if (env.NODE_ENV === 'production') {
    throw new Error(
      `${kind} is set to the console sender in production. Codes would be ` +
        `written to the log instead of delivered — set a real provider.`,
    )
  }
  return consoleSender(kind)
}

export const sendSms: Sender = (d) =>
  ({
    console: () => guardConsole('SMS')(d),
    msg91: () => msg91(d),
    twilio: () => twilio(d),
  })[env.SMS_PROVIDER]()

export const sendEmail: Sender = (d) =>
  ({
    console: () => guardConsole('Email')(d),
    resend: () => resend(d),
  })[env.EMAIL_PROVIDER]()
