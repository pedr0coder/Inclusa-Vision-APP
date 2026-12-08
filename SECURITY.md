# Security and privacy / Segurança e privacidade

Report suspected vulnerabilities privately to the repository maintainer using GitHub's private vulnerability reporting if enabled. If unavailable, request a private contact channel without posting vulnerability details publicly.

Never publish credentials, real passenger locations, personal data or exploit details in public issues. If a credential is exposed, revoke and rotate it.

Client-side Flutter builds must not contain production API secrets. Treat location and voice data as sensitive, minimize collection and use synthetic data in tests. Transit information must not be relied on for safety-critical navigation without validation.

This is a prototype; no formal security audit or production safety certification is claimed.
