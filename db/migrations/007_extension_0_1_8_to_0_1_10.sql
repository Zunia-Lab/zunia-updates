INSERT INTO releases (product_id, version, released_on, summary)
VALUES
  (
    'extension',
    '0.1.8',
    DATE '2026-11-06',
    'Swap from any chain in one signature, and bridge routes are checked before you type an amount.'
  ),
  (
    'extension',
    '0.1.9',
    DATE '2026-11-06',
    'cosmos/evm and Initia chains sign with the key type their nodes decode.'
  ),
  (
    'extension',
    '0.1.10',
    DATE '2026-11-15',
    'Claims simulate their gas and honour the node''s minimum price, and notices say where a token comes from.'
  )
ON CONFLICT (product_id, version) DO NOTHING;

INSERT INTO changelog_entries (release_id, kind, title, body)
SELECT r.id, lines.kind, lines.title, lines.body
FROM releases r
JOIN (VALUES
  (
    'added',
    'Swap from any chain in one signature',
    'A token that reaches Osmosis in one hop, such as SAF on Safrochain or ATOM on the Hub, now swaps in one transaction on its own chain. The transfer goes to Skip Go''s entry point on Osmosis, which swaps and pays out. No OSMO is needed and there is no second step. If the swap fails on Osmosis, the tokens come back.'
  ),
  (
    'changed',
    'Bridge routes are checked before an amount',
    'As soon as both networks are known, the route''s channels are checked on both chains. The preview no longer waits for an amount, and the answer is kept for the session.'
  )
) AS lines(kind, title, body) ON true
WHERE r.product_id = 'extension' AND r.version = '0.1.8'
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
    'cosmos/evm and Initia chains sign correctly',
    'KiiChain, NVNM, turkchain and Initia decode a different public-key type than Ethermint. Zunia now signs with the type each node expects, so those chains no longer refuse the transaction before checking the signature.'
  )
) AS lines(kind, title, body) ON true
WHERE r.product_id = 'extension' AND r.version = '0.1.9'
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
    'Claims and sends simulate their gas',
    'A claim, delegate, undelegate, vote or send now asks the chain how much gas it needs, and pays at least the node''s minimum gas price. Claim-all covers rewards in more than one denom and names every validator in the review.'
  ),
  (
    'fixed',
    'A refused fee is raised only so far',
    'When a node refuses a fee as too low, the retry is at most three times what you approved. Past that, the refusal is shown and you pick a speed.'
  ),
  (
    'changed',
    'Notices name the token and where it comes from',
    'A transfer that arrives as a voucher, such as USDC.inj on Safrochain, is announced with that token''s name and issuer, not the chain''s own symbol.'
  ),
  (
    'changed',
    'SAF is priced on Osmosis',
    'SAF''s price and 24h change come from Osmosis pool 3600 against USDC, on chain. Coinstore is no longer asked.'
  )
) AS lines(kind, title, body) ON true
WHERE r.product_id = 'extension' AND r.version = '0.1.10'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );
