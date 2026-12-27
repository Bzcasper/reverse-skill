
## 2026-08-23 · sgw-auth-audit (R12 api-security, offline-sample, own system)
- Target: local Express server (sgw-sniper), triple-path auth (Firebase RS256 / Supabase GoTrue / Basic).
- Key finding: WebSocket upgrades bypassed framework middleware — auth had to be re-implemented on the
  raw `server.on("upgrade")` event (header OR ?token= for browser clients). Framework gate ≠ socket gate.
- Secondary: missing security headers; alg=none + forged-RS256 both correctly rejected by x509 pinning.
- Lesson: audit WS/SSE/raw-socket paths separately from HTTP middleware in any Express/Hapi review.
