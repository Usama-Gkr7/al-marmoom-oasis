-- Real photos from Al Marmoom for five more items (the app ships them as assets/images/<key>.jpg).
-- The seed sets the same keys for local databases, where the items are created after migrations.
update public.menu_items set photo = id where id in ('mashakik', 'machboos', 'coffee') and photo is null;
update public.activities set photo = id where id in ('stud', 'henna') and photo is null;
