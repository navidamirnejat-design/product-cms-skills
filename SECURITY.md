# Security Policy

This repository contains **instructions and code patterns**, not a running service. The security risk is mainly accidental disclosure and unsafe guidance.

## Do not commit

- Customer data, PII, correspondence, or production database exports.
- API keys, tokens, passwords, private keys, `.env` files.
- Licensed assets, nulled plugins/themes, or vendor binaries you do not have rights to redistribute.
- Screenshots of admin panels containing real user data.

Use placeholders in examples: `example.com`, `admin@example.com`, `<redacted>`, `sk_test_...`.

## If a secret is committed

1. Rotate the secret at the provider immediately.
2. Remove it from the current files.
3. Assume it is compromised; deleting the commit is not enough.
4. Check provider audit logs for use.

## Reporting a problem in a skill

Open a private issue or contact the repository owner. Include:

- Skill id and section.
- The unsafe instruction or code.
- Why it is unsafe.
- A suggested fix.

## Scope

This policy covers the skill content. It does not cover third-party CMSs, plugins, or hosting providers; follow their security advisories separately.
