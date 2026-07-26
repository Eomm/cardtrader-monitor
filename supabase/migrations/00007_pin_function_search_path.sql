-- =============================================================================
-- Security: pin search_path on all functions (lint 0011_function_search_path_mutable)
-- =============================================================================
-- Without an explicit search_path, a function inherits the caller's session
-- search_path, which can cause unqualified object names to resolve to unintended
-- schemas. All function bodies below already use fully-qualified references
-- (public.profiles, auth.uid(), now()), so pinning to an empty search_path is
-- safe and requires no body changes.

ALTER FUNCTION public.set_updated_at()     SET search_path = '';
ALTER FUNCTION public.handle_new_user()    SET search_path = '';
ALTER FUNCTION public.get_api_token(uuid)  SET search_path = '';
ALTER FUNCTION public.save_api_token(text) SET search_path = '';
ALTER FUNCTION public.has_api_token()      SET search_path = '';
ALTER FUNCTION public.remove_api_token()   SET search_path = '';
