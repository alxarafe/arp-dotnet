# CDS metadata and resource reads

The pure CDS resolver consumes a validated scalar catalog and registered physical, logical and projection snapshots.
It does not discover databases or read rows. `CdsReadResolver.Resolve` compiles decoded inputs; `ResolveSources`
accepts source snapshots. `CdsReadPublication` publishes successful generations atomically and supports explicit
invalidation. Failed or stale work cannot replace a newer generation.

Optional physical observers obtain database facts; physical YAML persistence is separate from logical authoring.
Only demonstrated compatibility is reported: native names alone do not prove scalar compatibility. The pure
resolver demonstrates inclusive integer interval containment; other dimensions may remain `not-verified`.

Applications invoke `Alxarafe.Arp.Cds.Reads.ListGetHost.Invoke` with a request and `ReadContext`. Register read
targets and supply an authorizer. Authorization precedes metadata resolution; unsupported policies must not be
represented as unrestricted access. LIST uses bounded keyset pagination and GET uses the complete key. There is
no write API or HTTP endpoint implied by this host. Separate requests do not share a guaranteed data snapshot.

For exact interfaces, limits and evidence see [pure CDS resolution](../../../cds-read-002.md),
[physical metadata](../../../cds-read-003.md), [LIST/GET](../../../listget-001.md) and the
[current SQL architecture](../../../sql-refactor-dotnet-001.md).
