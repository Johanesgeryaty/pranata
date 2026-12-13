create table public.usage_counters (
  user_id uuid not null,
  day date not null default current_date,
  chat_count integer not null default 0,
  doc_count integer not null default 0,
  polish_count integer not null default 0,
  primary key (user_id, day)
);

alter table public.usage_counters enable row level security;
-- Tidak ada policy untuk klien; Edge Functions memakai service_role.
