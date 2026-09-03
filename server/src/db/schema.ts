import { relations, sql } from 'drizzle-orm'
import {
  index,
  integer,
  pgEnum,
  pgTable,
  text,
  timestamp,
  uniqueIndex,
  uuid,
} from 'drizzle-orm/pg-core'

export const providerEnum = pgEnum('provider', ['google', 'apple', 'phone', 'email'])
export const channelEnum = pgEnum('channel', ['sms', 'email'])

/**
 * One row per person. Email and phone are both nullable because which one
 * you arrive with depends on the route: a Google sign-in has no phone until
 * setup asks for it, a phone sign-in has no email at all.
 */
export const users = pgTable(
  'users',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    email: text('email'),
    phone: text('phone'),
    name: text('name'),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [
    uniqueIndex('users_email_key').on(t.email).where(sql`${t.email} is not null`),
    uniqueIndex('users_phone_key').on(t.phone).where(sql`${t.phone} is not null`),
  ],
)

/**
 * How a user proved who they are. Separate from `users` so one person can
 * sign in with Google today and Apple tomorrow and land on the same account
 * rather than a duplicate.
 *
 * `subject` is whatever the provider calls its stable id: Google's and
 * Apple's `sub` claim, or the number/address itself for the OTP routes.
 */
export const identities = pgTable(
  'identities',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    provider: providerEnum('provider').notNull(),
    subject: text('subject').notNull(),
    email: text('email'),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [
    uniqueIndex('identities_provider_subject_key').on(t.provider, t.subject),
    index('identities_user_id_idx').on(t.userId),
  ],
)

/**
 * Refresh tokens, stored only as a hash — a leak of this table cannot be
 * replayed against the API.
 *
 * `familyId` is the rotation chain: every refresh mints a new row carrying
 * the same family. Presenting a token that has already been used means it
 * leaked, so the whole family is revoked rather than just that row.
 */
export const refreshTokens = pgTable(
  'refresh_tokens',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .references(() => users.id, { onDelete: 'cascade' }),
    familyId: uuid('family_id').notNull(),
    tokenHash: text('token_hash').notNull(),
    expiresAt: timestamp('expires_at', { withTimezone: true }).notNull(),
    usedAt: timestamp('used_at', { withTimezone: true }),
    revokedAt: timestamp('revoked_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [
    uniqueIndex('refresh_tokens_hash_key').on(t.tokenHash),
    index('refresh_tokens_family_idx').on(t.familyId),
    index('refresh_tokens_user_idx').on(t.userId),
  ],
)

/**
 * Six-digit codes, hashed with a server-side pepper. Six digits is only a
 * million guesses, so the expiry and the attempt counter are the real
 * defence, not the hash.
 */
export const otpCodes = pgTable(
  'otp_codes',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    channel: channelEnum('channel').notNull(),
    dest: text('dest').notNull(),
    codeHash: text('code_hash').notNull(),
    expiresAt: timestamp('expires_at', { withTimezone: true }).notNull(),
    attempts: integer('attempts').notNull().default(0),
    consumedAt: timestamp('consumed_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [index('otp_codes_dest_idx').on(t.dest, t.channel, t.createdAt)],
)

export const usersRelations = relations(users, ({ many }) => ({
  identities: many(identities),
  refreshTokens: many(refreshTokens),
}))

export const identitiesRelations = relations(identities, ({ one }) => ({
  user: one(users, { fields: [identities.userId], references: [users.id] }),
}))

export const refreshTokensRelations = relations(refreshTokens, ({ one }) => ({
  user: one(users, { fields: [refreshTokens.userId], references: [users.id] }),
}))

export type User = typeof users.$inferSelect
export type Identity = typeof identities.$inferSelect
export type Provider = (typeof providerEnum.enumValues)[number]
export type Channel = (typeof channelEnum.enumValues)[number]
