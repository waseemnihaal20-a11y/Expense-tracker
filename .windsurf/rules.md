# Windsurf Task Kickoff Rule

On every new task or when switching context, ALWAYS read the entire contents of the `docs/` directory before starting any work.

This includes:

- `docs/rules.md`
- `docs/context.md`
- All system READMEs under `docs/systems/`
- `docs/task_log.md` (to understand progress and blockers)

Purpose:

- Ensure current rules, architecture, context, and system integration details are loaded into working memory before execution.
- Avoid context drift and guarantee consistent adherence to project standards.

## Error-Free Completion Rule

- Never stop editing or consider a task done while the code has errors or failing analysis. Resolve or track all errors before closing a task.
- Always run `flutter analyze` (and CI checks when applicable) after significant refactors. Address surfaced issues immediately.

## Model JSON Parsing Standard

- Every domain model under `lib/models/` must provide a `fromJson(Map<String, dynamic>)` factory. If an API omits contextual IDs (e.g., `userId`), the factory may accept required named parameters (e.g., `{required String userId}`) to complete construction.
- Services must construct domain models using `Model.fromJson(...)` instead of ad-hoc map unpacking.
- Services persist domain models by converting to Drift companions via domain-to-Drift mapping extensions (e.g., `model.toXxxDrift()`).

## UI and UX Standards

- Craft a UI and UX in IOS standards.
- Use simple and clean animations and transitions without any animation controller.
- Use adaptive branding and typography (Lexend) applied globally.
- Use adaptive colors and themes.
- Build a responsive UI that works on all screen sizes.
- Use adaptive layouts and spacing.
- Use adaptive icons and images.