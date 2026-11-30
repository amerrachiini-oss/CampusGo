# CLAUDE.md — CampusGo (Université Antonine - Zahle/Ablah Campus)

> **Instructions for Claude Code:** Read this entire specification carefully before scaffolding, planning, or writing code. This document merges the official academic project brief (`PROG421-EC10`) with custom product requirements, overriding any PDF constraints where explicitly noted (e.g., replacing local JSON mock storage with a real, indexed database capable of handling 500 concurrent users).
>
> **Action Required on First Read:** Before generating the full codebase, briefly summarize your architectural plan and **brainstorm any remaining edge cases, UI/UX flows, or missing Lebanese campus features** with the user to confirm final alignment, then proceed rapidly with development.

---

## 1. Development Skill & Engineering Standards (`development.md`)

When building **CampusGo**, adhere strictly to the following senior full-stack mobile engineering standards:

### 1.1 Tech Stack & Architecture
* **Mobile Frontend:** React Native (Expo SDK 52+) with TypeScript (`strict: true`).
* **Navigation:** React Navigation v7 (Bottom Tabs + Native Stack Navigators) with role-based routing (`Student/Staff Flow` vs. `Driver Flow` vs. `Auth Flow`).
* **State & Data Fetching:** TanStack Query (React Query) for caching, optimistic updates, and fast UI responsiveness + Zustand for lightweight local UI state (active cart, currency toggle `USD` / `L.L.`).
* **Lists & Performance:** Every scrollable list (stores, menu items, orders, notifications) **must** use `FlatList` or `@shopify/flash-list` with proper `keyExtractor`, `memo`, and image caching (`expo-image`) to guarantee zero lag.
* **Backend & Real-Time Database (PDF Override):**
  * *Override Note:* The PDF mentions local JSON/AsyncStorage, **which is explicitly overridden**. Use a real production-grade backend: **Supabase (PostgreSQL + Realtime + Auth + Storage)** or **Node.js/Express + PostgreSQL + Prisma + Socket.io** with connection pooling (PgBouncer) to support **500+ concurrent users** clicking simultaneously without race conditions or deadlocks.
  * **Strict Database Indexing & Concurrency:** Implement B-Tree and composite indexes on high-traffic queries (`store_id`, `user_id`, `driver_id`, `order_status`, `is_available`, `created_at`). Use row-level locking (`SELECT ... FOR UPDATE SKIP LOCKED`) when assigning the nearest available driver so two simultaneous orders never double-book the same driver.

### 1.2 Code Quality & UI/UX Execution
* **Toters-Inspired Lebanese UX:** Clean, modern, high-contrast card layouts, sticky category tabs, instant search/filtering, skeleton loaders, haptic feedback (`expo-haptics`), and floating active-order tracking pills at the bottom of the screen.
* **No Placeholder/Broken Assets:** Every single store and menu item must have a valid, high-resolution, curated food/product image URL (e.g., Unsplash curated photography or seeded Supabase Storage assets).
* **Atomic Modularity:** Organize code cleanly into `/src/screens`, `/src/components`, `/src/navigation`, `/src/store`, `/src/services`, `/src/types`, and `/src/utils`.

---

## 2. Project Overview & Core Vision

* **Project Name:** CampusGo — Université Antonine (Ablah / Zahle Campus) Delivery & Campus Services Super-App
* **Academic Context:** Mobile Development (`PROG421-EC10`), Faculty of Engineering, Department of Technology in Computer Science.
* **Inspiration:** **Toters** (Lebanon's leading on-demand delivery app), localized specifically for the **Université Antonine (UA) Ablah Campus** ecosystem.
* **Core Purpose:** Students and staff often have short class breaks (15–45 mins) and cannot leave classrooms or labs. CampusGo connects students, faculty/staff, campus stores, and student/campus delivery drivers on a hyper-local indoor/outdoor campus map.

---

## 3. Non-Negotiable Performance & Business Metrics

1. **500 Concurrent Users:** Architecture and database queries must handle 500 users tapping "Place Order" or refreshing menus simultaneously with sub-200ms API response times.
2. **Speed & Responsiveness:** Instant screen transitions, optimistic UI updates, and indexed database lookups.
3. **Database-First Storage:** All stores, menus, prices, nutrition facts, users, wallets, transactions, driver statuses, ratings, and orders live in a relational database with proper indexing (no static JSON file storage).
4. **Single-Store Cart Rule:** A cart can only contain items from **one store at a time**. Attempting to add an item from a different store prompts a confirmation modal: *"Your cart contains items from [Store A]. Clear cart and add item from [Store B]?"*
5. **5-Star Driver Rating System:** Users rate drivers strictly on a **1 to 5 stars** scale (+ optional quick tags/comment) after delivery.
6. **Smart Driver Auto-Assignment & Reassignment:**
   * System automatically assigns the **nearest available driver** (`is_available = true`) based on campus zone/building proximity to the pickup store.
   * **User Choice Override:** If the student/staff member wishes, they have an option on the tracking/checkout screen to **request a different available driver** ("Change Driver").
7. **Dual Currency (`USD` & `L.L.`) + Points:** Every item displays pricing in **USD (`$`)**, **Lebanese Lira (`L.L.`)** (configurable exchange rate, e.g., `$1 = 89,500 L.L.`), and **Loyalty Points**.

---

## 4. User Roles, Authentication & Onboarding

### 4.1 Student & Staff Auth
* **Login:** University email (`@ua.edu.lb` validation) + password.
* **Sign-Up:** Full Name, Role (`Student` or `Staff`), University ID, Faculty (Engineering, Business, Public Health, etc.), Phone Number (`+961 ...`), Birth Date (for automated birthday notification rewards!), and Password.
* **Welcome Bonus:** New users receive **500 Welcome Points** immediately upon sign-up.

### 4.2 Driver Auth & Application ("Apply / Refer a Driver")
* **Driver Login:** Pre-approved drivers sign in with their driver email & password to enter the **Driver Dashboard**.
* **Driver Sign-Up / Application Form:** Accessible from **two places**:
  1. On the **Login / Sign-Up screen** ("Apply to become a Campus Driver").
  2. Inside the **Student/Staff App Navigation / Profile** via a dedicated **"Apply / Refer a Driver"** icon.
* **Application Fields:** Full Name, University ID, Phone Number, Availability Schedule (class free slots), Transport Mode (On-Foot / Electric Scooter / Campus Cart), ID/Student Card verification upload, and referral code (if referred by a friend).

---

## 5. Campus Stores & Complete Lebanese Catalog

Every store features: **Title, Description, Logo/Banner, Live Open/Closed Badge (based on campus hours), Average Prep Time**, and categorized menu items with **Image, Name, Description, Nutrition Facts (Calories, Protein, Carbs, Fats), Price in USD, Price in L.L., and Price in Points**.

### Store 1: UA Cafeteria & Bakery (The Complete Lebanese Food Hub)
*Since this is the sole food provider on campus, it must showcase authentic Lebanese variety inspired by top Lebanese eateries on Toters (e.g., Zaatar w Zeit, Roadster Diner, Malak el Tawouk, Kababji, Wooden Bakery):*
* **Lebanese Breakfast (Manakish & Morning):**
  * Zaatar Manousheh (Regular / Extra Veggies), Cheese Akawi Manousheh, Jebneh w Zaatar Cocktail, Kishk Manousheh, Lahme B'Ajeen, Knefeh Kaak (Beiruti style), Labneh & Veggies Wrap, Boiled Eggs & Halloumi Plate.
* **Daily *Plat du Jour* (Rotating Mon–Thu Lunch Specials):**
  * *Monday:* Moghrabieh with Chicken & Chickpeas.
  * *Tuesday:* Kafta bil Sanieh with Vermicelli Rice.
  * *Wednesday:* Sayadieh Fish with Caramelized Onion Rice & Tahini.
  * *Thursday:* Chicken Freekeh / Bazella w Riz.
* **Friday Open Buffet Plates:**
  * *Friday Special:* Lebanese Mezze & Grill Buffet Box (Hummus, Moutabbal, Tabbouleh, Fattoush, Kibbeh, Shish Tawook, Kafta, Fries) + Vegetarian Buffet Box.
* **Non-Changing Sandwiches & Burgers (Lebanese Classics):**
  * Malak-Style Tawook Sandwich (garlic, coleslaw, fries, pickles), Shawarma Djej / Lahme Wrap, Fajita Sub, Francisco Sub, Crispy Chicken Wrap, Classic Lebanese Burger (coleslaw & fries inside), Halloumi Pesto Ciabatta.
* **Healthy & Fitness Menu:**
  * Grilled Tawook Plate with Baked Potato & Steamed Veggies, Quinoa Tabbouleh & Grilled Chicken Bowl, Tuna Avocado Salad, High-Protein Dark Chocolate & Peanut Butter Crepe, Oats & Whey Protein Pancakes.
* **Desserts & Pastries:**
  * Osmaliyeh Cup, Rice Pudding (Mhallabieh / Riz bi Haleeb), Dark Chocolate Muffin, Croissant (Zaatar / Chocolate / Cheese), Lazy Cake.
* **Beverages, Water & Protein Shakes:**
  * Rim / Tannourine Water (500ml / 1.5L), Soft Drinks (Pepsi, Diet Pepsi, 7Up, Diet 7Up, Mirinda), Fresh Orange Juice, Iced Latte, Lebanese Coffee / Espresso, Whey Protein Shakes (Chocolate, Vanilla, Strawberry — 30g protein).
* **Snacks (Savory & Sweet):**
  * Master Chips (Salt & Vinegar, Barbecue, Cheese), Fantasia Chips, Unica, Gandour Tarboush, Dabke, Mixed Roasted Nuts (Castania), Protein Bars.

### Store 2: Campus Mini-Market & Tech Corner *(Non-Food Essentials)*
* **Mobile & Tech Accessories (Reliable Brands: Anker, Baseus, Apple, Samsung, JBL):**
  * Fast Chargers (20W / 30W USB-C Adapters), Braided Lightning & USB-C Cables, 10,000mAh & 20,000mAh Powerbanks, Wired Earphones (USB-C / 3.5mm), Wireless Earbuds, USB Flash Drives (32GB / 64GB / 128GB), Laptop Sleeves.
* **Daily Campus Essentials:**
  * Tissues, Wet Wipes, Hand Sanitizer, Umbrella, Reusable Water Bottles, Mini Sewing Kit, Breath Mints/Gum.

### Store 3: Campus Pharmacy & Nursing Station
* **On-Duty Nurses Info:** Displays available campus nurses on shift for basic consultations.
* **OTC Medications & First Aid:**
  * Panadol Extra / Advance, Advil / Brufen, Strepsils Lozenges, Allergy Relief (Claritin), Band-Aids, Antiseptic Spray, Ice Packs, Eye Drops, Vitamin C & Zinc.
* **Women's Care & Beauty Section:**
  * Sanitary Pads (Always / Private — Day & Night packs), Tampons, Pain Relief Heat Patches, Lip Balm, Hand Cream, Compact Mirror, Hair Ties/Clips, Travel-size Concealer/Mascara/Blush essentials.

### Store 4: University Printing Office (Library Print Hub)
* **Interactive Print Job Builder (from PDF Screen 4):**
  * Document Upload (simulated file picker with document title).
  * Configuration: Number of pages (`1–200`), Number of copies (`> 0`), Color mode (`B&W $0.05/page` vs. `Color $0.25/page`), Sides (`Single-sided` vs. `Double-sided`), Binding (`None $0.00`, `Staple $0.25`, `Spiral +$1.50`).
  * Live price calculator updating in real time in USD, L.L., and Points, adding directly to the Printing Office cart.

### Store 5: University Bookstore & Stationery
* **Academic Supplies:**
  * Course Textbooks & Lab Manuals (Engineering, CS, Business), A4 Lined Notebooks, Grid Engineering Pads, Sticky Notes, Index Cards, Blue/Black/Red Pens, Mechanical Pencils, Pastel Highlighters, Scientific Calculators, Folders & Binders.

---

## 6. Two Special Campus Peer/Runner Services

Accessible directly from the Home Screen alongside the stores:

### 6.1 Service A: Campus Lost & Found Runner
* **Use Case:** Student/staff forgot an item (laptop charger, notebook, keys, jacket) in a previous classroom or cafeteria.
* **Flow:** User enters Item Description, Last Seen Building/Room/Spot, and Destination Building/Room. Nearest available driver goes to verify/retrieve the item and delivers it to the user's current classroom.

### 6.2 Service B: Campus Point-to-Point Courier ("Send Stuff Inside Campus")
* **Use Case:** Send a lab kit, signed document, USB drive, or book from Building A (e.g., Dean's Office) to Building C (e.g., Electronics Lab) without leaving class.
* **Flow:**
  1. Select **Pickup Building, Floor & Room** + Sender Contact.
  2. Select **Drop-off Building, Floor & Room** + Receiver Contact.
  3. Describe items & select **Quantity/Weight Tier** (Small envelope, Medium bag, Heavy box).
  4. **Dynamic Fair Pricing Engine:** Automatically calculates fee based on **2 factors**:
     $$\text{Price} = \text{Base Fee } (\$0.50) + (\text{Campus Zone Distance Factor} \times \$0.25) + (\text{Item Volume/Count Factor} \times \$0.25)$$
  5. Dispatches the **nearest available driver** to the Pickup location.

---

## 7. Wallet, Payments, Points & Gamified Badging System

### 7.1 Three Payment Methods
1. **Cash on Delivery (COD):** Pay in USD or L.L. directly to the driver upon classroom arrival.
2. **Campus Wallet (Dual-Currency):** Holds separate or unified balances in **USD (`$`)** and **Lebanese Lira (`L.L.`)**.
   * **Top-Up Methods:** Add funds via **Credit/Debit Card** (tokenized/PCI-compliant input form: Cardholder Name, Card Number, Expiry, CVV with validation) OR **Whish Money** (phone number + transfer reference/simulated API flow).
3. **Loyalty Points:** Redeem accumulated points to pay for entire items or orders.

### 7.2 Points & Badging Economy (Brainstormed & Balanced)
* **Earning Rules:**
  * Sign-up Bonus: **+500 pts**
  * Every `$1.00` spent (or `89,500 L.L.`): **+50 pts**
  * Rating a driver (5-star review): **+20 pts**
  * Referring a friend / new driver: **+300 pts**
  * Birthday Bonus: **+500 pts**
* **Redemption Value:** `1,000 pts = $1.00` (`89,500 L.L.`) discount or direct item purchase (e.g., Coffee = `1,500 pts`, Zaatar Manousheh = `2,000 pts`, Tawook Sandwich = `4,500 pts`).
* **Tiered Badges (Displayed on User Profile):**
  1. **Campus Rookie** (`0 – 4 orders`): Welcome badge.
  2. **Break-Time Regular** (`5 – 14 orders`): Unlocks `5%` bonus points on orders.
  3. **Ablah Explorer** (`15 – 29 orders`): Ordered from at least 3 different campus stores; unlocks 1 free delivery voucher/month.
  4. **Dean's List Foodie** (`30 – 49 orders`): Unlocks priority dispatch during peak `12:45–13:30` lunch rush.
  5. **UA Loyal Customer (VIP Gold Badge)** (`50+ orders`): Top prestigious tier — permanent **Free Campus Delivery**, `2x` points multiplier, and exclusive birthday meal reward.

---

## 8. Indoor Campus Map & Live Tracking (Université Antonine — Ablah)

* **Why Custom Campus Map:** Google Maps lacks indoor building/floor detail for Université Antonine (Ablah).
* **Implementation:**
  * Integrate an interactive **Custom SVG / Mapbox Indoor GeoJSON Campus Map of UA Ablah** displaying all campus buildings (e.g., *Main Administration Building, Engineering & Labs Block A, Block B, Cafeteria & Student Lounge, Library & Printing Center, Sports Complex, Parking Gates*).
  * **Live Tracking States:** `Order Received` $\rightarrow$ `Preparing at Store` $\rightarrow$ `Driver Assigned (Nearest)` $\rightarrow$ `Picked Up & On the Way` $\rightarrow$ `Arrived at Building X, Floor Y, Room Z`.
  * Animated driver pin moves smoothly along campus pathways between the Store node and Destination Building node via Supabase Realtime / WebSockets, accompanied by live ETA countdown and a **"Change Driver"** button (if order hasn't been picked up yet).

---

## 9. Driver Dashboard & Experience

When a driver logs in, they see a clean, focused mobile interface with an **Online / Available Toggle** and a **Notifications Bell**:

1. **Idle State (No Active Order):**
   * Displays a clear status card: *"You are not assigned to an order right now. Stay alerted!"* along with their current campus zone, today's completed deliveries count, earnings summary, and average star rating.
2. **Active Order Assigned State:**
   * Automatically pops up with sound/vibration alert and shows full mission details:
     * **Pickup Location:** Exact store name (e.g., *UA Cafeteria — Healthy Counter*) or building/room (for Courier/Lost & Found).
     * **Exact Order Checklist:** E.g., `1x Tawook Sandwich with Grilled Potato (Healthy Menu)`, `1x Diet 7Up`, `1x High-Protein Crepe`.
     * **Drop-off Destination:** Exact `Building Name`, `Floor`, `Room Number`, and `Special Delivery Notes` (e.g., *"Knock softly, lab in session"*).
     * **Receiver Info:** Student/Staff Name + one-tap Call/WhatsApp button.
     * **Payment Collection Status:** Clear high-contrast badge: **`PAID ONLINE (Wallet/Points)`** vs. **`COLLECT CASH: $7.50 / 671,250 L.L.`**
   * **Action Sliders:** `Swipe to Confirm Pickup` $\rightarrow$ `Swipe to Mark Delivered`.
3. **Driver History & Feedback Tab:**
   * Lists all completed deliveries, 5-star ratings received, customer feedback comments, and milestone congratulations notifications (e.g., *"Congrats! You completed 25 campus deliveries!"*).

---

## 10. Global Notification Center (All Users)

Accessible via the **Notification Bell Icon** in the top navigation bar for both Students/Staff and Drivers:
* **Transactional Live Alerts:** Order accepted, driver assigned, driver arriving at your classroom, order delivered.
* **Driver Alerts:** New order assigned, new 5-star rating received, delivery milestone reached.
* **Engagement & Campus Announcements:** App feature updates, new store additions, daily *Plat du Jour* alerts, and automated **Happy Birthday** messages with bonus points.

---

## 11. "Upcoming Features" Roadmap Screen

Include a dedicated **"Upcoming Features"** icon/tab in the app showcasing the future product vision:
1. **2FA & Biometric Login (Whish-Style):** FaceID / Fingerprint authentication + SMS OTP security.
2. **Multi-University White-Label Engine:** Deployable SaaS template for other Lebanese universities (USJ, LAU, AUB, NDU, USEK) with customizable campus maps and stores.
3. **Interactive 3D Campus Map:** Full 3D rotatable building & floor visualizer for Université Antonine.
4. **Direct Live Whish Money SDK Integration:** Instant one-tap Whish-to-Wallet top-up and checkout.
5. **Super-Admin Analytics Dashboard:** Real-time web portal tracking total orders, revenue/profit in USD & L.L., highest-ranked drivers, customer feedback sentiment, top-performing stores, and top-ordered items per store.

---

## 12. Database Schema & Indexing Blueprint (PostgreSQL / Supabase)

```sql
-- Core Indexed Tables for 500+ Concurrent Users
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL, -- @ua.edu.lb for students/staff
  full_name VARCHAR(150) NOT NULL,
  role VARCHAR(20) CHECK (role IN ('student', 'staff', 'driver', 'admin')) NOT NULL,
  university_id VARCHAR(50),
  faculty VARCHAR(100),
  phone VARCHAR(30) NOT NULL,
  birth_date DATE,
  points_balance INT DEFAULT 500,
  total_orders INT DEFAULT 0,
  badge_tier VARCHAR(50) DEFAULT 'Campus Rookie',
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_email ON users(email);

CREATE TABLE wallets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  balance_usd NUMERIC(10, 2) DEFAULT 0.00,
  balance_lbp BIGINT DEFAULT 0,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE drivers (
  id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  is_available BOOLEAN DEFAULT TRUE,
  current_building_id VARCHAR(50),
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  rating_avg NUMERIC(3, 2) DEFAULT 5.00,
  completed_deliveries INT DEFAULT 0
);
CREATE INDEX idx_drivers_available ON drivers(is_available, current_building_id);

CREATE TABLE stores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(120) NOT NULL,
  category VARCHAR(60) NOT NULL,
  description TEXT,
  image_url TEXT NOT NULL,
  open_time TIME NOT NULL,
  close_time TIME NOT NULL,
  avg_prep_mins INT DEFAULT 10,
  building_id VARCHAR(50) NOT NULL
);

CREATE TABLE menu_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
  category VARCHAR(80) NOT NULL,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  image_url TEXT NOT NULL,
  nutrition_json JSONB, -- {"calories": 450, "protein": "32g", "carbs": "40g", "fat": "14g"}
  price_usd NUMERIC(10, 2) NOT NULL,
  price_lbp BIGINT NOT NULL,
  price_points INT NOT NULL,
  in_stock BOOLEAN DEFAULT TRUE
);
CREATE INDEX idx_menu_items_store ON menu_items(store_id, category);

CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID REFERENCES users(id),
  driver_id UUID REFERENCES drivers(id),
  store_id UUID REFERENCES stores(id), -- NULL for Lost & Found / P2P Courier
  order_type VARCHAR(30) CHECK (order_type IN ('store', 'print', 'lost_found', 'p2p_courier')) NOT NULL,
  status VARCHAR(30) DEFAULT 'received', -- received, preparing, assigned, on_the_way, delivered, cancelled
  pickup_details JSONB NOT NULL,
  dropoff_details JSONB NOT NULL, -- {"building": "Block B", "floor": "2", "room": "204", "notes": "..."}
  delivery_slot VARCHAR(40),
  payment_method VARCHAR(20) CHECK (payment_method IN ('cod', 'wallet_usd', 'wallet_lbp', 'points')) NOT NULL,
  is_paid BOOLEAN DEFAULT FALSE,
  total_usd NUMERIC(10, 2) NOT NULL,
  total_lbp BIGINT NOT NULL,
  total_points INT DEFAULT 0,
  driver_rating INT CHECK (driver_rating BETWEEN 1 AND 5),
  driver_feedback TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_orders_customer ON orders(customer_id, created_at DESC);
CREATE INDEX idx_orders_driver ON orders(driver_id, status);
CREATE INDEX idx_orders_status ON orders(status);
```

---

## 13. Brainstorming Prompt & Missing Details Checklist for Claude Code

When you initialize **Claude Code** with this `CLAUDE.md`, instruct Claude to briefly discuss and finalize these remaining edge cases with you before building:
1. **Additional Campus Stores/Kiosks:** Should we also add a *Specialty Coffee & Juice Bar* (separate from the main cafeteria for quick espresso/iced matcha runs between 15-min breaks) or a *Campus Merchandise & Tech Rental Kiosk* (renting lab coats, HDMI cables, powerbanks)?
2. **Peak Break Surge Handling:** Between `12:45–13:30`, if all drivers are busy, should orders enter a live queue showing estimated wait time, or allow students to group-order with classmates in the same room for split delivery fees?
3. **Exact Building & Room Directory of UA Ablah:** Confirm the exact list of building names/codes at Université Antonine Ablah (e.g., Main Building, Engineering Block, Library, Cafeteria) so the interactive SVG campus map pins match your real campus layout 1-to-1.

---

## 14. Confirmed Decisions (answers to §13 and later product calls)

1. **Stores stay at five.** Coffee, iced drinks and fresh juice are part of the **UA Cafeteria & Bakery** (Beverages).
   Cables, chargers, powerbanks and other electronics are the **Tech** section of the **Campus Mini-Market & Tech Corner**.
   No separate coffee bar or rental kiosk.
2. **No driver available (lunch rush or any time):** on "Place Order" the nearest available driver is assigned as usual.
   If none is available, the user is told that all delivery staff are currently busy and the order will have a short
   delay, with an estimated wait. The user chooses to **keep the order in the live queue** (queue position + ETA, live
   updates and a notification as soon as a driver is assigned), **reschedule** it, or **cancel** it. The next driver who
   becomes free takes the oldest queued order (Dean's List Foodie and above get priority 12:45-13:30, per §7.2).
3. **Scheduled orders (Toters-style):** at checkout the user can choose "Deliver at" a time (e.g. 12:30) instead of ASAP.
   The order is assigned ahead of time to a driver, who is notified of the upcoming order and becomes **reserved and
   unavailable for other orders from 15-20 minutes before the delivery time** (configurable, default 20 min) until it is
   delivered. Drivers see their upcoming scheduled orders on the dashboard.
4. **Backend:** Supabase (PostgreSQL + Realtime + Auth + Storage).
5. **Building directory:** still to be confirmed by the user; use the building list in §8 until then.
6. **Git workflow:** `main` is protected. Every feature, fix or chore is developed on its own branch and reaches `main`
   only through a pull request.
