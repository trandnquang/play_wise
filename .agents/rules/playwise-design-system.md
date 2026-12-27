---
trigger: glob
globs: "lib/**/screens/*.dart, lib/**/widgets/*.dart, lib/core/theme/*.dart, lib/core/constants/*.dart"
description: "PlayWise Material 3 Modern Dark Slate + Light Design System and Anti-AI-Slop visual guardrails."
---

# PlayWise — Design System & Anti-AI-Slop Rules

## 1. Visual Direction (GG.deals / SteamDB Inspired)
- **Framework**: Customized Material 3 (`useMaterial3: true`) — crisp borders, flat elevation, high data clarity.
- **Default Theme**: Modern Dark Slate (makes HD game cover art pop on 16:9 Chrome). Provide a clean Light Mode toggle in Profile for bright lecture rooms.
- **Typography**: `GoogleFonts.plusJakartaSansTextTheme(...)` (crisp Vietnamese diacritics).
  - ALWAYS apply `fontFeatures: [FontFeature.tabularFigures()]` on prices, discount percentages, and ratings so numbers align vertically.
- **Icons**: Prefer `lucide_icons_flutter` (`LucideIcons.*`) for clean thin-stroke icons across navigation, filters, and action buttons.

## 2. Locked Color Tokens (`lib/core/constants/app_colors.dart`)
- **Dark Mode (Primary)**:
  - Scaffold background: `#0B0F19`
  - Card / Surface: `#131A2A`
  - Elevated Surface / Input fill: `#1A2336`
  - Subtle 1px Border / Divider: `#233044`
  - Text Primary: `#F1F5F9` | Text Secondary: `#94A3B8`
- **Light Mode (Projector Toggle)**:
  - Scaffold background: `#F8FAFC`
  - Card / Surface: `#FFFFFF`
  - Subtle 1px Border / Divider: `#E2E8F0`
  - Text Primary: `#0F172A` | Text Secondary: `#475569`
- **Brand & Semantic Accents (Shared)**:
  - Primary Action (Electric Blue): `#3B82F6`
  - Discount / Target Reached (Emerald): `#10B981`
  - Historical Low / Rating Highlight (Amber): `#F59E0B`
  - Error / Destructive (Rose): `#EF4444`

## 3. Component & Layout Precision
- **Cards**: `elevation: 0`, `borderRadius: 12`, `1px` border (`AppColors.border`), `clipBehavior: Clip.antiAlias`. Add subtle hover border highlight (`MouseRegion` / `InkWell`) on Chrome.
- **DealCard Structure** (strict hierarchy, max 4 data rows below image):
  1. `16:9` HD game cover (`GameThumbnail`) with a crisp top-right emerald discount badge (`-75%`).
  2. Game title (`maxLines: 1` or `2`, `ellipsis`, `fontWeight: FontWeight.w600`).
  3. Store row: small store logo (`StoreLogoBadge`) + store name + subtle expert score chip if `metacritic > 0`.
  4. Price row: bold sale price (`tabularFigures`) + muted strikethrough normal price + quick wishlist heart icon button.
- **Spacing**: Strictly use `AppSizes` (`4, 8, 12, 16, 24, 32`). Keep breathing room generous on desktop Chrome.

## 4. Anti-AI-Slop Prohibitions (NEVER DO THESE)
- NEVER use default Material 3 `Colors.deepPurple`, generic purple-pink gradients, or heavy drop shadows (`elevation > 2`).
- NEVER nest a `Card` inside another `Card`.
- NEVER mix >3 accent colors on a single card or clutter cards with raw walls of text/tags.
- NEVER hardcode `Color(0x...)` or ad-hoc `TextStyle(fontSize: ...)` inside screens; read from `Theme.of(context)` and `AppColors`.
- NEVER use over-rounded pill shapes (`radius > 16`) for content cards or data tables (keep radii sharp-modern: `8` for chips/badges, `10` for buttons/inputs, `12` for cards).
