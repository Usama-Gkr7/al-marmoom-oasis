-- Cancelling an order that cannot be made. Kitchen or counter staff (or an admin) cancel an order
-- before it is ready, picking a reason. A wallet order is refunded at once: own money comes back as
-- own money, bonus comes back as bonus with a fresh expiry, and the points it earned are taken back.
-- A cash order is not refunded by the system (staff hand the cash back) and leaves the drawer total.
-- The guest is told straight away. Every cancel is logged for the admin to review.

alter type public.order_status add value if not exists 'cancelled';
alter type public.wallet_entry_kind add value if not exists 'order_refund';
