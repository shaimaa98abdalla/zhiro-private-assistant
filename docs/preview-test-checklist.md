# Zhiro Preview acceptance checklist

Run this checklist only against the Preview URL. Do not use Production for development testing.

## Sign-in and core chat
- [ ] Correct private access code unlocks the app.
- [ ] Incorrect codes are rejected and rate-limited.
- [ ] English, Kurdish Sorani, and Arabic chat replies work.
- [ ] Chat history and saved memories load only after sign-in.
- [ ] Locking the app removes the session code from session storage.

## Attachments
- [ ] TXT/MD/CSV/JSON/LOG text attachment within limits.
- [ ] PDF under 4 MB: ask for a five-bullet summary.
- [ ] JPG/PNG/WebP under 4 MB: ask for a description and visible-text reading.
- [ ] A renamed or mismatched binary file is rejected by server signature validation.
- [ ] A file larger than 4 MB is rejected.
- [ ] DOCX: paragraphs and table text are extracted locally and summarized.
- [ ] XLSX: values from multiple worksheets are extracted and summarized.
- [ ] DOCX/XLSX over the 8,000-character extracted-text limit are rejected.
- [ ] Unsupported legacy Office, macro-enabled, and PowerPoint files are rejected clearly.
- [ ] Chat history stores the attachment name, not the binary file or extracted Office content.

## Voice and installability
- [ ] Microphone permission and speech recognition work in a supported browser.
- [ ] Test English, Kurdish Sorani, and Arabic voice input separately.
- [ ] Read-last-reply and Stop voice controls work.
- [ ] Install Zhiro from a supported browser on desktop or phone.
- [ ] After a successful online sign-in, disconnect the internet and reopen the installed app: the cached app shell appears without requesting the access code again.
- [ ] In offline-shell mode, chat, attachments, memories, microphone and speech controls are disabled; no private chat/history/memory data or access code is cached for offline use.
- [ ] Restore internet: the app returns to the sign-in screen and requires the access code again before any private/server-backed feature is available.
- [ ] Use Lock while online, then go offline: offline shell authorization is cleared and the app must not bypass sign-in.

## Supervised approvals
- [ ] Pending approvals are displayed after sign-in.
- [ ] Only exact approve/reject commands change an approval state.
- [ ] Approval records consent only; it does not execute an external action.

## Known prerequisites not enabled in Preview
- Google Search grounding remains disabled until pricing, quota, and billing are reviewed and the owner explicitly authorizes enabling it.
- Gmail and Google Calendar require an OAuth application, redirect URI, protected credentials, and the owner's interactive account consent.
- Durable background jobs/reminders need a confirmed notification channel and reviewed Cloudflare resource configuration. The current team requests are request-bound.
- Native always-on real-time voice needs a separate streaming integration and reviewed API access; current voice is browser speech recognition/synthesis.

## Release boundary
- This branch is Preview-only. Production deployment and PR merge require a separate explicit owner approval.
