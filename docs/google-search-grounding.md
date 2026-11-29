# Free live web research with Gemini Google Search grounding

Zhiro's research adapter uses the Google Search grounding tool built into the Gemini Developer API. It does not require a separate search provider, SearXNG server, Render service, Docker, local installation, or additional API key.

## How it works

- Research-style requests are detected by Zhiro's existing request router.
- The Worker sends only the research query to Gemini 2.5 Flash with the `googleSearch` tool enabled. It does not send the chat transcript or saved memories to the search tool.
- The Worker extracts source URLs from Gemini's grounding metadata and adds a source list to the final response.
- If Google Search grounding fails or returns no source URLs, Zhiro clearly labels the response as not verified live research.

## Cost and quota

Google's published Gemini Developer API pricing currently lists Google Search grounding for Gemini 2.5 Flash as free of charge up to 500 requests per day, shared with Gemini 2.5 Flash-Lite. Limits, model availability, and pricing can change. The Gemini API's ordinary model quota still applies. Check the official pricing page before relying on the service:

https://ai.google.dev/gemini-api/docs/pricing

## Privacy and limitations

- Search requests contain the user's explicit research question only; chat history and saved memories are not sent as separate search context.
- Google Search grounding uses Google's search infrastructure; it is not a self-hosted private search engine.
- Search results may be incomplete, stale, unavailable, or region/model/quota restricted.
- Zhiro must not invent source links. Links are extracted from grounding metadata.
- Production must not be changed without the owner's explicit approval. Test this feature in the Cloudflare Preview deployment first.
