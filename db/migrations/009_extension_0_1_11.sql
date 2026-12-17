INSERT INTO releases (product_id, version, released_on, summary)
VALUES
  (
    'extension',
    '0.1.11',
    DATE '2026-11-16',
    'Now on Firefox Add-ons. Swap shows every check-again and keeps balances current, and dApp messages read the same in Amino mode.'
  )
ON CONFLICT (product_id, version) DO NOTHING;

-- One statement gives every row the same now(), so each note gets its own
-- millisecond: the changelog lists a release's notes by created_at, and the
-- Firefox note comes first.
INSERT INTO changelog_entries (release_id, kind, title, body, created_at)
SELECT r.id, lines.kind, lines.title, lines.body, now() + lines.ord * interval '1 millisecond'
FROM releases r
JOIN (VALUES
  (
    1,
    'added',
    'Zunia is on Firefox Add-ons',
    'Firefox approved Zunia on 17 December 2026. Install it from [Firefox Add-ons](https://addons.mozilla.org/firefox/addon/zunia-wallet/) on Firefox 140 or later. The add-on id is wallet@zunialab.com: a listing with another id is not ours. On Firefox, a connect request from a site waits in the toolbar popup, so click the Zunia icon to answer it.'
  ),
  (
    2,
    'added',
    'dApp messages read the same in Amino mode',
    'When a site asks for an Amino signature, Zunia now describes the messages it already reads in direct mode, in the same words: concentrated liquidity, classic pools, lockups, superfluid staking, multi-send, withdraw address, commission, community pool, deposits, weighted votes, revoking a grant or an allowance, and CosmWasm instantiate, migrate and admin changes. The prompt shows every multi-send output, and a contract call''s label, admin, funds and message. A new withdraw address, admin or owner gets the first-time recipient warning.'
  ),
  (
    3,
    'security',
    'Blind signing guards the same messages in Amino',
    'A grant, exec, fee allowance, store code, proposal or smart-account message, and a dApp message whose shape Zunia would refuse, now need blind signing turned on in Amino mode, as they already did in direct mode.'
  ),
  (
    4,
    'changed',
    'Swap shows every check-again',
    'Check again on the Swap screen shows Checking with a spinner, ignores a second press, and then says whether the problem is still there and when it was last checked. The price, route, channel and balance retries, and the transfer progress card, use the same control.'
  ),
  (
    5,
    'fixed',
    'Swap balances stay current',
    'Swap reads balances from the network when it opens, and keeps the saved ones on screen meanwhile. After a swap is signed, it reads the source chain until the balance changes, and the destination chain every 8 seconds for up to 3 minutes. When a read fails, the last good balance stays, with the time it was read and a button to read it again.'
  ),
  (
    6,
    'changed',
    '15 more chains',
    'The chain catalog follows the registry again: 15 chains added, IRISnet moved to irishub-2, and Quicksilver retired.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'extension' AND r.version = '0.1.11'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );
