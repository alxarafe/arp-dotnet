# Runtime architecture

ARP for .NET separates portable dictionary and read semantics from optional database infrastructure.
The application owns configuration, registration, authorization and connection factories. The runtime
is a library, not an ERP application or HTTP server.

## Project boundaries

| Project | Responsibility |
| --- | --- |
| `Alxarafe.Arp.Dictionary` | Immutable scalar catalogs, CDS resolution, physical catalog orchestration and storage-neutral LIST/GET |
| `Alxarafe.Arp.Cds.Sql` | Shared ADO.NET read pipeline and metadata utilities |
| `Alxarafe.Arp.Cds.PostgreSql` | PostgreSQL observation, read protection and physical YAML persistence mechanisms |
| `Alxarafe.Arp.Cds.MySql` | Shared MySQL/MariaDB observation and reader specializations |
| `Alxarafe.Arp.Cds.SqlServer` | SQL Server observation and reader specialization |

Provider projects depend on the common SQL infrastructure, which depends on the core, not the reverse.
Production providers use ADO.NET abstractions; applications supply drivers and fresh closed connections.
The optional integration executables exercise actual engines independently of ordinary solution tests.

## Execution boundaries

- Scalar builds publish a complete immutable catalog or rejection issues, never a partial catalog.
- Pure CDS resolution compiles registered physical, logical and projection inputs without database I/O.
- Physical observation publishes complete generations and supports explicit invalidation. Local persistence
  does not imply distributed cache coherence or automatic DDL detection.
- `ListGetHost` owns authorization, portable requests, protected keys and cursors, and final publication.
- `IReadCatalog`, `IRecordReader` and `IReadAttempt` separate storage-neutral reads from physical execution.
- `SqlRecordReader` owns the shared bounded, parameterized read pipeline and mandatory completion.
  Engine-specific hooks supply SQL syntax, codecs, observation and physical protection.

Unknown physical facts remain unknown. Compatibility is not authorization, and read support does not
imply write support. Separate requests do not guarantee a common data snapshot.

## Detailed design and implementation records

- [Scalar dictionary internals](../architecture.md)
- [Pure CDS resolution](../cds-read-002.md)
- [Physical observation and persistence](../cds-read-003.md)
- [LIST/GET implementation](../listget-001.md)
- [Storage-neutral host and shared SQL pipeline](../sql-refactor-dotnet-001.md)
- [Provider architecture and restrictions](../sql-providers-dotnet-001.md)
- [Quality and conformance evidence](../qa/README.md)

These implementation records describe successive deliveries. Read earlier scope statements in their
historical context; the later provider report extends the earlier PostgreSQL-only implementation.
