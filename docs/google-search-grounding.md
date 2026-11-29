# Free live web research with Gemini Google Search grounding

Zhiro's research adapter uses the Google Search grounding tool built into the Gemini Developer API. It does not require a separate search provider, SearXNG server, Render service, Docker, local installation, or additional API key.

## How it works

- Research-style requests are detected by Zhiro's existing request router.
- The Worker sends only the research query to Gemini 3.8 Flash with the `googleSearch` tool enabled. This integration is disabled by default and requires the owner to set `GEMINI_SEARCH_ENABLED=true` in the Preview environment after reviewing the account billing settings. It does not send the chat transcript or saved memories to the search tool.
- The Worker extracts source URLs from Gemini's grounding metadata and adds a source list to the final response.
- If Google Search grounding fails or returns no source URLs, Zhiro clearly labels the response as not verified live research.

## Cost and quota

Google's current pricing distinguishes Gemini 2.5 grounding from Gemini 3.x grounding. Gemini 2.5 Flash is being retired/routed away on December 1, 2026. Gemini 3.x Search grounding is not available on the Free tier; on the paid tier, the pricing page lists a shared monthly free allowance and then per-search charges. A billing-enabled project is therefore required, and usage beyond the included allowance can cost money. Do not enable this integration until the owner has reviewed the current pricing and quota controls. Limits and prices can change. Check the official pricing page:

https://ai.google.dev/gemini-api/docs/pricing

## Privacy and limitations

- Search requests contain the user's explicit research question only; chat history and saved memories are not sent as separate search context.
- The Preview feature is off until `GEMINI_SEARCH_ENABLED=true` is explicitly configured. Do not copy this setting to Production without owner approval.
- Google Search grounding uses Google's search infrastructure; it is not a self-hosted private search engine.
- Search results may be incomplete, stale, unavailable, or region/model/quota restricted.
- Zhiro must not invent source links. Links are extracted from grounding metadata.
- Production must not be changed without the owner's explicit approval. Test this feature in the Cloudflare Preview deployment first.
