# modular_cli

Packages for building command-line tools that people and AI agents can both
use: every command states what it would change before it changes anything,
answers in text or JSON, and fails with a structured error and an exit code.

## Packages

| Package | Languages | What it is |
|---|---|---|
| [`preview_executor`](code/packages/preview_executor/dart) | Dart | Runs an ordered list of steps, each of which says what it would do before anything runs, and holds it to that |
| [`cli_router`](code/packages/cli_router/dart) | Dart | Routes argv to handlers, with words separated by spaces instead of `/` |
| [`modular_cli_sdk`](code/packages/modular_cli_sdk/dart) | Dart | The framework: commands, queries, output, errors, help, plan/apply, installation. Built on the two above |
| [`skillwire`](code/packages/skillwire/dart) | Dart | Deploys agent skills and subagents into AI coding hosts, in the path and file format each host expects |
| [`datajack`](code/packages/datajack/dart) | Dart | The `skill` module any `modular_cli_sdk` CLI mounts to deploy skills through `skillwire` |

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

The Dart packages form one [pub workspace](https://dart.dev/tools/pub/workspaces),
declared in the root `pubspec.yaml`. Run `dart pub get` once, anywhere in the
repository. Each package then resolves its siblings from their folders here,
not from pub.dev, so a change to one package is tested against its dependents
in the same pull request.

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
