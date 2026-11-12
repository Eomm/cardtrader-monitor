-- =============================================================================
-- User quotas: per-user limits on wishlists and cards per wishlist
-- =============================================================================
-- Kept out of public.profiles on purpose: the profiles_update RLS policy lets
-- users update their own row, so a quota stored there could be raised from the
-- browser. This table only has a SELECT policy; writes require service_role.
-- MVP: edit quotas manually, e.g.
--   UPDATE public.user_quotas SET max_wishlists = 5 WHERE user_id = '...';

CREATE TABLE public.user_quotas (
  user_id uuid PRIMARY KEY REFERENCES public.profiles ON DELETE CASCADE,
  max_wishlists int NOT NULL DEFAULT 2 CHECK (max_wishlists >= 0),
  max_cards_per_wishlist int NOT NULL DEFAULT 50 CHECK (max_cards_per_wishlist >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER set_user_quotas_updated_at
  BEFORE UPDATE ON public.user_quotas
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.user_quotas ENABLE ROW LEVEL SECURITY;

CREATE POLICY user_quotas_select ON public.user_quotas
  FOR SELECT USING (user_id = auth.uid());

-- Backfill existing users with default quotas
INSERT INTO public.user_quotas (user_id)
SELECT id FROM public.profiles
ON CONFLICT (user_id) DO NOTHING;

-- =============================================================================
-- Auto-create quota row on signup
-- =============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id) VALUES (NEW.id);
  INSERT INTO public.user_quotas (user_id) VALUES (NEW.id);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = '';

-- =============================================================================
-- Enforce max_wishlists at the DB level
-- =============================================================================
-- The wishlists_insert RLS policy allows users to insert directly via PostgREST,
-- bypassing the import-wishlist Edge Function. This trigger closes that gap.
-- Falls back to the default (2) when the user has no quota row.

CREATE OR REPLACE FUNCTION public.enforce_wishlist_quota()
RETURNS TRIGGER AS $$
DECLARE
  v_max int;
  v_count int;
BEGIN
  SELECT max_wishlists INTO v_max FROM public.user_quotas WHERE user_id = NEW.user_id;
  v_max := COALESCE(v_max, 2);

  SELECT count(*) INTO v_count FROM public.wishlists WHERE user_id = NEW.user_id;

  IF v_count >= v_max THEN
    RAISE EXCEPTION 'Maximum % wishlists allowed', v_max USING ERRCODE = 'check_violation';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = '';

CREATE TRIGGER enforce_wishlist_quota
  BEFORE INSERT ON public.wishlists
  FOR EACH ROW EXECUTE FUNCTION public.enforce_wishlist_quota();
