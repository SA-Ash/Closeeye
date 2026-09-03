import { createRemoteJWKSet, jwtVerify } from 'jose'

import { env } from '../env.js'
import { AuthError } from './tokens.js'

export type Claim = {
  subject: string
  email: string | null
  /** Only ever true when the provider itself vouched for the address. */
  emailVerified: boolean
  name: string | null
}

/**
 * Cached across requests on purpose — `createRemoteJWKSet` keeps the keys in
 * memory and only refetches when it meets a signing key it does not know,
 * which is what makes per-request verification cheap.
 */
const googleKeys = createRemoteJWKSet(
  new URL('https://www.googleapis.com/oauth2/v3/certs'),
)
const appleKeys = createRemoteJWKSet(new URL('https://appleid.apple.com/auth/keys'))

/**
 * Google mints tokens whose `iss` is spelled either way; both are legitimate
 * and which one you get is not something the client controls.
 */
const GOOGLE_ISSUERS = ['https://accounts.google.com', 'accounts.google.com']
const APPLE_ISSUER = 'https://appleid.apple.com'

/**
 * `email_verified` comes back as a real boolean from Google and as the
 * string "true" from Apple. Anything else is treated as unverified, which is
 * the safe direction: an unverified address never links to an existing
 * account.
 */
const verifiedFlag = (value: unknown): boolean => value === true || value === 'true'

const audienceFor = (provider: 'google' | 'apple'): string[] => {
  const ids = provider === 'google' ? env.GOOGLE_CLIENT_IDS : env.APPLE_CLIENT_IDS
  if (ids.length === 0) {
    throw new AuthError(
      `No ${provider} client ids configured on the server`,
      503,
      'provider_not_configured',
    )
  }
  return ids
}

export const verifyGoogle = async (idToken: string): Promise<Claim> => {
  const audience = audienceFor('google')
  try {
    const { payload } = await jwtVerify(idToken, googleKeys, {
      issuer: GOOGLE_ISSUERS,
      audience,
    })
    if (!payload.sub) throw new AuthError('Google token carries no subject')
    return {
      subject: payload.sub,
      email: typeof payload.email === 'string' ? payload.email : null,
      emailVerified: verifiedFlag(payload.email_verified),
      name: typeof payload.name === 'string' ? payload.name : null,
    }
  } catch (cause) {
    if (cause instanceof AuthError) throw cause
    throw new AuthError('Google token is not valid', 401, 'bad_provider_token')
  }
}

/**
 * Apple hands over the person's name exactly once, in the authorization
 * response on the very first consent — never in the token, and never again
 * on later sign-ins. The client passes it up as `name` so it can be saved
 * the one time it is available; there is no way to recover it afterwards.
 */
export const verifyApple = async (idToken: string): Promise<Claim> => {
  const audience = audienceFor('apple')
  try {
    const { payload } = await jwtVerify(idToken, appleKeys, {
      issuer: APPLE_ISSUER,
      audience,
    })
    if (!payload.sub) throw new AuthError('Apple token carries no subject')
    return {
      subject: payload.sub,
      email: typeof payload.email === 'string' ? payload.email : null,
      emailVerified: verifiedFlag(payload.email_verified),
      name: null,
    }
  } catch (cause) {
    if (cause instanceof AuthError) throw cause
    throw new AuthError('Apple token is not valid', 401, 'bad_provider_token')
  }
}
