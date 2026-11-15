INSERT INTO releases (product_id, version, released_on, summary)
VALUES
  (
    'mobile',
    '0.1.2',
    DATE '2026-11-06',
    'Swap from any chain in one signature, and bridge routes are checked before you type an amount.'
  ),
  (
    'mobile',
    '0.1.3',
    DATE '2026-11-06',
    'Injective fees are quoted exactly, and Injective, cosmos/evm and Initia sign with the key type their nodes decode.'
  ),
  (
    'mobile',
    '0.1.4',
    DATE '2026-11-15',
    'Claims work from vesting accounts, broadcasts are sturdier, and notifications name what arrived.'
  )
ON CONFLICT (product_id, version) DO NOTHING;

INSERT INTO changelog_entries (release_id, kind, title, body)
SELECT r.id, lines.kind, lines.title, lines.body
FROM releases r
JOIN (VALUES
  (
    'added',
    'Swap from any chain in one signature',
    'A token that reaches Osmosis in one hop, such as SAF on Safrochain, now swaps in one transaction on its own chain through Skip Go''s entry point on Osmosis. No OSMO is needed and there is no second step. If the swap fails on Osmosis, the tokens come back.'
  ),
  (
    'changed',
    'Bridge routes are checked before an amount',
    'As soon as both networks are known, the route''s channels are checked on both chains. The preview no longer waits for an amount.'
  )
) AS lines(kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.2'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );

INSERT INTO changelog_entries (release_id, kind, title, body)
SELECT r.id, lines.kind, lines.title, lines.body
FROM releases r
JOIN (VALUES
  (
    'fixed',
    'Injective fees are quoted exactly',
    'An Injective send was quoted far above what the chain wanted, and every speed was refused as insufficient fee. Fees are now multiplied exactly, so the quoted amount matches what Injective expects.'
  ),
  (
    'fixed',
    'Injective and cosmos/evm chains sign correctly',
    'Simulation and signing now use the public-key type each chain decodes: Injective''s own type, cosmos/evm for KiiChain, NVNM and turkchain, and Initia''s type. Those chains no longer refuse the transaction before checking the signature.'
  )
) AS lines(kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.3'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );

INSERT INTO changelog_entries (release_id, kind, title, body)
SELECT r.id, lines.kind, lines.title, lines.body
FROM releases r
JOIN (VALUES
  (
    'fixed',
    'Vesting accounts can claim and send',
    'Continuous, periodic and other vesting accounts were read as account 0, sequence 0, so claims, sends and stakes failed signature checks. The account number and sequence are now read correctly.'
  ),
  (
    'fixed',
    'Broadcasts handle sequences and lost answers',
    'A stale sequence is retried up to three times. A transaction already in the mempool is treated as sent, not as a failure. When the broadcast answer is lost, the wallet looks the transaction up by hash before calling it a failure, so a claim that went through is not sent twice.'
  ),
  (
    'changed',
    'One claim review everywhere',
    'The Earn tab, the Rewards screen and a validator''s page all build and show the same claim. When there is nothing to claim, the button does nothing.'
  ),
  (
    'changed',
    'Notifications name what arrived',
    'A transfer that arrives as a voucher, such as USDC.inj on Safrochain, is announced with that token''s name and issuer, not the chain''s own symbol.'
  ),
  (
    'changed',
    'SAF is priced on Osmosis',
    'SAF''s price and 24h change come from Osmosis pool 3600 against USDC, on chain. Coinstore is no longer asked.'
  )
) AS lines(kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.4'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );
