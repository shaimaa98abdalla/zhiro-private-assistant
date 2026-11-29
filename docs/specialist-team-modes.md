# Zhiro specialist team modes

Zhiro adapts the specialist-mode concept from [msitarzewski/agency-agents](https://github.com/msitarzewski/agency-agents), a public MIT-licensed collection of specialist agent playbooks.

This implementation is an original, lightweight adaptation for Zhiro's Cloudflare Worker + Gemini architecture. It does not install or run the upstream repository, copy its full agent roster, or create independent background agents.

## Available modes

- Auto specialist coordinator (default)
- Research analyst
- Software engineer and systems architect
- Security reviewer
- Writer and editor
- Patient teacher
- Project and operations planner
- Data and decision analyst
- Product and UX designer
- Personal finance educator

## Runtime behavior

The selected mode is sent with the authenticated chat request. The Worker validates it against a fixed allowlist and adds the corresponding role guidance to the server-side Gemini system instruction. Unknown values fall back to Auto. The selector is a per-message preference; it does not grant tools, permissions, or external-action authority.

All modes inherit Zhiro's privacy and supervised-action rules. They cannot send messages, publish, purchase, change accounts, or execute external actions. Existing approval controls remain separate.

## Scope and limitations

These are specialist prompting modes within one Gemini request, not ten independent AI models or autonomous agents. They share the same model, memory, tools, quotas and cost profile. Auto mode asks Gemini to choose an appropriate discipline internally; it does not launch parallel agents.

## Upstream

- Project: https://github.com/msitarzewski/agency-agents
- License: MIT (see upstream LICENSE)
- Adaptation date: 2026-11-29
