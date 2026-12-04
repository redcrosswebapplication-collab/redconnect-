create or replace function public.create_blood_request(
  p_patient_name text,
  p_contact_person text,
  p_contact_number text,
  p_blood_group text,
  p_units integer,
  p_hospital text,
  p_address text,
  p_city text,
  p_urgency text,
  p_notes text
)
returns public.blood_requests
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_profile_id bigint := public.current_profile_id();
  v_request public.blood_requests;
begin
  if auth.uid() is null or v_profile_id is null then
    raise exception using errcode = 'P0001', message = 'Please log in again';
  end if;
  if length(trim(coalesce(p_patient_name, ''))) not between 2 and 100
     or length(trim(coalesce(p_contact_person, ''))) not between 2 and 100
     or length(trim(coalesce(p_contact_number, ''))) < 7
     or p_blood_group not in ('A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-')
     or coalesce(p_units, 0) not between 1 and 10
     or length(trim(coalesce(p_address, ''))) not between 3 and 250
     or length(trim(coalesce(p_city, ''))) not between 2 and 100
     or coalesce(p_urgency, 'emergency') not in ('emergency', 'urgent', 'scheduled')
     or length(coalesce(p_notes, '')) > 500
     or length(coalesce(p_hospital, '')) > 150 then
    raise exception using errcode = 'P0001', message = 'Please check the blood request details';
  end if;
  perform pg_advisory_xact_lock(hashtext(v_profile_id::text || ':blood-requests'));
  if (select count(*) from public.blood_requests
      where user_id = v_profile_id and status = 'open') >= 3 then
    raise exception using errcode = 'P0001',
      message = 'You already have 3 open requests. Cancel or wait for one to be fulfilled.';
  end if;

  insert into public.blood_requests (
    user_id, patient_name, contact_person, contact_number, blood_group,
    units, hospital, address, city, urgency, notes
  ) values (
    v_profile_id, trim(p_patient_name), trim(p_contact_person), trim(p_contact_number),
    p_blood_group, p_units, nullif(trim(p_hospital), ''), trim(p_address),
    trim(p_city), coalesce(p_urgency, 'emergency'), nullif(trim(p_notes), '')
  ) returning * into v_request;
  insert into public.notifications (user_id, type, title, body)
  values (null, 'emergency', 'Blood Emergency Request',
          'Urgently need ' || p_blood_group || ' donors in ' || trim(p_city));
  return v_request;
end;
$$;

revoke all on function public.create_blood_request(text, text, text, text, integer, text, text, text, text, text) from public;
grant execute on function public.create_blood_request(text, text, text, text, integer, text, text, text, text, text) to authenticated;
