# Commit Guide

Use this file before every commit.

## 1) Pre-commit checklist

- Keep each commit focused on one logical change.
- Stage only relevant files (`git add <files>`).
- Review staged diff:
  - `git diff --staged --stat`
  - `git diff --staged`
- Verify behavior (build/tests if available).
- Confirm no temporary/debug files are staged.

## 2) Commit message format (Conventional Commits)

Pattern:

`<type>(<scope>): <short summary>`

Examples:

- `feat(search): add username input validation`
- `fix(ui): prevent empty username navigation`
- `refactor(network): split endpoint builder`
- `docs(commit): add commit quality guide`

Common `type` values:

- `feat`: new feature
- `fix`: bug fix
- `refactor`: internal code change without behavior change
- `perf`: performance improvement
- `test`: tests added/updated
- `docs`: documentation only
- `chore`: tooling/build/config maintenance
- `style`: formatting only (no logic change)

Optional breaking change:

- `feat(api)!: rename follower endpoint`
- Or include footer: `BREAKING CHANGE: ...`

## 3) Quality rules for the subject line

- Use imperative mood (`add`, `fix`, `remove`, `update`).
- Keep it short and specific (prefer <= 72 chars).
- Describe what changed, not how you felt.
- Avoid vague messages like `update code` or `fix stuff`.

## 4) Optional body template

Use when context is needed:

```text
Why:
- ...

What:
- ...

Validation:
- ...
```

## 5) Pre-commit prompt (copy/paste)

```text
Review staged changes and propose the best Conventional Commit message.
Return:
1) type/scope
2) final subject line
3) optional body bullets (why/what/validation)
4) risks or follow-ups
```
