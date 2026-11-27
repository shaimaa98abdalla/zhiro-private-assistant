# Zhiro (ژیرۆ) — beginner setup guide

This starter creates a private, browser-based AI chat app with text, microphone input, spoken replies, recent conversation history, and English / Kurdish Sorani / Arabic language choices.

## Before you begin

You need:
- A Google account for Google AI Studio.
- A Cloudflare account.
- A GitHub account (recommended for backup and version history).
- A computer for the initial setup. After deployment, you can open Zhiro from your phone or any browser.

The starter is designed for free tiers. Free quotas can change and may be exhausted. Do not add a payment method or upgrade if your rule is $0/month.

## What works in this first version

- Private access-code gate (one owner).
- Gemini chat using a server-side API key.
- Conversation history stored in Cloudflare D1.
- Tries `gemini-3.5-flash-lite` first and tries `gemini-3.8-flash` only if the first model returns HTTP 429.
- Browser microphone dictation and text-to-speech, where the browser and device support the selected language.

Voice is provided by browser speech features in this starter, not a continuous Gemini Live voice connection. Kurdish speech recognition and Kurdish text-to-speech depend on the browser/device having suitable language support. You can always type Sorani.

## Important security notes

- The Gemini API key is stored as a Cloudflare Worker secret, never in the web page.
- The access code is also a Worker secret. Choose a long, unique code and do not share it.
- The browser keeps the access code in `sessionStorage` only for the current browser tab session.
- This is a simple single-owner gate, not a complete multi-user identity system. Use a strong access code and HTTPS.
- Do not paste passwords, bank details, private keys, or highly sensitive information into the chat.
- This first version does not connect to Gmail, Google Tasks, or other accounts. It cannot send email or perform external actions.

## Stage 1 — create your free accounts

1. Create/sign in to Cloudflare: https://dash.cloudflare.com/
2. Create/sign in to GitHub: https://github.com/
3. Open Google AI Studio: https://aistudio.google.com/
4. In Google AI Studio, create a Gemini API key. Check the current free-tier limits and terms before use: https://ai.google.dev/gemini-api/docs/pricing
5. Keep the key private. Do not paste it into this guide, the HTML file, or GitHub.

## Stage 2 — create the D1 memory database

1. In Cloudflare Dashboard, open **Workers & Pages**.
2. Open **D1 SQL Database** (or **Storage & databases → D1**, depending on the dashboard layout).
3. Create a database named `zhiro-memory`.
4. Open the database's SQL console.
5. Copy all the contents of `schema.sql` and run it once.
6. Open the database overview and copy its database ID.

## Stage 3 — prepare the project

1. Download and unzip the Zhiro starter ZIP.
2. Open `wrangler.toml` in a text editor.
3. Replace `REPLACE_WITH_YOUR_D1_DATABASE_ID` with the database ID from Stage 2.
4. Save the file.
5. Create a GitHub repository named `zhiro-private-assistant`.
6. Upload the project files and folders to that repository. Do not upload `.dev.vars` or any file containing secrets.

## Stage 4 — deploy the Worker

The easiest route is Cloudflare's Workers dashboard Git integration if it is available for your account. If you use the command line, install Node.js and Wrangler first.

Command-line route:

1. Install Node.js LTS: https://nodejs.org/
2. Open a terminal in the unzipped project folder.
3. Install Wrangler:

   ```bash
   npm install --save-dev wrangler
   ```

4. Log in:

   ```bash
   npx wrangler login
   ```

5. Add your Gemini key as a secret:

   ```bash
   npx wrangler secret put GEMINI_API_KEY
   ```

   Paste the key when the terminal asks. The key should not appear in the command itself.

6. Add your private access code:

   ```bash
   npx wrangler secret put ZHIRO_ACCESS_CODE
   ```

   Use a long, unique code. Keep it somewhere safe.

7. Deploy:

   ```bash
   npx wrangler deploy
   ```

8. Wrangler will show your Worker URL. Open it in a browser.

If Wrangler reports that the D1 database ID is invalid, re-check the ID in `wrangler.toml`. If the dashboard offers a Git-based deploy workflow, follow its current prompts and make sure it uses this project's `wrangler.toml`.

## Stage 5 — test Zhiro

1. Open the Worker URL.
2. Enter your private access code.
3. Ask a simple question in English.
4. Try a short Sorani message.
5. Select Kurdish Sorani or Arabic in the language selector and test microphone input / spoken playback if your browser supports it.
6. Reload the page. Your recent conversation should return from D1.
7. Open the same URL on your phone and sign in with your access code.

## Troubleshooting

- **Access denied:** check that `ZHIRO_ACCESS_CODE` was saved as a Worker secret and that you typed it correctly.
- **Database is not connected:** check the D1 binding named `DB` in `wrangler.toml`, and confirm the database ID.
- **Schema error:** run `schema.sql` once in the D1 SQL console.
- **Gemini HTTP 400/403:** check the API key, model availability, and Google AI Studio project.
- **Gemini HTTP 429:** the app tries the fallback model once. If both models are rate-limited, wait for the quota reset; do not assume the fallback always has quota.
- **Microphone unavailable:** allow microphone permission and try Chrome or Edge. You can still type.
- **Sorani voice unavailable:** browser speech services do not support every language on every device. Text chat remains available.

## What comes next — build in safe stages

Do not add all integrations at once. Back up the working version before each stage.

1. **Memory improvements:** editable long-term notes, export, and deletion controls.
2. **Gmail:** read unread-message summaries and prepare reply drafts only. Never send automatically.
3. **Google Tasks:** create tasks only after you approve the action.
4. **PDF tools:** generate reports and documents, with download links.
5. **Research tools:** web research and paper review with source links and clear uncertainty.
6. **Morning briefing:** schedule an 8:30 AM briefing using a Cloudflare Cron Trigger. Confirm the intended timezone before enabling it.
7. **Self-repair:** log errors, diagnose failures, and propose code patches.
8. **Approved self-development:** create a branch, run tests, show you the changes, and deploy only after your approval. Keep a rollback version.

Zhiro must never be allowed to silently rewrite production code, remove its own security checks, expose secrets, or send emails without your approval.

## Free-plan reality

Cloudflare and Google can change free-tier rules, model availability, and quotas. The app may stop responding temporarily if a free quota is reached. A free serverless Worker is not a permanently running autonomous computer: scheduled work runs only when configured triggers execute, and triggers have platform limits.

Check the current Cloudflare limits:
https://developers.cloudflare.com/workers/platform/limits/

Check D1 pricing and quotas:
https://developers.cloudflare.com/d1/platform/pricing/

Check Gemini API pricing and free-tier availability:
https://ai.google.dev/gemini-api/docs/pricing
