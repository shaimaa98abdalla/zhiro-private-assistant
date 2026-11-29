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


## No-cost Windows preview setup (recommended for this test)

The repository includes a ready-to-run local stack in `searxng-local/`:

- SearXNG with JSON output enabled.
- Caddy reverse proxy requiring HTTP Basic Authentication.
- A Cloudflare Quick Tunnel to expose only the password-protected proxy.
- A PowerShell start/stop script. The generated `.env` is git-ignored.

### Start it

1. Install and open Docker Desktop for Windows.
2. Download this repository branch and open PowerShell in the `searxng-local` folder.
3. Run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\start.ps1
```

4. The script creates random local secrets and starts the containers. Copy the displayed `SEARXNG_BASIC_AUTH=zhiro:<random-password>` value securely.
5. In the Cloudflare Quick Tunnel logs, wait for a URL like `https://random-words.trycloudflare.com`. The Worker endpoint is that URL plus `/search`.
6. In Cloudflare Dashboard > Workers & Pages > the Zhiro Preview deployment's settings/variables, set:
   - `SEARXNG_URL` = `https://random-words.trycloudflare.com/search` (plain Preview variable)
   - `SEARXNG_BASIC_AUTH` = the exact generated `zhiro:<random-password>` value (Preview secret)
7. Rebuild the Zhiro Preview for this branch, then test a non-sensitive research query.

Never paste the generated password into GitHub, source code, or chat. Do not configure these values on Production.

### Important limits

Cloudflare Quick Tunnels are temporary development tunnels: the hostname changes when the tunnel restarts, it has no uptime guarantee, and it supports up to 200 concurrent in-flight requests. The local computer and Docker Desktop must remain running. If the tunnel restarts, update the Preview `SEARXNG_URL` and rebuild Preview. This is a free proof-of-concept, not reliable always-on hosting. See [Cloudflare Quick Tunnel documentation](https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/).

To stop the stack, run `./stop.ps1` in PowerShell. The local `.env` contains secrets; keep it private and do not delete it unless you intend to generate a new password and secret.

For an always-on deployment, use a named Cloudflare Tunnel and a server you control. A named tunnel requires a domain managed by Cloudflare. Do not use an arbitrary public SearXNG instance for private assistant queries.
