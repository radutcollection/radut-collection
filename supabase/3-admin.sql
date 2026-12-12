-- Run after you create your user in Supabase > Authentication > Users > Add user.
-- Replace the email below with yours.
insert into public.admins (user_id)
select id from auth.users where email = 'radutcollection@revamp.design'
on conflict do nothing;
