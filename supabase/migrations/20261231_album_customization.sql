alter table public.albums
  add column if not exists customization jsonb not null default '{}'::jsonb;
