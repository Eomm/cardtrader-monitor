-- =============================================================================
-- Security: switch caller-scoped token functions to SECURITY INVOKER
-- =============================================================================
-- These functions only touch the caller's own profile row (scoped by auth.uid())
-- and RLS policy profiles_update already enforces id = auth.uid(). They do not
-- need to bypass RLS, so SECURITY DEFINER is unnecessary privilege.

ALTER FUNCTION public.save_api_token(text) SECURITY INVOKER;
ALTER FUNCTION public.has_api_token() SECURITY INVOKER;
ALTER FUNCTION public.remove_api_token() SECURITY INVOKER;
