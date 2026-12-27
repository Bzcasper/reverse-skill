# reverse-skill — command shortcuts
# Install: cargo install just  (or apt/brew)
# Usage:  just <command> [args]

# ---- Directory anchors ----
# Package root is wherever RULES.md lives; skills/ sits under it.
 SkillsDir := "skills"
 TestDir   := SkillsDir / "tests"
 Scripts   := SkillsDir / "scripts"
 KaliScripts := "kali/scripts"

# ---- Routing ----
# Run master-route with a hint. Use -- to pass flags after the hint.
# Example: just route "apk jadx smali reverse"
route hint:
    bash {{Scripts}}/master-route.sh --hint "{{hint}}"

# Same, Windows PowerShell
route.ps1 hint:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/master-route.ps1 -Hint "{{hint}}"

# ---- Case init ----
case-init hint:
    bash {{Scripts}}/case-init.sh --hint "{{hint}}"

case-init.ps1 hint:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/case-init.ps1 -Hint "{{hint}}"

# ---- Tool index ----
refresh-tools:
    bash {{Scripts}}/refresh-tool-index.sh

refresh-tools.ps1:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/refresh-tool-index.ps1

# ---- Bootstrap a tool (manifest capability name) ----
bootstrap tool:
    bash {{Scripts}}/bootstrap-reverse.sh "{{tool}}" --start-services

bootstrap.ps1 tool:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/bootstrap-reverse.ps1 -Capability @("{{tool}}") -StartServices

# ---- INDEX.md generation ----
extract-summaries:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/extract-summaries.ps1

# ---- TESTS ----

# Run both available bash tests (routing regression + bootstrap manifest).
# This is the full suite on Linux/macOS/Kali.
test:
    @echo "=== reverse-skill test suite (bash) ==="
    just test-routing
    just test-bootstrap
    @echo "=== ALL PASS ==="

# Routing regression: 173 benchmark cases through master-route.sh + default-root regression.
test-routing:
    bash {{Scripts}}/test-routing.sh

# Bootstrap manifest regression: parser bootstrap + package-manager sinks + pin gate + dirty-source rejection + Kali parity.
test-bootstrap:
    bash {{Scripts}}/test-bootstrap-manifest.sh

# ---- Windows-only tests (PowerShell) ----

# Routing regression (PowerShell). -Quick = minimal subset only.
test-routing.ps1: (test-routing.ps1-quick)
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/test-routing.ps1

test-routing.ps1-quick:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/test-routing.ps1 -Quick

# Coherence check (PowerShell only — routing.json integrity, priority alignment, benchmark ghost check,
# ops artifacts, RULES gates, template headings, supply-chain pins, transition contract).
verify:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/verify-routing-coherence.ps1

# Full smoke aggregator (PowerShell only): verify + parse 11 scripts + Codex UTF-8 regression
# + 9-sample route matrix + Evidence ID immutability.
smoke:
    powershell -NoProfile -ExecutionPolicy Bypass -File {{Scripts}}/smoke.ps1

# ---- Kali ----
kali-refresh-tools:
    bash {{KaliScripts}}/refresh-tool-index.sh

kali-bootstrap tool:
    bash {{KaliScripts}}/bootstrap-reverse.sh "{{tool}}" --start-services

kali-setup:
    bash {{KaliScripts}}/quick-setup.sh

# ---- Idempotent route check: print PRIMARY for a hint without writing scope artifacts ----
route-check hint:
    @bash {{Scripts}}/master-route.sh --hint "{{hint}}" 2>/dev/null | grep -E 'primary|R\d+' || true

# ---- Clean temp artifacts (safe: only removes reverse-skill scratch dirs) ----
clean:
    @rm -rf /tmp/rs-routing-* /tmp/rs-verify-* /tmp/rs-smoke-* /tmp/rs-bootstrap-* 2>/dev/null
    @echo "cleaned reverse-skill scratch dirs"

# ---- Help ----
_help:
    @just --list
