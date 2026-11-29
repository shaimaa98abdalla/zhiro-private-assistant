# Zhiro automatic Intelligence Team and conversational approvals

## Automatic task routing
The chat interface no longer asks the owner to choose a specialist or press a separate Team button. It routes research, investigation, comparison, evidence, reporting, multi-step project, and longer requests to the three-worker parallel team. Other requests use the automatic single-specialist path.

The team consists of Research & framing, Analysis, and Planning workers. Zhiro synthesizes their results. Research-style tasks can invoke Gemini 3.8 Flash with Google Search grounding when the owner explicitly enables `GEMINI_SEARCH_ENABLED=true` in Preview. The Worker passes only the explicit research question to the grounding call, extracts source links from grounding metadata, and marks research unavailable if no verified source links are returned.

## Conversational approvals
Pending approval requests are checked automatically after sign-in and surfaced in the interface without a separate Approval Center button. The owner can type `approve #ID` or `reject #ID` in chat. The server checks ownership, pending status, expiry, HMAC payload integrity, and performs a conditional update. Only an exact ID command is accepted as a decision; ordinary messages cannot approve requests. Approval records consent for the exact action but does not execute that action.

## Interface and file input
The chat layout has a responsive command-center interface, voice input/output controls, memories, and lock controls. It is also installable as a Progressive Web App on supported browsers; its offline cache contains only the static app shell, never chat/API responses. Internet access is still required for sign-in, Gemini requests, memory, and other server features. The composer accepts text attachments (`.txt`, `.md`, `.csv`, `.json`, `.log`) up to 128 KB and 8,000 characters; Office Open XML documents (`.docx`, `.xlsx`) up to 4 MB with extracted text capped at 8,000 characters and expanded archive content capped at 2 MB; and PDF/image attachments (`.pdf`, `.jpg`, `.jpeg`, `.png`, `.webp`) up to 4 MB. DOCX/XLSX text extraction runs locally in the browser using built-in ZIP/XML APIs; Office bytes and extracted content are not uploaded as files. Spreadsheet extraction reads stored cell values (not recalculated formulas or full formatting). Legacy `.doc`/`.xls`, macro-enabled files, and PowerPoint are not supported. PDF/image bytes are sent as Gemini inline data for the chat request. The backend validates MIME type, base64 encoding, decoded size, and the actual PDF/JPEG/PNG/WebP file signature; mismatched or mislabeled content is rejected. Chat history stores only the visible prompt and attachment filename, not the file bytes. Text and Office attachments use the existing text/team path; binary attachments use the single-chat path rather than the multi-worker team to avoid multiplying large file transfers and model costs.

## Safety and limits
- All requests remain access-code authenticated.
- Three team calls run concurrently with bounded fan-out; no recursive delegation or external action tools.
- Approval decisions are explicit conversational commands, not inferred from vague language.
- A changed, expired, rejected, or already-decided approval cannot be approved through this path.
- Approval alone never executes an external action.
- Live Google Search grounding is disabled by default. Gemini 3.x grounding requires a billing-enabled API project and may incur charges beyond the included allowance; see `docs/google-search-grounding.md`. Team execution remains request-bound; it is not durable background work.
- This branch is Preview-only until the owner reviews and explicitly approves Production deployment.


## Remaining integrations and operational work
- Gmail and Google Calendar require a Google OAuth application, redirect URI configuration, token storage, and the owner's interactive consent. No mail or calendar account is connected by this code branch.
- Background jobs and reminders require a durable job/notification design (for example Cloudflare Workflows or Queues plus a notification channel). The current Intelligence Team is request-bound and stops when the request finishes.
- Real external-action execution remains intentionally absent. Approval records consent only; an allowlisted executor, idempotency, audit logging, and per-action revalidation must be designed and tested before sending mail or changing calendars.
- Voice uses browser speech recognition and speech synthesis; availability and voice quality depend on the browser and device. It is not a persistent always-listening or native real-time voice agent.
