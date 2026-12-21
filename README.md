# modular_cli

Packages for building command-line tools that people and AI agents can both
use: every command states what it would change before it changes anything,
answers in text or JSON, and fails with a structured error and an exit code.

## Packages

| Package | Languages | What it is |
|---|---|---|
| [`modular_cli_sdk`](code/packages/modular_cli_sdk/dart) | Dart | The framework: commands, queries, output, errors, help, plan/apply, installation |

More packages of the same family move into this repository: `cli_router`,
`preview_executor`, `skillwire` and `datajack`.

## Layout

```
code/
  packages/
    <package>/
      CHANGELOG.md   # one per package, shared by its languages
      docs/          # the package's own design records
      dart/          # the Dart implementation, as published to pub.dev
docs/                # what concerns the whole family
```

Each package keeps its own version. A path names the language from the start,
so a second implementation is a sibling directory, not a move.

## License

MIT. See [LICENSE](LICENSE).
