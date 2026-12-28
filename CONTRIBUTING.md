# Contributing

Read [AGENTS.md](AGENTS.md) and [.editorconfig](.editorconfig) before changing the repository.
Use a focused branch, keep unrelated changes separate and explain the purpose and evidence in the pull request.

## Development and verification

- Use a stable .NET 10 SDK and locked NuGet restore as described in the
  [getting-started guide](docs/public/en/getting-started/getting-started.md).
- Preserve the independent revisions in `contract.ref` and `listget-contract.ref` unless the task
  explicitly changes contract authority. Other runtimes are not semantic test oracles.
- Run relevant tests and use `bash scripts/check-format.sh` to restore locked dependencies and
  verify whitespace formatting across all tracked C# projects, including demo and integration projects.
  Do not reformat unrelated files.
- For physical artifact policy, install `providers/requirements-audit.txt` in an isolated Python
  environment, run `providers/tests/test_generated_physical_guard.py` and run
  `providers/check-generated-physical.py --tree HEAD` against the committed candidate.
- For provider changes, use the [SQL integration guide](docs/public/en/providers/sql.md).
  Keep reports outside the source tree and preserve unrelated Docker resources.
- Run `git diff --check` and inspect the complete change before committing.

## Documentation and review

English is canonical; maintain the Spanish introductory material required by the repository rules.
Preserve historical evidence and distinguish verified behavior from proposals. Check local links and
execute changed public commands in a clean checkout before release.

Describe the scope, exact verification results, limitations and any contract or dependency changes in
review. Do not claim a release or publish packages as part of an unrelated contribution.
