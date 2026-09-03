import type { FastifyInstance } from 'fastify'

import { buildApp } from '../src/app.js'
import { sql } from '../src/db/client.js'

export const freshApp = async (): Promise<FastifyInstance> => {
  await wipe()
  return buildApp()
}

export const wipe = async (): Promise<void> => {
  await sql`truncate users, identities, refresh_tokens, otp_codes restart identity cascade`
}

export const closeDb = async (): Promise<void> => {
  await sql.end({ timeout: 5 })
}

/**
 * The dev sender prints the code rather than sending it, so the test reads it
 * back off stdout. That keeps the tests on exactly the path the server runs
 * in development instead of a parallel one built only for testing.
 */
export const captureCode = async (run: () => Promise<unknown>): Promise<string> => {
  const original = console.log
  let seen = ''
  console.log = (...args: unknown[]) => {
    seen += args.map(String).join(' ')
  }
  try {
    await run()
  } finally {
    console.log = original
  }
  const found = seen.match(/code\s+(\d{6})/)
  if (!found?.[1]) throw new Error(`No code was printed. Saw: ${seen}`)
  return found[1]
}

export const json = (res: { body: string }): any => JSON.parse(res.body)
