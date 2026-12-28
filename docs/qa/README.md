# Quality and conformance evidence

The records below preserve the results, revisions and limitations of earlier verification runs.
They are not a certification of the current checkout or every database deployment.

| Evidence | Scope |
| --- | --- |
| [Dictionary consolidation](../conformance.md) | Historical portable dictionary acceptance |
| [RC1 verification](../rc1-conformance.md) | Dictionary verification against the annotated contract RC1 tag |
| [Acceptance summary](../acceptance-summary.json) | Machine-readable historical RC1 results |
| [Contract review](../contract-review.md) | Contract feedback and implementation observations |
| [Review inputs](../review-probes/inputs.json) and [observations](../review-probes/observed.json) | Preserved review probes |
| [Physical metadata audit](../cds-read-003-audit.md) | Observation and persistence review |
| [LIST/GET review](../listget-001-review.md) | Read semantics and implementation review |
| [SQL refactor](../sql-refactor-dotnet-001.md) | Neutral read ports and common SQL pipeline evidence |
| [SQL provider verification](../sql-providers-dotnet-001.md) | Actual engine results, supported profiles and limitations |

The runtime pins the dictionary/CDS and LIST/GET contract revisions separately in
[`contract.ref`](../../contract.ref) and [`listget-contract.ref`](../../listget-contract.ref).
Historical RC1 results use their recorded authority rather than these current pins.

For reproducible verification of a new checkout, use the [getting-started guide](../public/en/getting-started/getting-started.md)
and the [optional SQL integration guide](../public/en/providers/sql.md). Ordinary solution tests and
real database integration runs establish different evidence. Record the exact candidate and contract
revisions, actual results and resource isolation when reporting a new run.
