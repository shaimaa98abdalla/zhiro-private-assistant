# Connect free SearXNG search to Zhiro

Zhiro's research adapter now supports **SearXNG** instead of Tavily. SearXNG is open-source and does not require a paid search API key. You still need an HTTPS SearXNG instance that you control or trust; hosting and uptime are separate from the software license.

## Required SearXNG configuration

Enable JSON output in the instance's `settings.yml`:

```yaml
use_default_settings: true

search:
  formats:
    - html
    - json
  safe_search: 1
```

SearXNG disables JSON output unless `json` is listed under `search.formats`. Without it, the API may return HTTP 403. See the [official Search API documentation](https://docs.searxng.org/dev/search_api.html).

Test the instance in a browser or terminal:

```
https://YOUR-SEARXNG-HOST/search?q=cloudflare&format=json
```

The response should be JSON containing a `results` array. Keep the instance's limiter and security controls appropriate for how it is exposed. Do not run an unrestricted public search service without protections.

## Configure the Zhiro Preview Worker

Set this non-secret environment variable on the **Preview deployment only**:

- `SEARXNG_URL=https://YOUR-SEARXNG-HOST/search`

Optional, if the SearXNG host is protected by Cloudflare Access Service Auth, add these two **Preview secrets**:

- `SEARXNG_ACCESS_CLIENT_ID`
- `SEARXNG_ACCESS_CLIENT_SECRET`

The Worker sends these as Cloudflare Access service-token headers. Set both or neither. Never put the service-token secret in Git, frontend code, or chat messages.

The Worker accepts only HTTPS endpoints, adds `format=json`, uses a 15-second timeout, limits results to six, validates source URLs, and returns a clear unavailable message if the service is missing, blocked, rate-limited, or offline. It sends only the research query to SearXNG—not chat history or saved memories.

## Hosting choices

- **Self-host on an always-on machine or VM:** no search API subscription, but the machine, network, HTTPS endpoint, and maintenance are your responsibility.
- **Free container hosting:** can avoid a hosting bill, but free services may sleep, restart, have memory/bandwidth limits, or be suspended. For example, Render's free web services sleep after 15 minutes idle and may take about a minute to wake; this is not ideal for dependable assistant research. See [Render's free-service limits](https://render.com/docs/free).

A local-only address such as `http://localhost:8080` will not work from a Cloudflare Worker. Zhiro needs a reachable HTTPS endpoint. Prefer a private endpoint protected by Cloudflare Access Service Auth rather than an unprotected public instance.

## Preview-only rollout

1. Deploy and test the SearXNG instance independently.
2. Add `SEARXNG_URL` and, if needed, the two Access secrets to the Preview Worker only.
3. Test a non-sensitive research question and verify the returned source links.
4. Test missing endpoint, invalid JSON, HTTP 403/429, and timeout handling.
5. Keep Production unchanged until Shaimaa explicitly approves a separate Production rollout.
