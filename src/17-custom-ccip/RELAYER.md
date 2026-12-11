# Relayer flow (custom bridge, no Chainlink)

1. User calls `SourceBridge.bridgeOut(recipient, amount, destinationChainId)`
   on the source chain. Tokens are burned and `TransferInitiated` is emitted
   with a unique `transferId`.
2. The backend relayer watches for `TransferInitiated` events, waits for
   enough confirmations on the source chain, and verifies the event fields.
3. The relayer (the only address authorized on `DestinationBridge`) calls
   `bridgeIn(transferId, recipient, amount)` on the destination chain.
4. `DestinationBridge` checks the relayer, checks `transferId` was never
   processed, marks it processed, and mints the matching amount.

Trust note: this design trusts the relayer key. If that key is compromised,
an attacker could mint unbacked tokens. That is exactly the trust Chainlink
CCIP (assignment 16) removes with its decentralized oracle network. The
relayer private key must live in a secrets manager / .env on the backend,
never in this repo.
