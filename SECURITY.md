# Security Policy

## Supported Versions

| Version | Supported |
| ------- | --------- |
| 1.x     | Yes       |

## Reporting a Vulnerability

If you discover a security vulnerability, please **do not** open a public issue.
Instead, email the maintainer directly with details of the vulnerability.

We will respond within 48 hours and provide a fix or mitigation plan.

## Security Considerations

- The Gemini API key is passed at build time via --dart-define and is never
  hardcoded in the source code
- No user data or images are stored permanently on device beyond the app session
- The bundled TFLite model is a read-only asset and performs no network calls
