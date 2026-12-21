INSERT INTO releases (product_id, version, released_on, summary)
VALUES
  (
    'mobile',
    '0.1.8',
    DATE '2026-12-22',
    'History says what smart contracts did, every kind of activity has its own icon, and a network''s page shows everything about it on one screen.'
  ),
  (
    'extension',
    '0.1.14',
    DATE '2026-12-22',
    'History says what smart contracts did, every kind of activity has its own icon, and a network''s page shows everything about it on one screen.'
  )
ON CONFLICT (product_id, version) DO NOTHING;

-- One statement gives every row the same now(), so each note gets its own
-- millisecond: the changelog lists a release's notes by created_at.
INSERT INTO changelog_entries (release_id, kind, title, body, created_at)
SELECT r.id, lines.kind, lines.title, lines.body, now() + lines.ord * interval '1 millisecond'
FROM releases r
JOIN (VALUES
  (
    1,
    'changed',
    'History says what smart contracts did',
    'A contract call now reads as the action it performed, such as Claim payout, Deposit contribution or Accept invite, with the amount that left or came in. A payout from a contract says Paid by a contract in its details, which also name the contract. A swap through Skip reads as one swap, and the tokens it brought back read as received from a swap. Osmosis liquidity reads as Add liquidity, Remove liquidity or Collect pool fees, with the amounts.'
  ),
  (
    2,
    'fixed',
    'Tokens that left the wallet keep their name in history',
    'A transfer of an IBC token you no longer hold used to show a long number of base units. Zunia now traces where the token came from, once, and shows its name and amount, such as Send INJ over IBC −0.052 INJ.'
  ),
  (
    3,
    'changed',
    'An icon for every kind of activity',
    'Sent, received, IBC transfers, swaps, staking, rewards, votes, contract calls and failed transactions each have their own icon, as do IBC upkeep, timeouts, acknowledgements, grants, locks and token creation. Money that came in shows in green with a plus sign; money that left shows with a minus sign.'
  ),
  (
    4,
    'changed',
    'A network''s page on one screen',
    'Opening a network from Home shows, from top to bottom: the value of everything you hold there, with the coin''s price and its change over 24 hours; Send, Receive and Stake; the coin split into available, staked, unbonding and rewards, with a bar and the value of each part; your validators by name; your other tokens; your latest activity; and the network''s details, with your address, the chain ID, the address prefix, the derivation path and where the data comes from. It replaces the four tabs.'
  ),
  (
    5,
    'fixed',
    'Safrochain addresses are shortened in history',
    'Addresses that start with addr_safro used to fill a history row, which hid the time after them. They are now shortened like any other address.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.8'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );

INSERT INTO changelog_entries (release_id, kind, title, body, created_at)
SELECT r.id, lines.kind, lines.title, lines.body, now() + lines.ord * interval '1 millisecond'
FROM releases r
JOIN (VALUES
  (
    1,
    'changed',
    'History says what smart contracts did',
    'A contract call now reads as the action it performed, such as Claim payout, Deposit contribution or Accept invite, with the amount that left or came in. A payout from a contract says Paid by a contract in its details, which also name the contract. A swap through Skip reads as one swap, and the tokens it brought back read as received from a swap. Osmosis liquidity reads as Add liquidity, Remove liquidity or Collect pool fees, with the amounts.'
  ),
  (
    2,
    'fixed',
    'Tokens that left the wallet keep their name in history',
    'A transfer of an IBC token you no longer hold used to show a long number of base units. Zunia now traces where the token came from, once, and shows its name and amount, such as Send INJ over IBC −0.052 INJ.'
  ),
  (
    3,
    'changed',
    'An icon for every kind of activity',
    'Sent, received, IBC transfers, swaps, staking, rewards, votes, contract calls and failed transactions each have their own icon, as do IBC upkeep, timeouts, acknowledgements, grants, locks and token creation. Money that came in shows in green with a plus sign; money that left shows with a minus sign.'
  ),
  (
    4,
    'changed',
    'A network''s page, redesigned',
    'Opening a network from Home shows, from top to bottom: the value of everything you hold there, with the coin''s price and its change over 24 hours; Send, Deposit, Swap where available, and Stake; the coin split into available, staked, unbonding and rewards, with a bar; your tokens; your latest activity; and the network''s details, with your address, the chain ID, the address prefix, the derivation path and where the data comes from.'
  ),
  (
    5,
    'fixed',
    'Safrochain addresses are shortened in history',
    'Addresses that start with addr_safro used to fill a history row, which hid the time after them. They are now shortened like any other address.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'extension' AND r.version = '0.1.14'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );
