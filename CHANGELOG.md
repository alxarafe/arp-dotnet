# Changelog

This file records changes to the runtime and its documentation. Historical implementation
and verification records remain in the [quality evidence index](docs/qa/README.md).
The Unreleased section is not a published package or a normative contract release.

## Unreleased

### Added

- Independent .NET scalar dictionary implementation with 17 portable types and exact validation.
- CDS read resolution, physical observation, generation management and optional persistence.
- Storage-neutral LIST/GET and optional PostgreSQL, MySQL, MariaDB and SQL Server providers.
- English and Spanish introductory documentation, public guides and architecture and QA indexes.
- Contribution guidance and machine-readable documentation entry points.
- CI whitespace formatting checks across all tracked C# projects.

### Changed

- Shared SQL read infrastructure separates portable execution from engine-specific protection.
- Public documentation distinguishes current capabilities, historical evidence and unsupported scope.

### Fixed

- Allman whitespace formatting in demo and SQL integration projects.

### Security

- Updated YamlDotNet from 16.3.0 to 18.1.2 to address a high-severity NuGet advisory.

See the [contract pins](docs/qa/README.md) and provider reports for the scope of verification.
