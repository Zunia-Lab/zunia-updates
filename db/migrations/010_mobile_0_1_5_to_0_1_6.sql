INSERT INTO releases (product_id, version, released_on, summary)
VALUES
  (
    'mobile',
    '0.1.5',
    DATE '2026-11-18',
    'dApp messages read in plain words in both sign modes, Swap shows every check-again and keeps balances current, and the chain catalog follows the registry.'
  ),
  (
    'mobile',
    '0.1.6',
    DATE '2026-12-18',
    'Approval sheets show only the essentials, and WalletConnect is on in the store builds.'
  )
ON CONFLICT (product_id, version) DO NOTHING;

INSERT INTO changelog_entries (release_id, kind, title, body, created_at)
SELECT r.id, lines.kind, lines.title, lines.body, now() + lines.ord * interval '1 millisecond'
FROM releases r
JOIN (VALUES
  (
    1,
    'added',
    'dApp messages read the same in both sign modes',
    'When a site asks for an Amino signature, Zunia now describes the messages it already reads in direct mode, in the same words: Osmosis concentrated liquidity, classic pools, lockups and superfluid staking, multi-send, cancel unbonding, reward address, deposits, weighted votes, and CosmWasm instantiate, migrate and admin changes. A new withdraw address, admin or owner gets the first-time recipient warning, in the in-app browser, Zunia Connect and WalletConnect.'
  ),
  (
    2,
    'security',
    'Blind signing guards the same messages in Amino',
    'A grant, exec, fee allowance, store code, proposal or smart-account message, and a dApp message whose shape Zunia would refuse, now need blind signing turned on in Amino mode, as they already did in direct mode.'
  ),
  (
    3,
    'changed',
    'Swap shows every check-again',
    'Check again on the Swap screen shows Checking with a spinner, ignores a second press, and then says whether the problem is still there. The price, route, channel and balance retries use the same control.'
  ),
  (
    4,
    'fixed',
    'Swap balances stay current',
    'Swap reads balances from the network when its tab shows and when the app comes back, and keeps the saved ones on screen meanwhile. After a swap is signed, it reads the source chain once the transaction is in a block, and a destination on another chain every 8 seconds for up to 3 minutes.'
  ),
  (
    5,
    'changed',
    '15 more chains',
    'The chain catalog follows the registry again: 15 chains added, IRISnet moved to irishub-2, and Quicksilver retired.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.5'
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
    'Approval sheets show only the essentials',
    'The sheets for Zunia Connect and the in-app browser now open short, and the rest folds away. Check before approving shows one line per warning, and a tap expands it. A danger banner, such as a lookalike site or an unknown message, stays in full. The card shows the network, the fee and the account, with the recipient shortened under the headline. The fee speed (Site, Low, Medium, High) opens from the Fee row. Transaction details (full addresses, gas, memo and the signing note) and the raw transaction stay closed until you open them.'
  ),
  (
    2,
    'changed',
    'Zunia Connect prompts show where the request came from',
    'A transaction prompt from Zunia Connect now shows the same origin notices as the in-app browser.'
  ),
  (
    3,
    'added',
    'WalletConnect is on',
    'Store builds now carry Zunia''s WalletConnect project, so they no longer fall back to a stub.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.6'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );
