create table if not exists public.scores (
player uuid primary key,
name text not null,
score int not null
);
alter table public.scores enable row level security;

create or replace function public.submit_score(p_player uuid, p_name text, p_score int)
returns int language plpgsql security definer set search_path = public as $$
begin
if p_player is null or p_name is null or length(trim(p_name)) not between 2 and 30
or p_score is null or p_score not between 0 and 60 then
return null;
end if;
insert into scores values (p_player, trim(p_name), p_score)
on conflict (player) do update set name = excluded.name, score = greatest(scores.score, excluded.score);
return (select count(*) + 1 from scores where score > (select score from scores where player = p_player));
end $$;

create or replace function public.top_scores() returns json
language sql security definer set search_path = public as
$$ select coalesce(json_agg(t), '[]'::json) from (select name, score from scores order by score desc limit 10) t $$;

grant execute on function public.submit_score(uuid,text,int) to anon;
grant execute on function public.top_scores() to anon;
