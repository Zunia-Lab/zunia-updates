INSERT INTO releases (product_id, version, released_on, summary)
VALUES
  (
    'mobile',
    '0.1.7',
    DATE '2026-12-18',
    'When a network''s server stops answering, Zunia asks another one, and networks that have shut down show as retired.'
  ),
  (
    'extension',
    '0.1.13',
    DATE '2026-12-18',
    'Approval screens show only the essentials, reads move to another server when one stops answering, and networks that have shut down show as retired.'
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
    'Reads move to another server',
    'Each network now carries up to three backup servers from the Cosmos chain registry, checked when the app was built: each one answered with the right chain and a block less than two hours old. When a server times out, cannot be reached or answers with a server error, Zunia asks the next one and remembers the one that answered. A transaction goes to the server that answered last and is never sent again to another one.'
  ),
  (
    2,
    'changed',
    'Networks that have shut down show as retired',
    'Zunia no longer reads a network that has shut down, such as Elys Network. Its page says Network retired instead of showing an error, Home no longer counts it as a failed read, and the network lists hide it unless it is already turned on.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'mobile' AND r.version = '0.1.7'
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
    'Approval screens show only the essentials',
    'The approval popup now opens short, as in Zunia Mobile. Check before approving takes one line: the first warning, with the others counted beside it, and a click shows them all in full. Danger boxes stay in full. The card shows the recipient, the account and the fee, and the fee speed opens from the Fee row. The transaction details stay closed until you open them.'
  ),
  (
    2,
    'changed',
    'Reads move to another server',
    'Each network now carries up to three backup servers from the Cosmos chain registry, checked when the extension was built: each one answered with the right chain and a block less than two hours old. When a server times out, cannot be reached or answers with a server error, balances, staking, activity, prices and transaction tracking move to the next one, and Zunia remembers the one that answered. A transaction goes to the server that answered last and is never sent again to another one.'
  ),
  (
    3,
    'changed',
    'Networks that have shut down show as retired',
    'Zunia no longer reads a network that has shut down, such as Elys Network. Its balance row says Network retired instead of failing after a timeout, and it is hidden from the add-network list, from the network picker unless it is already turned on, and from the swap asset lists.'
  ),
  (
    4,
    'changed',
    'No in-app swaps in Safari',
    'The Safari version no longer has a Swap screen. The other browsers keep it. In Safari, signing a swap that a site asks for still works.'
  )
) AS lines(ord, kind, title, body) ON true
WHERE r.product_id = 'extension' AND r.version = '0.1.13'
  AND NOT EXISTS (
    SELECT 1 FROM changelog_entries e
    WHERE e.release_id = r.id AND e.title = lines.title
  );
