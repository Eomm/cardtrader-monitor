-- =============================================================================
-- Security fix: restrict SECURITY DEFINER RPC-callable functions
-- =============================================================================

REVOKE EXECUTE ON FUNCTION public.get_api_token(uuid) FROM anon, public, authenticated;

REVOKE EXECUTE ON FUNCTION public.cleanup_expired_data() FROM anon, public, authenticated;

REVOKE EXECUTE ON FUNCTION public.save_api_token(text) FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.has_api_token() FROM anon, public;
REVOKE EXECUTE ON FUNCTION public.remove_api_token() FROM anon, public;

REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM anon, public, authenticated;
