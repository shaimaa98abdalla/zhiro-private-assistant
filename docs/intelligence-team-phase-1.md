# Zhiro Intelligence Team (Phase 1)

## What it does

The authenticated `POST /api/team` endpoint runs three independent Gemini specialist requests concurrently:

1. **Research & framing** — separates known information, assumptions, and unknowns. It does not browse the web.
2. **Analysis** — evaluates options, trade-offs, calculations, risks, and contradictions.
3. **Planning** — proposes steps, dependencies, priorities, and verification.

Zhiro then makes a fourth Gemini request to synthesize the successful worker reports into one answer. The endpoint records the user's task and the final answer in the existing D1 chat history.

The frontend exposes this as a separate **Team** button. The normal **Send** path and existing specialist selector remain unchanged.

## Safety and limits

- The endpoint uses the existing access-code authentication and D1 binding checks.
- The request is limited to 4,000 characters.
- Exactly three worker calls are started concurrently; there is no unbounded fan-out or recursive delegation.
- Workers receive no external-action executor, tool registry, email, payment, publishing, or write capability.
- Worker outputs are treated as model-generated analysis, not verified facts or instructions.
- No worker can approve an action or alter the existing approval records.
- If one or two workers fail, the synthesizer can return a clearly marked partial result. If all three fail, the request returns an error.
- The existing Gemini model fallback and memory loading are reused.
- Each team request makes up to four Gemini generation calls, so it costs more and may take longer than ordinary chat.
- This first phase is request-bound parallel execution, not durable background work. Closing the browser or losing the request may interrupt the experience.

## Deliberate exclusions

This phase does not add Cloudflare Workflows, scheduled/background tasks, MCP servers, third-party integrations, autonomous tool execution, new database tables, or new secrets. Those should be separate reviewed phases.

## Test plan

1. In Preview, verify normal chat and the existing specialist selector still work.
2. Submit a task using **Team** and verify the response lists the three workers that completed.
3. Test a short task in English, Kurdish Sorani, and Arabic.
4. Verify chat history persists after refresh.
5. Verify an invalid/missing access code cannot call `/api/team`.
6. Verify an oversized request is rejected.
7. Verify a worker failure produces a partial-result notice rather than a fabricated success.
8. Verify existing approval creation and decisions are unchanged.

Do not merge or deploy this feature to Production until the owner has reviewed and explicitly approved it.
