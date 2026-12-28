# ARP for .NET

[Español](README_es.md)

An independent C# implementation of the Alxarafe Resource Platform (ARP), a contract-driven approach to enterprise resource metadata and operations. It separates business definitions from storage and presentation so applications can reuse the same semantics without coupling them to a particular database or UI framework.

## What is implemented

- Immutable scalar dictionaries with 17 types, exact numeric validation and JSON/YAML intake.
- CDS read metadata resolution, generation publication and explicit invalidation.
- Storage-neutral LIST/GET execution with optional PostgreSQL, MySQL, MariaDB and SQL Server providers.
- Optional physical metadata persistence and recovery.

The core requires neither ASP.NET nor Entity Framework. SQL providers use `DbConnection` and `DbCommand`; applications supply the driver and fresh closed connections. The ordinary solution does not start databases. Write operations, a general HTTP transport and parity with the PHP runtime are not claimed.

## Architecture

```text
Application
    -> Dictionary / CDS / LIST-GET core
        <- shared SQL reader and metadata layer
            <- PostgreSQL / MySQL-MariaDB / SQL Server providers
```

The semantic authority is [arp-contract](https://github.com/alxarafe/arp-contract). `contract.ref` and `listget-contract.ref` pin the independent contract revisions. Other implementations are not test oracles.

## Getting started

Requirements: Git, Docker and network access for the initial image, contract and locked NuGet restore. Alternatively use a stable .NET 10 SDK. Run from the repository root:

```bash
CONTRACT=$(mktemp -d /tmp/arp-dotnet-contract.XXXXXX)
git clone https://github.com/alxarafe/arp-contract.git "$CONTRACT"
git -C "$CONTRACT" checkout --detach "$(cat contract.ref)"
docker run --rm --user "$(id -u):$(id -g)" \
    -e DOTNET_CLI_HOME=/tmp -e NUGET_PACKAGES=/tmp/nuget \
    -e ARP_CONTRACT_PATH=/contract \
    -v "$PWD:/work" -v "$CONTRACT:/contract:ro" -w /work \
    mcr.microsoft.com/dotnet/sdk:10.0 \
    sh -ec 'dotnet restore Arp.slnx --locked-mode && dotnet test Arp.slnx --no-restore -c Release'
```

## Basic usage

```csharp
using Alxarafe.Arp.Dictionary;

var source = SourceSnapshot.FromUtf8("application", "dictionary:finance", SourceFormat.Json, """
    {"apiVersion":"arp.dictionary/v1","elements":[
      {"id":"finance.amount","type":"DECIMAL","constraints":{"precision":18,"scale":2}}
    ]}
    """);

BuildResult build = new CatalogBuilder().BuildCatalog([source]);
if (!build.IsValid)
{
    // build.Issues includes typed errors and trusted diagnostic provenance.
    // build.Catalog is null; no partial snapshot is exposed.
    return;
}
Catalog catalog = build.Catalog!;
ResolutionResult found = catalog.Resolve("finance.amount");
ElementDescriptor descriptor = found.Descriptor!;
ValidationResult result = catalog.Validate("finance.amount", "1.2300");
// result.IsValid == true; result.NormalizedValue is "1.23"
```

## Documentation and status

- [Getting started](docs/public/en/getting-started/getting-started.md)

- [Documentation index](docs/README.md)
- [Architecture](docs/architecture/README.md)
- [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md)
- [SQL provider evidence and limitations](docs/sql-providers-dotnet-001.md)

This repository is a development implementation. Verification uses locked dependencies and pinned contracts; historical reports do not certify every deployment. No published NuGet package is assumed.

License: [Apache 2.0](LICENSE).
