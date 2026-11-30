BEGIN;
CREATE TABLE IF NOT EXISTS public.admin_users (user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE);
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.admin_users FROM PUBLIC, anon, authenticated;
CREATE OR REPLACE FUNCTION public.is_admin() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$ SELECT EXISTS (SELECT 1 FROM public.admin_users WHERE user_id = (SELECT auth.uid())) $$;
REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
CREATE POLICY admin_read_profiles ON public.profiles FOR SELECT TO authenticated USING ((SELECT public.is_admin()));
CREATE POLICY admin_read_orders ON public.orders FOR SELECT TO authenticated USING ((SELECT public.is_admin()));
CREATE POLICY admin_read_entries ON public.entries FOR SELECT TO authenticated USING ((SELECT public.is_admin()));
COMMIT;
-- Separately, after replacing the placeholder with your own verified Auth user UUID:
-- INSERT INTO public.admin_users(user_id) VALUES ('YOUR-UUID');
