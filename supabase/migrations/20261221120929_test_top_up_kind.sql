-- A ledger kind for money added without a card while Stripe is not connected. On its own, because a
-- new enum value can only be used after the transaction that adds it has committed.
alter type public.wallet_entry_kind add value if not exists 'test_top_up';
