# Al Marmoom Oasis: how everything flows

One simple rule for the whole system: the guest pays from the wallet, the order appears on the right screen, and the right person does the job. Built in three stages, so each stage works on its own before we add more.

## The three stages

**Stage 1: Launch** (earn money safely)

- Guest top-up (Stripe or cash)
- Scan to pay for food and rides
- Kitchen screen
- Staff manual order for guests with no data
- Simple ride list, called by staff
- End-of-shift cash count

**Stage 2: Queues** (remove crowding)

- 35-table map and waiting list
- Auto ride line and phone alerts
- Kitchen holds food until table is ready
- Admin reports

**Stage 3: Growth**

- Groups and shared tables
- Points redemption and offers
- Al Badya Village buffet
- Al Khayma menu and venue

## 1. Guest flow (Stage 1)

Guest steps: add money, choose, scan, enjoy.

```mermaid
flowchart TD
A["Guest arrives"] --> B["Open app, log in with phone or email code"]
B --> C{"Has wallet money?"}
C -- No --> D["Top up by card in app, or give cash at counter"]
D --> E["Choose food or rides"]
C -- Yes --> E
E --> F["Tap Review order"]
F --> G["Tap Scan QR to pay, scan the counter tablet"]
G --> H{"Enough balance?"}
H -- No --> I["App shows how much is missing, top up"]
I --> G
H -- Yes --> J["Paid. Points added. Order sent"]
J --> K["Collect food, or go to the ride station"]
B -. "No mobile data" .-> L["Wait in counter queue, staff place the order"]
L --> J
```

## 2. Counter staff flow (Stage 1)

Staff do three jobs only: show QR, take cash, place manual orders. Plus the shift count.

```mermaid
flowchart TD
A["Start shift, open tablet"] --> B["Tablet shows counter QR"]
B --> C{"What does the guest need?"}
C -- "Scan and pay" --> D["Guest scans. Order appears on tablet"]
C -- "Add cash" --> E["Find guest by account QR or phone number"]
E --> F["Type amount, tap Add cash"]
F --> G["Guest gets a message with the amount"]
C -- "No data" --> H["Find guest, add items"]
H --> I["Guest confirms on tablet, PIN if large"]
I --> J{"Enough balance?"}
J -- No --> E
J -- Yes --> K["Tap Charge and place order"]
D --> L["End of shift: count drawer"]
G --> L
K --> L
L --> M{"Cash matches system?"}
M -- Yes --> N["Close shift"]
M -- No --> O["Manager signs off difference"]
O --> N
```

## 3. Kitchen flow

Stage 1: cook as soon as the order is paid. Stage 2 adds holding food until the table is free.

```mermaid
flowchart TD
A["Paid order arrives on kitchen screen"] --> B["Cook taps Start"]
B --> C["Cook taps Ready"]
C --> D["Runner takes food to guest or counter"]
D --> E["Runner taps Served"]
E --> F["Ticket closes"]
A -. "Stage 2" .-> G["Table not ready? Ticket waits as Held"]
G -. "Table assigned" .-> B
```

## 4. Rides flow

Stage 1: the station screen shows paid guests in order. Staff call names. Stage 2 adds automatic animal assignment and phone alerts.

```mermaid
flowchart TD
A["Guest scans station QR and pays"] --> B["Name appears on station screen"]
B --> C{"Animal free?"}
C -- Yes --> D["Staff taps Start ride"]
C -- No --> E["Guest waits in numbered list"]
E --> C
D --> F["Ride ends, staff taps Done"]
E -. "Not here after 10 min" .-> G["Staff taps Skip"]
D -. "Animal tired or sick" .-> H["Staff marks animal unavailable"]
```

## 5. Combined flow

Everything in one picture. The system in the middle is the only thing that touches money.

```mermaid
flowchart LR
subgraph G["Guest"]
g1["Top up"] --> g2["Choose items"] --> g3["Scan QR and pay"] --> g8["Eat or ride"]
end
subgraph C["Counter staff"]
c1["Show QR"]
c2["Cash top-up"]
c3["Manual order"]
c4["Shift cash count"]
end
subgraph S["System: wallet and ledger"]
s1["Check balance, charge, add points"]
s2["Create tickets"]
end
subgraph K["Kitchen"]
k1["Cook"] --> k2["Ready"] --> k3["Serve"]
end
subgraph R["Ride station"]
r1["Paid list"] --> r2["Call, ride, done"]
end
g1 -. "card" .-> s1
c2 --> s1
c1 --> g3
g3 --> s1
c3 --> s1
s1 --> s2
s2 --> k1
s2 --> r1
k3 --> g8
r2 --> g8
c2 --> c4
```

## Staff rules (print and stick at the counter)

- Cash goes in only after you type the amount in the tablet.
- Never say yes to a price. The tablet shows the price.
- If the guest has no phone data, use Manual order.
- Kitchen cooks what is on the screen. No paper, no verbal orders.
- Ride staff tap Start and Done every time.

Open questions from the brief (table sizes, wallet PIN limit, expiry and refunds) do not block Stage 1 except the PIN limit and cash limits, which need a decision before launch.