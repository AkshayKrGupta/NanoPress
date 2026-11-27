# Contributing to NanoPress

Thanks for your interest in contributing to **NanoPress**! This document outlines how to report issues, suggest features, and submit pull requests.

---

## Reporting Bugs & Requesting Features

Please use the provided GitHub issue templates:
- [Report a Bug](https://github.com/AkshayKrGupta/NanoPress/issues/new?template=bug_report.yml)
- [Request a Feature](https://github.com/AkshayKrGupta/NanoPress/issues/new?template=feature_request.yml)

Please search [existing issues](https://github.com/AkshayKrGupta/NanoPress/issues) before submitting to avoid duplicates. For security vulnerabilities, please refer to [SECURITY.md](SECURITY.md) instead of creating a public issue.

---

## Development Setup

### Prerequisites
- macOS 14.0 (Sonoma) or later
- Xcode 15.0+ or Swift 5.9+ command-line tools

### Building & Running
```bash
# Clone the repository
git clone https://github.com/AkshayKrGupta/NanoPress.git
cd NanoPress

# Build with Swift Package Manager
swift build

# Build universal .app bundle
./scripts/build_app.sh
```

---

## Branching Strategy

- Never commit directly to `main` or `dev`.
- Create your working branch from `dev`:
  ```bash
  git fetch origin dev
  git checkout -b feat/your-feature-name origin/dev   # New features
  git checkout -b fix/your-fix-name origin/dev         # Bug fixes
  ```
- Open pull requests targeting the `dev` branch. Releases are merged from `dev` into `main` after QA.

---

## Commit Message Convention

Please format commit messages as `(flag) message`:
- `(feat)`: New user-facing feature or enhancement
- `(fix)`: Bug fix
- `(ui)`: UI/UX visual adjustments or design system updates
- `(perf)`: Performance improvements / concurrency tuning
- `(docs)`: Documentation updates
- `(chore)`: Maintenance, build scripts, or dependency updates

**Example:**
```bash
git commit -m '(feat) Add WebP export quality preset'
```

---

## Pull Request Guidelines

1. Ensure the code compiles cleanly (`swift build`).
2. Adhere to the [Frost Design System](DESIGN_SYSTEM.md) for any UI changes.
3. Keep pull requests focused on a single concern or feature.
4. Include clear descriptions and before/after screenshots for visual changes.
