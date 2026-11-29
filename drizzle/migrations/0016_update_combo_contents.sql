-- Update combo contents and prices (requested 2026-11-29)
UPDATE public.combos
SET items = ARRAY['3 Samosas','2 Boiled Eggs','1 Smocha'], price = 160
WHERE name = 'Morning Combo';

UPDATE public.combos
SET items = ARRAY['1 Rolex','Fries','Fried Chicken','1 Soft Drink'], price = 260
WHERE name = 'Evening Combo';
