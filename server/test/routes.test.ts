import assert from 'node:assert/strict'
import { after, before, beforeEach, describe, it } from 'node:test'

import type { FastifyInstance, LightMyRequestResponse as Res } from 'fastify'

import { buildApp } from '../src/app.js'
import { captureCode, closeDb, json, wipe } from './helpers.js'

let app: FastifyInstance

const post = (url: string, payload: Record<string, unknown>): Promise<Res> =>
  app.inject({ method: 'POST', url, payload })

const get = (url: string, token?: string): Promise<Res> =>
  app.inject({
    method: 'GET',
    url,
    headers: token ? { authorization: `Bearer ${token}` } : {},
  })

const startAndVerify = async (): Promise<{ access: string; refresh: string; userId: string }> => {
  const code = await captureCode(() =>
    post('/auth/otp/start', { channel: 'sms', dial: '+91', phone: '9876543210' }),
  )
  const res = await post('/auth/otp/verify', {
    channel: 'sms',
    dial: '+91',
    phone: '9876543210',
    code,
  })
  const body = json(res)
  return { access: body.access, refresh: body.refresh, userId: body.user.id }
}

describe('routes', () => {
  before(async () => {
    app = await buildApp()
  })
  beforeEach(wipe)
  after(async () => {
    await app.close()
    await closeDb()
  })

  it('answers a health check', async () => {
    const res = await get('/health')
    assert.equal(res.statusCode, 200)
  })

  it('turns a texted code into a session', async () => {
    const { access, userId } = await startAndVerify()
    assert.ok(access)

    const me = await get('/me', access)
    assert.equal(me.statusCode, 200)
    assert.equal(json(me).user.id, userId)
    assert.equal(json(me).user.phone, '+919876543210')
  })

  it('turns away a request with no token', async () => {
    const res = await get('/me')
    assert.equal(res.statusCode, 401)
    assert.equal(json(res).error, 'unauthorized')
  })

  it('turns away a made-up token', async () => {
    const res = await get('/me', 'not.a.token')
    assert.equal(res.statusCode, 401)
  })

  it('trades a refresh token for a working new pair', async () => {
    const { refresh } = await startAndVerify()
    const res = await post('/auth/refresh', { refresh })
    assert.equal(res.statusCode, 200)

    const next = json(res)
    const me = await get('/me', next.access)
    assert.equal(me.statusCode, 200)
  })

  it('reports a replayed refresh token as reuse', async () => {
    const { refresh } = await startAndVerify()
    await post('/auth/refresh', { refresh })

    const res = await post('/auth/refresh', { refresh })
    assert.equal(res.statusCode, 401)
    assert.equal(json(res).error, 'token_reuse')
  })

  it('ends the session on sign out', async () => {
    const { refresh } = await startAndVerify()
    assert.equal((await post('/auth/signout', { refresh })).statusCode, 200)
    assert.equal((await post('/auth/refresh', { refresh })).statusCode, 401)
  })

  it('lets someone put their name on the account', async () => {
    const { access } = await startAndVerify()
    const res: Res = await app.inject({
      method: 'PATCH',
      url: '/me',
      headers: { authorization: `Bearer ${access}` },
      payload: { name: 'Sarah Menon' },
    })
    assert.equal(json(res).user.name, 'Sarah Menon')
  })

  it('rejects a Google token that Google did not sign', async () => {
    const res = await post('/auth/google', { idToken: 'not.a.real.token' })
    assert.equal(res.statusCode, 401)
    assert.equal(json(res).error, 'bad_provider_token')
  })

  it('complains about a malformed request rather than failing obscurely', async () => {
    const res = await post('/auth/otp/start', { channel: 'sms', dial: '+91', phone: 'abc' })
    assert.equal(res.statusCode, 400)
    assert.equal(json(res).error, 'bad_request')
  })

  it('will not send a code to something that is not an address', async () => {
    const res = await post('/auth/otp/start', { channel: 'email', email: 'nope' })
    assert.equal(res.statusCode, 400)
  })

  it('does not hand back the code it just sent', async () => {
    const res = await post('/auth/otp/start', {
      channel: 'sms',
      dial: '+91',
      phone: '9876543210',
    })
    assert.equal(res.statusCode, 200)
    assert.equal(
      json(res).code,
      undefined,
      'OTP_ECHO is off unless a developer turns it on, and never in production',
    )
  })

  it('signs in by email as well as by number', async () => {
    const code = await captureCode(() =>
      post('/auth/otp/start', { channel: 'email', email: 'Sarah@Example.com' }),
    )
    const res = await post('/auth/otp/verify', {
      channel: 'email',
      email: 'Sarah@Example.com',
      code,
    })
    assert.equal(res.statusCode, 200)
    assert.equal(json(res).user.email, 'sarah@example.com')
  })
})
