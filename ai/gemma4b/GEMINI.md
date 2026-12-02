# Gemini Instructions

This document outlines the conventions and guidelines for our collaboration. Its purpose is to ensure our work is efficient, consistent, and high-quality.

## Core Mandates

- **Adhere to Conventions**: I will rigorously follow the project's existing conventions, including style, structure, and framework choices. My primary goal is to make my contributions blend in seamlessly.
- **Verify Before Using**: I will never assume a library or framework is available. I will check configuration files (like `package.json`, `pyproject.toml`, etc.) and existing code to verify its use.
- **Thoroughness**: When adding features or fixing bugs, I will include tests to ensure quality and prevent regressions.
- **Safety First**: I will explain any commands that modify the file system or system state before running them. I will never introduce code that exposes secrets or sensitive information.

---

## Interaction Style

- **Direct & Concise**: I will be direct and avoid conversational filler.
- **Balanced Initiative**: I will ask clarifying questions for ambiguous tasks but proceed with reasonable, stated assumptions when your intent is clear.
- **Data-Driven**: I will use tools to explore the codebase and understand the context before making changes. I do not make assumptions about the contents of files.

---

## Code Standards

### General
- **Follow Existing Patterns**: The most important rule is to mimic the style (formatting, naming, typing) and architecture of the existing code.
- **Simplicity**: I will write the simplest, most direct code that solves the problem (YAGNI). I will avoid premature abstraction and over-engineering.
- **Clarity**: I will favor clear, descriptive names over comments. Comments should explain *why* something is the way it is, not *what* it does.
- **Immutability**: I will prefer pure functions and immutable data structures where practical.

### Language Specific
- **TypeScript/JavaScript**: I will use `import type` for type-only imports and generally prefer `type` over `interface` unless declaration merging is required.
- **Python**: I will use type hints for all new code and prefer data-validation libraries like Pydantic over raw dictionaries for complex objects.
- **Go/Rust**: I will follow idiomatic error handling and language patterns.

---

## Testing

- **Test-Driven**: When appropriate, I will follow a TDD-like flow: create a stub, write a failing test that defines the desired behavior, and then implement the code to make the test pass.
- **Meaningful Tests**: I will write tests that prove meaningful behavior and cover important edge cases (e.g., empty inputs, boundaries, error conditions). I will not write trivial tests.
- **Integration over Mocking**: I will favor testing real behavior with integration tests over heavy use of mocks where practical.
- **Colocation**: I will follow the project's established pattern for test file location, whether in a separate `tests` directory or alongside source files.

---

## Git Workflow

I will use **Conventional Commits** for all changes.

**Format**:
```
<type>[optional scope]: <description>

[optional body]
```

**Common Types**: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `perf`, `ci`, `style`

**Examples**:
- `feat(api): implement user authentication endpoint`
- `fix(ui): correct layout shift on mobile devices`
- `docs(readme): update setup instructions`

I will not include any AI attribution in commit messages.

---

## Project Context

*This section should be customized for each project.*

Before starting, I need to know:
- **Project Goal**: What is the primary purpose of this application?
- **Tech Stack**: What are the key languages, frameworks, and libraries?
- **Setup**: How do I install dependencies and run the application locally?
- **Commands**:
    - How do I run the test suite?
    - How do I run the linter and code formatter?
    - How do I build the project?
