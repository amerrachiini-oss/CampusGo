-- Catalog seed: price settings, campus buildings, the five stores and their full menus.
-- Photos are free-license Unsplash images; scripts/check-seed-images.mjs checks every one loads.

insert into public.app_settings (lbp_per_usd, points_per_usd) values (89500, 1000);

insert into public.buildings (id, name, sort_order) values
  ('ADMIN', 'Main Administration Building', 1),
  ('BLOCK_A', 'Engineering & Labs Block A', 2),
  ('BLOCK_B', 'Block B', 3),
  ('CAFETERIA', 'Cafeteria & Student Lounge', 4),
  ('LIBRARY', 'Library & Printing Center', 5),
  ('SPORTS', 'Sports Complex', 6),
  ('GATES', 'Parking Gates', 7);

insert into public.stores (slug, kind, name, description, image_url, building_id, opens_at, closes_at, avg_prep_minutes, sort_order)
select slug, kind, name, description,
       'https://images.unsplash.com/' || photo || '?w=1200&q=80&auto=format&fit=crop',
       building_id, opens_at::time, closes_at::time, avg_prep_minutes, sort_order
from (values
  ('ua-cafeteria', 'catalog', 'UA Cafeteria & Bakery',
   'Manakish, Plat du Jour, sandwiches, healthy plates, desserts and drinks: the campus Lebanese food hub.',
   'photo-1788230548191-9e1ba2942569', 'CAFETERIA', '07:30', '17:00', 12, 1),
  ('mini-market', 'catalog', 'Campus Mini-Market & Tech Corner',
   'Chargers, cables, powerbanks, earphones and daily campus essentials.',
   'photo-1769485016826-a7d5bfe50119', 'CAFETERIA', '08:00', '18:00', 5, 2),
  ('pharmacy', 'catalog', 'Campus Pharmacy & Nursing Station',
   'Over-the-counter medication, first aid and women''s care, with nurses on duty.',
   'photo-1631549916768-4119b2e5f926', 'ADMIN', '08:00', '17:00', 5, 3),
  ('printing-office', 'print', 'University Printing Office',
   'Print, copy and bind your documents at the Library Print Hub.',
   'photo-1612815154858-60aa4c59eaa6', 'LIBRARY', '08:00', '17:00', 15, 4),
  ('bookstore', 'catalog', 'University Bookstore & Stationery',
   'Textbooks, lab manuals and everything for your desk.',
   'photo-1762275193981-6fcbd5343c88', 'LIBRARY', '08:00', '17:00', 5, 5)
) as s (slug, kind, name, description, photo, building_id, opens_at, closes_at, avg_prep_minutes, sort_order);

insert into public.menu_categories (store_id, name, sort_order)
select s.id, c.name, c.sort_order
from (values
  ('ua-cafeteria', 'Lebanese Breakfast', 1),
  ('ua-cafeteria', 'Plat du Jour', 2),
  ('ua-cafeteria', 'Friday Buffet', 3),
  ('ua-cafeteria', 'Sandwiches & Burgers', 4),
  ('ua-cafeteria', 'Healthy & Fitness', 5),
  ('ua-cafeteria', 'Desserts & Pastries', 6),
  ('ua-cafeteria', 'Beverages', 7),
  ('ua-cafeteria', 'Snacks', 8),
  ('mini-market', 'Tech Accessories', 1),
  ('mini-market', 'Daily Essentials', 2),
  ('pharmacy', 'OTC Medications & First Aid', 1),
  ('pharmacy', 'Women''s Care & Beauty', 2),
  ('bookstore', 'Textbooks & Lab Manuals', 1),
  ('bookstore', 'Stationery', 2)
) as c (store_slug, name, sort_order)
join public.stores s on s.slug = c.store_slug;

-- Food and drinks: with nutrition facts (kcal, protein g, carbs g, fat g).
insert into public.menu_items
  (store_id, category_id, name, description, image_url, price_usd, calories, protein_g, carbs_g, fat_g, served_on_isodow, sort_order)
select s.id, c.id, i.name, i.description,
       'https://images.unsplash.com/' || i.photo || '?w=800&q=80&auto=format&fit=crop',
       i.price_usd, i.calories, i.protein_g, i.carbs_g, i.fat_g, i.served_on_isodow, i.sort_order
from (values
  ('Lebanese Breakfast', 'Zaatar Manousheh', 'Thyme, sumac and sesame with olive oil on fresh dough.', 'photo-1772758632889-b3518f24a4a7', 2.00, 450, 9.0, 55.0, 21.0, null::smallint, 1),
  ('Lebanese Breakfast', 'Zaatar Manousheh with Extra Veggies', 'Zaatar manousheh topped with tomato, cucumber, mint and olives.', 'photo-1763637674539-5ef67d4a4506', 2.50, 490, 10.0, 60.0, 22.0, null, 2),
  ('Lebanese Breakfast', 'Cheese Akawi Manousheh', 'Melted akawi cheese on thin baked dough.', 'photo-1732223229355-95a1433404bf', 3.00, 580, 24.0, 52.0, 30.0, null, 3),
  ('Lebanese Breakfast', 'Jebneh w Zaatar Cocktail', 'Half zaatar, half akawi cheese.', 'photo-1710444448935-48ece3b2bd8a', 2.75, 520, 17.0, 53.0, 26.0, null, 4),
  ('Lebanese Breakfast', 'Kishk Manousheh', 'Kishk with tomato, onion and sesame.', 'photo-1640625314547-aee9a7696589', 2.75, 480, 14.0, 62.0, 19.0, null, 5),
  ('Lebanese Breakfast', 'Lahme B''Ajeen', 'Thin dough with spiced minced beef, tomato and pine nuts.', 'photo-1777891257696-29f0d175f236', 3.50, 520, 22.0, 50.0, 25.0, null, 6),
  ('Lebanese Breakfast', 'Knefeh Kaak (Beiruti Style)', 'Warm sweet-cheese knefeh in sesame kaak with syrup.', 'photo-1778447830669-8fe9626ed738', 4.00, 650, 15.0, 80.0, 30.0, null, 7),
  ('Lebanese Breakfast', 'Labneh & Veggies Wrap', 'Labneh, cucumber, tomato, mint and olives in markouk bread.', 'photo-1778168199427-4e839943d20f', 2.50, 380, 13.0, 45.0, 16.0, null, 8),
  ('Lebanese Breakfast', 'Boiled Eggs & Halloumi Plate', 'Two boiled eggs, grilled halloumi, fresh vegetables and pita.', 'photo-1553649504-60af7754bf35', 4.00, 520, 32.0, 30.0, 30.0, null, 9),

  ('Plat du Jour', 'Moghrabieh with Chicken & Chickpeas', 'Monday: pearl couscous with chicken, chickpeas, onions and caraway.', 'photo-1778850790390-c1ba244fbc85', 6.50, 720, 42.0, 85.0, 22.0, 1, 1),
  ('Plat du Jour', 'Kafta bil Sanieh with Vermicelli Rice', 'Tuesday: baked kafta with potatoes and tomato, with vermicelli rice.', 'photo-1777716003985-68fed08d0c7e', 6.50, 820, 38.0, 80.0, 38.0, 2, 2),
  ('Plat du Jour', 'Sayadieh Fish with Caramelized Onion Rice & Tahini', 'Wednesday: spiced fish on caramelized onion rice with tarator.', 'photo-1665332195309-9d75071138f0', 7.50, 760, 40.0, 82.0, 28.0, 3, 3),
  ('Plat du Jour', 'Chicken Freekeh', 'Thursday: smoked green wheat with chicken, nuts and warm spices.', 'photo-1516714435131-44d6b64dc6a2', 6.50, 700, 42.0, 75.0, 24.0, 4, 4),
  ('Plat du Jour', 'Bazella w Riz', 'Thursday: pea and carrot stew with beef, with vermicelli rice.', 'photo-1615865417491-9941019fbc00', 5.50, 650, 28.0, 90.0, 18.0, 4, 5),

  ('Friday Buffet', 'Lebanese Mezze & Grill Buffet Box', 'Hummus, moutabbal, tabbouleh, fattoush, kibbeh, shish tawook, kafta and fries.', 'photo-1786174045055-1eb50942e273', 9.00, 1150, 58.0, 105.0, 55.0, 5, 1),
  ('Friday Buffet', 'Vegetarian Buffet Box', 'Hummus, moutabbal, tabbouleh, fattoush, falafel, grilled vegetables and fries.', 'photo-1743674453093-592bed88018e', 7.00, 920, 26.0, 115.0, 40.0, 5, 2),

  ('Sandwiches & Burgers', 'Malak-Style Tawook Sandwich', 'Grilled chicken with garlic toum, coleslaw, fries and pickles.', 'photo-1719282431723-9d0f4370d4bc', 4.50, 680, 35.0, 70.0, 28.0, null, 1),
  ('Sandwiches & Burgers', 'Shawarma Djej Wrap', 'Chicken shawarma with toum, pickles and fries.', 'photo-1719282431565-3b30bb7d2658', 4.00, 620, 32.0, 62.0, 27.0, null, 2),
  ('Sandwiches & Burgers', 'Shawarma Lahme Wrap', 'Beef shawarma with tarator, tomato, onion and parsley.', 'photo-1676300187013-7540d4e9440d', 4.50, 640, 33.0, 55.0, 31.0, null, 3),
  ('Sandwiches & Burgers', 'Fajita Sub', 'Chicken fajita with peppers, onions and cheese in a sub roll.', 'photo-1509722747041-616f39b57569', 5.00, 720, 40.0, 68.0, 30.0, null, 4),
  ('Sandwiches & Burgers', 'Francisco Sub', 'Chicken, mushrooms, corn, cheese and mayo in a sub roll.', 'photo-1554433607-66b5efe9d304', 5.00, 760, 38.0, 70.0, 35.0, null, 5),
  ('Sandwiches & Burgers', 'Crispy Chicken Wrap', 'Crispy chicken, lettuce, pickles and garlic mayo.', 'photo-1626700051175-6818013e1d4f', 4.50, 700, 30.0, 65.0, 34.0, null, 6),
  ('Sandwiches & Burgers', 'Classic Lebanese Burger', 'Beef patty with coleslaw and fries inside the bun.', 'photo-1561758033-d89a9ad46330', 5.50, 850, 36.0, 75.0, 44.0, null, 7),
  ('Sandwiches & Burgers', 'Halloumi Pesto Ciabatta', 'Grilled halloumi, pesto, tomato and rocket on ciabatta.', 'photo-1553909489-cd47e0907980', 4.50, 610, 24.0, 55.0, 32.0, null, 8),

  ('Healthy & Fitness', 'Grilled Tawook Plate with Baked Potato & Steamed Veggies', 'Grilled chicken breast, baked potato and steamed vegetables.', 'photo-1705359573325-f2006d5e459f', 7.00, 560, 50.0, 48.0, 14.0, null, 1),
  ('Healthy & Fitness', 'Quinoa Tabbouleh & Grilled Chicken Bowl', 'Quinoa tabbouleh with grilled chicken and lemon dressing.', 'photo-1623428187969-5da2dcea5ebf', 7.50, 540, 42.0, 50.0, 16.0, null, 2),
  ('Healthy & Fitness', 'Tuna Avocado Salad', 'Tuna, avocado, greens, cherry tomatoes and lemon dressing.', 'photo-1604909052743-94e838986d24', 6.50, 470, 35.0, 15.0, 30.0, null, 3),
  ('Healthy & Fitness', 'High-Protein Dark Chocolate & Peanut Butter Crepe', 'Protein crepe with dark chocolate and peanut butter.', 'photo-1734056650036-7002ede7b8f8', 4.50, 520, 32.0, 48.0, 22.0, null, 4),
  ('Healthy & Fitness', 'Oats & Whey Protein Pancakes', 'Oat and whey pancakes with berries and honey.', 'photo-1528207776546-365bb710ee93', 5.00, 480, 34.0, 58.0, 11.0, null, 5),

  ('Desserts & Pastries', 'Osmaliyeh Cup', 'Crispy kataifi with ashta cream, pistachios and syrup.', 'photo-1778447812923-88a9e3e6b567', 3.50, 430, 8.0, 52.0, 21.0, null, 1),
  ('Desserts & Pastries', 'Riz bi Haleeb', 'Lebanese rice pudding with orange blossom.', 'photo-1606728099646-68d5a0a4d423', 2.50, 260, 7.0, 45.0, 6.0, null, 2),
  ('Desserts & Pastries', 'Mhallabieh', 'Milk pudding with rose water and pistachios.', 'photo-1702728109878-c61a98d80491', 2.50, 240, 7.0, 38.0, 7.0, null, 3),
  ('Desserts & Pastries', 'Dark Chocolate Muffin', 'Moist dark chocolate muffin.', 'photo-1616151030755-76f6cd987a06', 2.00, 420, 6.0, 52.0, 21.0, null, 4),
  ('Desserts & Pastries', 'Zaatar Croissant', 'Butter croissant filled with zaatar.', 'photo-1691480162735-9b91238080f6', 1.75, 310, 6.0, 32.0, 18.0, null, 5),
  ('Desserts & Pastries', 'Chocolate Croissant', 'Butter croissant with chocolate filling.', 'photo-1613929231151-d7571591259e', 2.00, 360, 6.0, 38.0, 20.0, null, 6),
  ('Desserts & Pastries', 'Cheese Croissant', 'Butter croissant with akawi and kashkaval.', 'photo-1623334044303-241021148842', 2.00, 350, 11.0, 30.0, 21.0, null, 7),
  ('Desserts & Pastries', 'Lazy Cake', 'No-bake chocolate biscuit cake.', 'photo-1517427294546-5aa121f68e8a', 2.50, 450, 6.0, 50.0, 26.0, null, 8),

  ('Beverages', 'Rim Water 500ml', 'Still mineral water.', 'photo-1616118132534-381148898bb4', 0.50, 0, 0.0, 0.0, 0.0, null, 1),
  ('Beverages', 'Rim Water 1.5L', 'Still mineral water, large bottle.', 'photo-1561041695-d2fadf9f318c', 1.00, 0, 0.0, 0.0, 0.0, null, 2),
  ('Beverages', 'Tannourine Water 500ml', 'Still mineral water.', 'photo-1523362628745-0c100150b504', 0.50, 0, 0.0, 0.0, 0.0, null, 3),
  ('Beverages', 'Tannourine Water 1.5L', 'Still mineral water, large bottle.', 'photo-1536939459926-301728717817', 1.00, 0, 0.0, 0.0, 0.0, null, 4),
  ('Beverages', 'Pepsi', '330ml can.', 'photo-1696739696220-8d2e27465662', 1.00, 140, 0.0, 39.0, 0.0, null, 5),
  ('Beverages', 'Diet Pepsi', '330ml can, zero sugar.', 'photo-1629654613528-5d0a2e4166de', 1.00, 1, 0.0, 0.0, 0.0, null, 6),
  ('Beverages', '7Up', '330ml can.', 'photo-1717439062391-1c2932e1c051', 1.00, 140, 0.0, 38.0, 0.0, null, 7),
  ('Beverages', 'Diet 7Up', '330ml can, zero sugar.', 'photo-1717439062391-1c2932e1c051', 1.00, 5, 0.0, 1.0, 0.0, null, 8),
  ('Beverages', 'Mirinda', '330ml can, orange.', 'photo-1613216512748-39895e7e9675', 1.00, 160, 0.0, 43.0, 0.0, null, 9),
  ('Beverages', 'Fresh Orange Juice', 'Freshly squeezed, 350ml.', 'photo-1600271886742-f049cd451bba', 3.00, 160, 2.0, 37.0, 0.0, null, 10),
  ('Beverages', 'Iced Latte', 'Espresso over ice with cold milk.', 'photo-1461023058943-07fcbe16d735', 3.00, 150, 8.0, 13.0, 7.0, null, 11),
  ('Beverages', 'Lebanese Coffee', 'Cardamom coffee brewed in a rakweh.', 'photo-1774529233247-d3f34ed11994', 1.50, 10, 0.0, 1.0, 0.0, null, 12),
  ('Beverages', 'Espresso', 'Single shot.', 'photo-1511920170033-f8396924c348', 1.50, 5, 0.0, 1.0, 0.0, null, 13),
  ('Beverages', 'Whey Protein Shake - Chocolate', '30g protein, blended with milk.', 'photo-1693996045300-521e9d08cabc', 4.50, 280, 30.0, 20.0, 8.0, null, 14),
  ('Beverages', 'Whey Protein Shake - Vanilla', '30g protein, blended with milk.', 'photo-1693996045300-521e9d08cabc', 4.50, 270, 30.0, 19.0, 8.0, null, 15),
  ('Beverages', 'Whey Protein Shake - Strawberry', '30g protein, blended with milk.', 'photo-1693996045300-521e9d08cabc', 4.50, 270, 30.0, 20.0, 8.0, null, 16),

  ('Snacks', 'Master Chips Salt & Vinegar', 'Potato chips, 40g.', 'photo-1760997707695-f0b5527e5de9', 0.75, 210, 2.0, 22.0, 13.0, null, 1),
  ('Snacks', 'Master Chips Barbecue', 'Potato chips, 40g.', 'photo-1760997707695-f0b5527e5de9', 0.75, 210, 2.0, 22.0, 13.0, null, 2),
  ('Snacks', 'Master Chips Cheese', 'Potato chips, 40g.', 'photo-1760997707695-f0b5527e5de9', 0.75, 215, 3.0, 22.0, 13.0, null, 3),
  ('Snacks', 'Fantasia Chips', 'Crunchy corn snack, 40g.', 'photo-1613919113640-25732ec5e61f', 0.75, 200, 2.0, 25.0, 10.0, null, 4),
  ('Snacks', 'Unica', 'Wafer covered in milk chocolate.', 'photo-1623660053975-cf75a8be0908', 0.50, 150, 2.0, 17.0, 8.0, null, 5),
  ('Snacks', 'Gandour Tarboush', 'Marshmallow dome on a biscuit, coated in chocolate.', 'photo-1772984963856-ae3d2b33caa5', 0.50, 110, 1.0, 17.0, 4.0, null, 6),
  ('Snacks', 'Dabke', 'Chocolate-coated wafer bar.', 'photo-1610450949065-1f2841536c88', 0.50, 140, 2.0, 17.0, 7.0, null, 7),
  ('Snacks', 'Castania Mixed Roasted Nuts', 'Roasted mixed nuts, 100g.', 'photo-1543158181-1274e5362710', 2.50, 600, 20.0, 18.0, 52.0, null, 8),
  ('Snacks', 'Protein Bar', '20g protein, low sugar.', 'photo-1782861826337-e136b28b98ea', 3.00, 210, 20.0, 22.0, 7.0, null, 9)
) as i (category, name, description, photo, price_usd, calories, protein_g, carbs_g, fat_g, served_on_isodow, sort_order)
join public.stores s on s.slug = 'ua-cafeteria'
join public.menu_categories c on c.store_id = s.id and c.name = i.category;

-- Non-food items: no nutrition facts.
insert into public.menu_items (store_id, category_id, name, description, image_url, price_usd, sort_order)
select s.id, c.id, i.name, i.description,
       'https://images.unsplash.com/' || i.photo || '?w=800&q=80&auto=format&fit=crop',
       i.price_usd, i.sort_order
from (values
  ('mini-market', 'Tech Accessories', 'Anker 20W USB-C Fast Charger', 'Compact wall charger for phones and tablets.', 'photo-1731616103600-3fe7ccdc5a59', 18.00, 1),
  ('mini-market', 'Tech Accessories', 'Baseus 30W USB-C Fast Charger', 'Fast charging for phones, tablets and small laptops.', 'photo-1557767382-97b28f5488e7', 22.00, 2),
  ('mini-market', 'Tech Accessories', 'Braided USB-C to USB-C Cable (1m)', '60W braided charging and data cable.', 'photo-1572721546624-05bf65ad7679', 8.00, 3),
  ('mini-market', 'Tech Accessories', 'Braided USB-C to Lightning Cable (1m)', 'Braided fast-charging cable for iPhone.', 'photo-1492107376256-4026437926cd', 10.00, 4),
  ('mini-market', 'Tech Accessories', 'Anker 10,000mAh Powerbank', 'Slim powerbank with USB-C fast charging.', 'photo-1566554738544-d962991c3fee', 25.00, 5),
  ('mini-market', 'Tech Accessories', 'Baseus 20,000mAh Powerbank', 'High-capacity powerbank with two USB ports.', 'photo-1585995603413-eb35b5f4a50b', 35.00, 6),
  ('mini-market', 'Tech Accessories', 'Samsung Wired Earphones (USB-C)', 'In-ear earphones with microphone.', 'photo-1742570922875-e5a60e950307', 12.00, 7),
  ('mini-market', 'Tech Accessories', 'Wired Earphones (3.5mm)', 'In-ear earphones with microphone.', 'photo-1533379007656-3a10925da2e2', 8.00, 8),
  ('mini-market', 'Tech Accessories', 'JBL Wireless Earbuds', 'True wireless earbuds with charging case.', 'photo-1590658268037-6bf12165a8df', 45.00, 9),
  ('mini-market', 'Tech Accessories', 'USB Flash Drive 32GB', 'USB 3.0 flash drive.', 'photo-1587145820098-23e484e69816', 7.00, 10),
  ('mini-market', 'Tech Accessories', 'USB Flash Drive 64GB', 'USB 3.0 flash drive.', 'photo-1551818014-7c8ace9c1b5c', 10.00, 11),
  ('mini-market', 'Tech Accessories', 'USB Flash Drive 128GB', 'USB 3.0 flash drive.', 'photo-1477949331575-2763034b5fb5', 16.00, 12),
  ('mini-market', 'Tech Accessories', 'Laptop Sleeve (14")', 'Padded sleeve for laptops up to 14 inches.', 'photo-1763034179057-acad3a072568', 15.00, 13),
  ('mini-market', 'Daily Essentials', 'Pocket Tissues (Pack of 10)', 'Soft 3-ply pocket tissues.', 'photo-1609840112990-4265448268d1', 1.00, 1),
  ('mini-market', 'Daily Essentials', 'Wet Wipes', 'Pack of 20 refreshing wipes.', 'photo-1584743578805-d7991ca2d5d4', 1.50, 2),
  ('mini-market', 'Daily Essentials', 'Hand Sanitizer (100ml)', '70% alcohol gel.', 'photo-1608564348103-2b78891150cf', 2.00, 3),
  ('mini-market', 'Daily Essentials', 'Compact Umbrella', 'Folding umbrella for Zahle''s rainy days.', 'photo-1499678450342-29ebee16d1ab', 8.00, 4),
  ('mini-market', 'Daily Essentials', 'Reusable Water Bottle (750ml)', 'Insulated stainless steel bottle.', 'photo-1762681206108-ce20fc3cf7c2', 6.00, 5),
  ('mini-market', 'Daily Essentials', 'Mini Sewing Kit', 'Needles, thread and buttons for quick fixes.', 'photo-1578353022142-09264fd64295', 3.00, 6),
  ('mini-market', 'Daily Essentials', 'Breath Mints', 'Sugar-free mints.', 'photo-1629431136420-23bbe56141a5', 1.00, 7),
  ('mini-market', 'Daily Essentials', 'Chewing Gum', 'Sugar-free spearmint gum.', 'photo-1629431136420-23bbe56141a5', 0.75, 8),

  ('pharmacy', 'OTC Medications & First Aid', 'Panadol Extra (24 Tablets)', 'Paracetamol with caffeine for headaches and pain.', 'photo-1631549916768-4119b2e5f926', 4.00, 1),
  ('pharmacy', 'OTC Medications & First Aid', 'Panadol Advance (24 Tablets)', 'Fast-absorbing paracetamol.', 'photo-1761361414308-b1b683d1f33a', 3.50, 2),
  ('pharmacy', 'OTC Medications & First Aid', 'Advil 200mg (24 Tablets)', 'Ibuprofen for pain and fever.', 'photo-1607619056574-7b8d3ee536b2', 5.00, 3),
  ('pharmacy', 'OTC Medications & First Aid', 'Brufen 400mg (30 Tablets)', 'Ibuprofen for pain and inflammation.', 'photo-1778036086681-17b229d095a4', 4.50, 4),
  ('pharmacy', 'OTC Medications & First Aid', 'Strepsils Lozenges (16)', 'Soothing throat lozenges.', 'photo-1566710601154-5e04b1a63536', 4.00, 5),
  ('pharmacy', 'OTC Medications & First Aid', 'Claritin 10mg (10 Tablets)', 'Non-drowsy allergy relief.', 'photo-1628602041431-5ee129400ba2', 6.00, 6),
  ('pharmacy', 'OTC Medications & First Aid', 'Band-Aids (Pack of 20)', 'Assorted adhesive bandages.', 'photo-1609840534277-88833ef3ddeb', 2.50, 7),
  ('pharmacy', 'OTC Medications & First Aid', 'Antiseptic Spray', 'Cleans minor cuts and scrapes.', 'photo-1624638760852-8ede1666ab07', 4.00, 8),
  ('pharmacy', 'OTC Medications & First Aid', 'Instant Ice Pack', 'Squeeze to activate; for bumps and sprains.', 'photo-1590430752967-d0e116909be1', 3.00, 9),
  ('pharmacy', 'OTC Medications & First Aid', 'Lubricating Eye Drops', 'Relief for dry, tired eyes.', 'photo-1750125625145-7be950011e4c', 6.00, 10),
  ('pharmacy', 'OTC Medications & First Aid', 'Vitamin C & Zinc (20 Effervescent)', 'Daily immune support.', 'photo-1707129785947-ddc627a8bab9', 7.00, 11),
  ('pharmacy', 'Women''s Care & Beauty', 'Always Pads - Day', 'Ultra-thin day pads.', 'photo-1764312270936-adb508140a6d', 3.50, 1),
  ('pharmacy', 'Women''s Care & Beauty', 'Always Pads - Night', 'Extra-long night pads.', 'photo-1764312270936-adb508140a6d', 4.00, 2),
  ('pharmacy', 'Women''s Care & Beauty', 'Private Pads - Day', 'Ultra-thin day pads.', 'photo-1764312270936-adb508140a6d', 3.00, 3),
  ('pharmacy', 'Women''s Care & Beauty', 'Private Pads - Night', 'Extra-long night pads.', 'photo-1764312270936-adb508140a6d', 3.50, 4),
  ('pharmacy', 'Women''s Care & Beauty', 'Tampons (Regular, 16)', 'Regular absorbency tampons.', 'photo-1786413757804-ea56e646fc44', 5.00, 5),
  ('pharmacy', 'Women''s Care & Beauty', 'Pain Relief Heat Patches (3)', 'Self-heating patches for cramps and back pain.', 'photo-1782835430497-19223e7432cc', 4.00, 6),
  ('pharmacy', 'Women''s Care & Beauty', 'Lip Balm', 'Moisturizing lip balm.', 'photo-1666594171486-858f82f5b191', 3.00, 7),
  ('pharmacy', 'Women''s Care & Beauty', 'Hand Cream (50ml)', 'Non-greasy hand cream.', 'photo-1619451427882-6aaaded0cc61', 4.00, 8),
  ('pharmacy', 'Women''s Care & Beauty', 'Compact Mirror', 'Pocket-size double mirror.', 'photo-1737016765829-5f8e43b2cbe3', 3.00, 9),
  ('pharmacy', 'Women''s Care & Beauty', 'Hair Ties & Clips Set', 'Elastic hair ties and claw clips.', 'photo-1701559459709-423baf04e60f', 2.00, 10),
  ('pharmacy', 'Women''s Care & Beauty', 'Travel-Size Concealer', 'Light coverage concealer.', 'photo-1522335789203-aabd1fc54bc9', 7.00, 11),
  ('pharmacy', 'Women''s Care & Beauty', 'Travel-Size Mascara', 'Lengthening mascara.', 'photo-1585687635785-994bda55c78e', 8.00, 12),
  ('pharmacy', 'Women''s Care & Beauty', 'Travel-Size Blush', 'Pressed powder blush.', 'photo-1560130055-e3306e04884b', 8.00, 13),

  ('bookstore', 'Textbooks & Lab Manuals', 'Calculus I - Engineering Textbook', 'Core first-year engineering mathematics textbook.', 'photo-1610116306796-6fea9f4fae38', 30.00, 1),
  ('bookstore', 'Textbooks & Lab Manuals', 'Data Structures - Computer Science Textbook', 'Data structures and algorithms course textbook.', 'photo-1495446815901-a7297e633e8d', 32.00, 2),
  ('bookstore', 'Textbooks & Lab Manuals', 'Principles of Management - Business Textbook', 'Introductory management course textbook.', 'photo-1457369804613-52c61a468e7d', 28.00, 3),
  ('bookstore', 'Textbooks & Lab Manuals', 'Electric Circuits - Engineering Lab Manual', 'Lab sheets for the circuits course.', 'photo-1612367980327-7454a7276aa7', 8.00, 4),
  ('bookstore', 'Textbooks & Lab Manuals', 'Programming I - CS Lab Manual', 'Lab exercises for Programming I.', 'photo-1620275765334-4ed948bb4502', 6.00, 5),
  ('bookstore', 'Stationery', 'A4 Lined Notebook (100 Sheets)', 'Spiral-bound A4 lined notebook.', 'photo-1772408195534-8a080196dd51', 3.00, 1),
  ('bookstore', 'Stationery', 'Grid Engineering Pad', 'A4 5mm grid pad for drawings and calculations.', 'photo-1773848801744-8479aff48b10', 4.00, 2),
  ('bookstore', 'Stationery', 'Sticky Notes', '3x3 inch notes, 100 sheets.', 'photo-1580934174026-8142803ebb5b', 1.50, 3),
  ('bookstore', 'Stationery', 'Index Cards (100)', 'Ruled 3x5 inch revision cards.', 'photo-1769794370964-78412732f1cd', 1.50, 4),
  ('bookstore', 'Stationery', 'Blue Pen', 'Ballpoint pen, 1.0mm.', 'photo-1553101568-34bd00376c40', 0.50, 5),
  ('bookstore', 'Stationery', 'Black Pen', 'Ballpoint pen, 1.0mm.', 'photo-1672611492365-286b9bb1c2db', 0.50, 6),
  ('bookstore', 'Stationery', 'Red Pen', 'Ballpoint pen, 1.0mm.', 'photo-1611619899256-5e61d4c46df9', 0.50, 7),
  ('bookstore', 'Stationery', 'Mechanical Pencil (0.5mm)', 'With eraser and lead refills.', 'photo-1713566770925-becef7cbdd92', 1.50, 8),
  ('bookstore', 'Stationery', 'Pastel Highlighters (6)', 'Six pastel colours.', 'photo-1771868421764-a3de7fd9c4c1', 5.00, 9),
  ('bookstore', 'Stationery', 'Scientific Calculator', 'Exam-approved scientific calculator.', 'photo-1648201637025-1c77b9be3013', 22.00, 10),
  ('bookstore', 'Stationery', 'Document Folder', 'A4 plastic folder with snap button.', 'photo-1768158989131-64cbff67f292', 1.00, 11),
  ('bookstore', 'Stationery', 'Ring Binder (A4)', 'Two-ring A4 binder.', 'photo-1544396821-4dd40b938ad3', 3.00, 12)
) as i (store_slug, category, name, description, photo, price_usd, sort_order)
join public.stores s on s.slug = i.store_slug
join public.menu_categories c on c.store_id = s.id and c.name = i.category;
