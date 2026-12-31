-- Ghost Dex v1.4.0 — suporte ao fichário aberto de cartas
-- Execute este script uma única vez no Supabase: SQL Editor > New query > Run.

alter table public.albums
  add column if not exists layout text not null default '3x3';

alter table public.album_cards
  add column if not exists position integer;

-- Compatibilidade: posiciona as cartas antigas na ordem em que foram adicionadas,
-- separadamente dentro de cada álbum.
with ranked as (
  select key,
         row_number() over (
           partition by user_id, collection_id
           order by added_at asc, key asc
         ) - 1 as slot_position
  from public.album_cards
  where collection_id is not null
)
update public.album_cards as cards
set position = ranked.slot_position
from ranked
where cards.key = ranked.key
  and cards.position is null;

update public.albums
set layout = '3x3'
where layout is null or layout not in ('2x2', '3x3', '4x3', '4x4');
