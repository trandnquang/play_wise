---
name: playwise-brainstorm
description: Structured UX/UI & layout brainstorming before implementing a PlayWise screen or feature. Proposes 2-3 concrete options with trade-offs to prevent AI Slop and scope creep. Invoke manually with /playwise-brainstorm.
disable-model-invocation: true
---

# PlayWise — Structured UX/UI & Feature Brainstorm

Run this skill BEFORE writing implementation code whenever designing a new screen or refining user experience. Do NOT write code files during this step.

## Steps
1. **Check Constraints First**:
   - Confirm the requested feature stays strictly inside PlayWise scope (no cart/checkout, no secondary game API, no mobile-only packages).
   - Confirm alignment with `playwise-design-system.md` (Modern Dark Slate + Light toggle, Material 3, `Plus Jakarta Sans`, `lucide_icons_flutter`, HD Steam cover + store logos).
2. **Propose 2–3 Concrete Layout/UX Options**:
   - Present a compact comparison table in Vietnamese covering:
     - **Bố cục Chrome 16:9** (desktop-first layout & mobile fallback)
     - **Mật độ thông tin & Trực quan** (how HD covers, store logos, and price hierarchy are showcased)
     - **Độ phức tạp code** (estimated files & whether it uses `Provider` or `setState`)
     - **Rủi ro demo** (overflow, CORS, or lecturer UX confusion)
3. **Recommend 1 Clear Winner**:
   - Highlight the cleanest, lowest-risk option for live presentation and justify why in 2–3 concise bullets.
4. **Output Exact Blueprint**:
   - List the 3–5 files to create/edit and ask the user to approve (or tweak) before running `/playwise-build-feature`.
