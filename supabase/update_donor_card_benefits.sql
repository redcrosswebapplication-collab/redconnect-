begin;

update public.card_types
set color = '#C81020',
    benefits = '["₱300,000 — Accidental death, disability and dismemberment", "₱300,000 — Unprovoked murder and assault", "₱10,000 — Accidental medical reimbursement", "₱5,000 — Accidental burial assistance", "₱200/day — Hospital allowance (maximum of 60 days)", "Free — 1 bag of blood", "Free — 1 ambulance service"]'::jsonb
where code = 'bronze';

update public.card_types
set color = '#9EA3AB',
    benefits = '["₱100,000 — Accidental death, disability and dismemberment", "₱100,000 — Unprovoked murder and assault", "₱10,000 — Accidental medical reimbursement", "₱5,000 — Burial assistance (if accident)", "₱200/day — Hospital daily allowance"]'::jsonb
where code = 'silver';

update public.card_types
set color = '#AC8433',
    benefits = '["₱200,000 — Accidental death, disability and dismemberment", "₱200,000 — Unprovoked murder and assault", "₱10,000 — Accidental medical reimbursement", "₱5,000 — Accidental burial assistance", "₱200/day — Hospital daily allowance"]'::jsonb
where code = 'gold';

commit;
