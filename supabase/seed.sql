-- Sample catalog for local development and the first push to live, copied from the app fixtures
-- (packages/oasis_core/lib/src/fixtures/catalog_fixtures.dart). Prices in fils; sample_price marks
-- placeholders the business has not confirmed. Admins edit the catalog afterwards.
-- All or nothing, and safe to run twice: rows that already exist are left alone.

begin;

insert into public.menu_items (id, name, price_fils, category, description, art, photo, unit_label, tags, sample_price, sort_order) values
  ('visit', 'The Visit Meal', 10000, 'mains', 'The signature oasis plate: spiced golden rice with slow-cooked meat, served with hot sauce and yoghurt dip. A full meal for one guest.', 'meal', 'visit', null, array['Signature', 'Best seller'], false, 1),
  ('burger', 'Al Marmoom Lamb Burger', 7900, 'mains', 'Juicy lamb patty with melted cheese and rocket in a toasted sesame brioche, served with crispy potato wedges.', 'burger', 'burger', null, array['Lamb'], false, 2),
  ('pizza', 'Pizza Margherita', 7400, 'mains', 'Tomato, mozzarella and basil on a thin crust.', 'pizza', 'pizza', null, array['Vegetarian'], false, 3),
  ('ouzi', 'Whole Ouzi Roast', 45000, 'mains', 'Slow-roasted whole lamb on spiced rice with nuts, roasted tomatoes, yoghurt and hot sauce. Made for sharing.', 'machboos', 'ouzi', null, array['Sharing', 'Emirati'], true, 4),
  ('mashakik', 'Lamb Mashakik', 4000, 'mains', 'Charcoal-grilled lamb skewers, Emirati style.', 'mashakik', 'mashakik', null, array['Grill'], false, 5),
  ('potato', 'Sweet Potato', 2600, 'sides', 'Crisp sweet potato wedges with a light dip.', 'potato', null, null, array['Vegetarian'], false, 6),
  ('machboos', 'Chicken Machboos', 6500, 'mains', 'Spiced Emirati rice with tender chicken.', 'machboos', 'machboos', null, array['Emirati'], true, 7),
  ('luqaimat', 'Luqaimat', 2500, 'bites', 'Golden Emirati dumplings drizzled with date syrup and sesame.', 'luqaimat', null, 'Per plate', array['Emirati', 'Sweet'], false, 8),
  ('regag', 'Regag, plain', 2000, 'bites', 'Paper-thin Emirati flatbread, crisped on a hot griddle.', 'regag', null, 'Per piece', array['Emirati'], false, 9),
  ('regagc', 'Regag with cheese and Omani chips', 2500, 'bites', 'Crisp regag filled with melted cheese and crushed Omani chips.', 'regagc', null, 'Per piece', array['Emirati', 'Favourite'], false, 10),
  ('regagn', 'Regag with Nutella', 2500, 'bites', 'Crisp regag spread with warm Nutella.', 'regagn', null, 'Per piece', array['Sweet'], false, 11),
  ('karak', 'Karak Chai', 1200, 'drinks', 'Strong spiced milk tea with cardamom and saffron.', 'karak', 'karak', null, array['Hot'], true, 12),
  ('coffee', 'Arabic Coffee & Dates', 1800, 'drinks', 'Cardamom gahwa served with dates.', 'coffee', 'coffee', null, array['Hot'], true, 13)
on conflict do nothing;

insert into public.activities (id, name, kind, station, description, art, photo, unit_label, unit_name, wait_minutes, sort_order) values
  ('horse', 'Horse riding', 'ride', 'Stables', 'Guided ride on an Arabian horse through the oasis trails. Helmets provided and a guide walks with first-time riders.', 'horse', 'horse', null, 'rider', 12, 1),
  ('pony', 'Pony ride', 'ride', 'Pony ring', 'A gentle ride for young guests, led by staff around the ring. Helmets provided.', 'pony', 'pony', null, 'rider', 4, 2),
  ('camel', 'Camel ride', 'ride', 'Camel station', 'Ride a camel across the dunes in a guided caravan, with a handler leading the way.', 'camel', 'camel', null, 'rider', 8, 3),
  ('stud', 'Arabian horse stud tour', 'tour', 'Al Salah Stud', 'Meet the stud’s Arabian horses and learn about the breed with a guide.', 'stud', 'stud', null, 'rider', 4, 4),
  ('henna', 'Henna painting', 'henna', 'Henna corner', 'Traditional henna, painted by hand by our henna artist. Choose how many hands to paint.', 'henna', 'henna', 'Per hand', 'hand', 4, 5)
on conflict do nothing;

insert into public.activity_options (activity_id, minutes, price_fils) values
  ('horse', 15, 6000),
  ('horse', 30, 11000),
  ('horse', 45, 15000),
  ('pony', 10, 6000),
  ('pony', 20, 10000),
  ('camel', 10, 6000),
  ('camel', 20, 10000),
  ('stud', null, 5000),
  ('henna', null, 5000)
on conflict do nothing;

-- Promos have no natural key, so they are only added to an empty carousel.
insert into public.promos (tag, title, subtitle, cta, art, photo, action, target_id, sort_order)
select tag, title, subtitle, cta, art, photo, action::public.promo_action, target_id, sort_order from (values
  ('Most ordered today', 'Al Marmoom Lamb Burger', 'AED 79 · earns 79 pts', 'Order now', 'burger_gold', 'burger', 'open_item', 'burger', 1),
  ('Today’s deal', 'Visit Meal + Karak Chai', 'AED 100 instead of 112 · today', 'Add to order', 'meal_gold', 'visit', 'add_deal', null, 2),
  ('For sharing', 'Whole Ouzi Roast', 'Slow-roasted lamb for the table', 'View dish', 'machboos_gold', 'ouzi', 'open_item', 'ouzi', 3),
  ('Upcoming event', 'Al Badya Village evening', 'Buffet and heritage shows · soon', 'Notify me', 'badya_gold', null, 'notify', null, 4),
  ('Offer', '2× points on rides this weekend', 'Friday to Sunday', 'See rides', 'horse_gold', 'horse', 'open_rides', null, 5),
  ('Sunset special', 'Camel ride at golden hour', '20 min · AED 100', 'Book a ride', 'camel_gold', 'camel', 'open_activity', 'camel', 6)
) as v (tag, title, subtitle, cta, art, photo, action, target_id, sort_order)
where not exists (select 1 from public.promos);

-- Sample spice levels (the migration sets them on live, where the dishes already exist).
update public.menu_items set choices = '{Mild,Medium,Hot}' where id in ('burger', 'mashakik', 'machboos');

-- Local development: allow adding money without a card (ships off in the migration).
update public.settings set value = '1' where key = 'test_top_ups_enabled';

commit;
