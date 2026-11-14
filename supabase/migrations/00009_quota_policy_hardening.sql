-- =============================================================================
-- Security: close direct-insert quota bypass and lock down user_quotas writes
-- =============================================================================
-- Wishlists and monitored cards are only ever created by the import-wishlist
-- Edge Function and the sync-wishlists job, both using service_role (which
-- bypasses RLS). The browser never inserts into these tables, so the INSERT
-- policies only let users skip the quota checks via PostgREST, e.g. adding
-- unlimited monitored_cards that fetch-prices would then poll every hour.
-- SELECT/UPDATE/DELETE policies are kept: the UI edits rules and removes items.
-- The enforce_wishlist_quota trigger stays as a backstop for service_role code.

DROP POLICY wishlists_insert ON public.wishlists;
DROP POLICY monitored_cards_insert ON public.monitored_cards;

-- user_quotas has no write policies, so RLS already denies writes. These
-- RESTRICTIVE policies keep it that way even if a permissive write policy is
-- added later by mistake: restrictive policies are ANDed with permissive ones.
-- service_role bypasses RLS, so manual edits and batch jobs are unaffected.

CREATE POLICY user_quotas_no_insert ON public.user_quotas
  AS RESTRICTIVE FOR INSERT TO anon, authenticated
  WITH CHECK (false);

CREATE POLICY user_quotas_no_update ON public.user_quotas
  AS RESTRICTIVE FOR UPDATE TO anon, authenticated
  USING (false) WITH CHECK (false);

CREATE POLICY user_quotas_no_delete ON public.user_quotas
  AS RESTRICTIVE FOR DELETE TO anon, authenticated
  USING (false);
