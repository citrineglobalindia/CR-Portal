-- Client review links for the content calendar (no login needed).
-- Staff create a link per client; the client opens it, approves or asks for changes per post.
create table if not exists public.cr_content_shares (
  id uuid primary key default gen_random_uuid(),
  token text not null unique default (replace(gen_random_uuid()::text,'-','') || substr(replace(gen_random_uuid()::text,'-',''),1,12)),
  client_id uuid not null references public.cr_profiles(id) on delete cascade,
  date_from date, date_to date,
  active boolean not null default true,
  created_by uuid, created_by_name text,
  created_at timestamptz not null default now(),
  last_opened_at timestamptz, open_count int not null default 0,
  last_action_at timestamptz, last_action_by text
);
alter table public.cr_content_shares enable row level security;
drop policy if exists cr_content_shares_staff on public.cr_content_shares;
create policy cr_content_shares_staff on public.cr_content_shares for all to authenticated using (cr_is_staff()) with check (cr_is_staff());

create or replace function public.cr_share_get(p_token text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare s cr_content_shares; c record; items jsonb;
begin
  if p_token is null or length(p_token) < 20 then return jsonb_build_object('error','invalid'); end if;
  select * into s from cr_content_shares where token = p_token;
  if not found then return jsonb_build_object('error','invalid'); end if;
  if not s.active then return jsonb_build_object('error','off'); end if;
  update cr_content_shares set last_opened_at = now(), open_count = open_count + 1 where id = s.id;
  select company, full_name into c from cr_profiles where id = s.client_id;
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', i.id, 'at', i.planned_at, 'type', i.content_type,
      'platforms', coalesce(to_jsonb(i.platforms), case when i.platform is null then '[]'::jsonb else jsonb_build_array(i.platform) end),
      'brief', i.brief, 'caption', i.caption, 'hashtags', i.hashtags,
      'status', i.status, 'note', i.approval_comment, 'by', i.reviewer_name) order by i.planned_at), '[]'::jsonb)
    into items
    from cr_content_items i
   where i.client_id = s.client_id and i.planned_at is not null
     and (s.date_from is null or (i.planned_at at time zone 'Asia/Kolkata')::date >= s.date_from)
     and (s.date_to   is null or (i.planned_at at time zone 'Asia/Kolkata')::date <= s.date_to);
  return jsonb_build_object('client', coalesce(nullif(btrim(c.company),''), c.full_name, 'Client'), 'from', s.date_from, 'to', s.date_to, 'items', items);
end $$;

create or replace function public.cr_share_act(p_token text, p_item uuid, p_action text, p_note text, p_name text)
returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare s cr_content_shares; who text; note text; n int := 0; r record;
begin
  if p_token is null or length(p_token) < 20 then return jsonb_build_object('error','invalid'); end if;
  select * into s from cr_content_shares where token = p_token and active;
  if not found then return jsonb_build_object('error','invalid'); end if;
  who := left(nullif(btrim(coalesce(p_name,'')),''), 80); if who is null then return jsonb_build_object('error','name'); end if;
  note := left(nullif(btrim(coalesce(p_note,'')),''), 2000);
  if p_action not in ('approve','changes','approve_all') then return jsonb_build_object('error','action'); end if;
  if p_action = 'changes' and note is null then return jsonb_build_object('error','note'); end if;
  if p_action <> 'approve_all' and p_item is null then return jsonb_build_object('error','item'); end if;
  for r in
    select i.id from cr_content_items i
     where i.client_id = s.client_id and i.planned_at is not null
       and (s.date_from is null or (i.planned_at at time zone 'Asia/Kolkata')::date >= s.date_from)
       and (s.date_to   is null or (i.planned_at at time zone 'Asia/Kolkata')::date <= s.date_to)
       and coalesce(i.status,'') not in ('Published','Scheduled')
       and ((p_action = 'approve_all' and coalesce(i.status,'') not in ('Approved','Changes Requested')) or (p_action <> 'approve_all' and i.id = p_item))
  loop
    if p_action = 'changes' then
      update cr_content_items set status = 'Changes Requested', approval_comment = note, reviewer_name = who || ' (client)', updated_at = now() where id = r.id;
    else
      update cr_content_items set status = 'Approved', approval_comment = null, reviewer_name = who || ' (client)', updated_at = now() where id = r.id;
    end if;
    begin
      insert into cr_content_feedback (content_item_id, author_name, author_role, note)
      values (r.id, who, 'client', case when p_action = 'changes' then E'\u270e Changes requested: ' || note else E'\u2713 Approved' end);
    exception when others then null; end;
    n := n + 1;
  end loop;
  if n = 0 then return jsonb_build_object('error','locked'); end if;
  update cr_content_shares set last_action_at = now(), last_action_by = who where id = s.id;
  return jsonb_build_object('ok', true, 'count', n);
end $$;

revoke all on function public.cr_share_get(text) from public;
revoke all on function public.cr_share_act(text,uuid,text,text,text) from public;
grant execute on function public.cr_share_get(text) to anon, authenticated;
grant execute on function public.cr_share_act(text,uuid,text,text,text) to anon, authenticated;
