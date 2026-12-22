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

## Releases

Pull requests are squash-merged and their titles are
[Conventional Commits](https://www.conventionalcommits.org/). On every push to
main, [release-please](https://github.com/googleapis/release-please) keeps one
Release PR with the next version and changelog of each package that has
unreleased commits. Merging it tags each released package
(`<package>-v<version>`) and publishes it to pub.dev, dependencies first.

Before 1.0, `fix:` and `feat:` release a patch; `!` or a `BREAKING CHANGE:`
footer releases a minor.

## License

MIT. See [LICENSE](LICENSE).
