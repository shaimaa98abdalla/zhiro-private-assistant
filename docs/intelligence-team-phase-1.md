# Zhiro automatic Intelligence Team and conversational approvals

## Automatic task routing
The chat interface no longer asks the owner to choose a specialist or press a separate Team button. It routes research, investigation, comparison, evidence, reporting, multi-step project, and longer requests to the three-worker parallel team. Other requests use the automatic single-specialist path.

The team consists of Research & framing, Analysis, and Planning workers. Zhiro synthesizes their results. Research-style tasks can invoke Gemini 3.8 Flash with Google Search grounding when the owner explicitly enables `GEMINI_SEARCH_ENABLED=true` in Preview. The Worker passes only the explicit research question to the grounding call, extracts source links from grounding metadata, and marks research unavailable if no verified source links are returned.

## Conversational approvals
Pending approval requests are checked automatically after sign-in and surfaced in the interface without a separate Approval Center button. The owner can type `approve #ID` or `reject #ID` in chat. The server checks ownership, pending status, expiry, HMAC payload integrity, and performs a conditional update. Only an exact ID command is accepted as a decision; ordinary messages cannot approve requests. Approval records consent for the exact action but does not execute that action.

## Interface
The chat layout has a cleaner responsive header, welcome panel, message bubbles, and composer. Voice, memories, and lock controls remain.

## Safety and limits
- All requests remain access-code authenticated.
- Three team calls run concurrently with bounded fan-out; no recursive delegation or external action tools.
- Approval decisions are explicit conversational commands, not inferred from vague language.
- A changed, expired, rejected, or already-decided approval cannot be approved through this path.
- Approval alone never executes an external action.
- Live Google Search grounding is disabled by default. Gemini 3.x grounding requires a billing-enabled API project and may incur charges beyond the included allowance; see `docs/google-search-grounding.md`. Team execution remains request-bound; it is not durable background work.
- This branch is Preview-only until the owner reviews and explicitly approves Production deployment.
