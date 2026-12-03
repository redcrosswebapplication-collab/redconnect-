-- Apply to an existing Supabase project to update only the affected card types.
begin;

update public.card_types
set name = 'Safe',
    price = 1200
where code = 'bronze';

update public.card_types
set price = 300,
    benefits = case
      when benefits -> 0 = '"All Bronze Benefits"'::jsonb
      then jsonb_set(benefits, '{0}', '"All Safe Card Benefits"'::jsonb)
      else benefits
    end
where code = 'silver';

commit;
