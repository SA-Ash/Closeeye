import { z } from 'zod'

const list = z
  .string()
  .default('')
  .transform((s) => s.split(',').map((v) => v.trim()).filter(Boolean))

const schema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(8080),
  DATABASE_URL: z.string().min(1),

  // Signs the access token. Any single random string; rotating it signs
  // everyone out, which is the intended emergency lever.
  ACCESS_SECRET: z.string().min(32),
  ACCESS_TTL_MIN: z.coerce.number().int().positive().default(15),
  REFRESH_TTL_DAYS: z.coerce.number().int().positive().default(60),

  // Mixed into the OTP hash so a database leak alone cannot be brute-forced
  // back into live codes.
  OTP_PEPPER: z.string().min(32),
  OTP_TTL_MIN: z.coerce.number().int().positive().default(10),
  OTP_MAX_ATTEMPTS: z.coerce.number().int().positive().default(5),

  // Every client id that may appear in a Google token's `aud`: the iOS
  // client, the Android client, and the web client. A token minted for
  // someone else's app must not open an account here.
  GOOGLE_CLIENT_IDS: list,
  APPLE_CLIENT_IDS: list,

  // Returns the code in the /auth/otp/start response so an automated test
  // can finish a sign-in without reading the log. Opt-in, and refused
  // outright in production below.
  OTP_ECHO: z
    .string()
    .default('false')
    .transform((v) => v === 'true'),

  SMS_PROVIDER: z.enum(['console', 'msg91', 'twilio']).default('console'),
  EMAIL_PROVIDER: z.enum(['console', 'resend']).default('console'),

  MSG91_AUTH_KEY: z.string().optional(),
  MSG91_TEMPLATE_ID: z.string().optional(),
  TWILIO_ACCOUNT_SID: z.string().optional(),
  TWILIO_AUTH_TOKEN: z.string().optional(),
  TWILIO_FROM: z.string().optional(),
  RESEND_API_KEY: z.string().optional(),
  RESEND_FROM: z.string().default('Close Eye <onboarding@resend.dev>'),
})

const parsed = schema.safeParse(process.env)

if (!parsed.success) {
  const lines = parsed.error.issues.map((i) => `  ${i.path.join('.')}: ${i.message}`)
  throw new Error(`Bad server environment:\n${lines.join('\n')}`)
}

export const env = parsed.data
export type Env = typeof env

if (env.OTP_ECHO && env.NODE_ENV === 'production') {
  throw new Error(
    'OTP_ECHO is on in production. That hands a live sign-in code to anyone ' +
      'who can ask for one, which is the whole of the security of this route.',
  )
}
