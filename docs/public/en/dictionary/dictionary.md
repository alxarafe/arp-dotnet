# Scalar dictionaries

The dictionary is an immutable, in-process API in `Alxarafe.Arp.Dictionary`. It does not require a database.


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

The namespace is `Alxarafe.Arp.Dictionary`:

- `SourceSnapshot` owns a defensive copy of source bytes and explicit diagnostic
  provider/source identities. `SourceFormat` selects JSON or YAML. `FromUtf8`
  encodes valid native text strictly; the byte constructor accepts malformed
  snapshots so the builder can return contractual intake errors.
- `CatalogBuilder.BuildCatalog(IEnumerable<SourceSnapshot>)` returns an immutable
  `BuildResult`. Duplicate IDs and invalid sources reject the entire new build.
- `Catalog.Resolve(string)` returns a typed `ResolutionResult`, including a
  descriptor or `ElementNotFound` issue. IDs are case-sensitive and exact.
- `Catalog.Validate(string, object?)` uses the neutral codec: native Boolean for
  BOOLEAN; native String for every other type, including numbers. There are no
  truthiness, numeric-kind, whitespace or locale coercions.
- `ValidationResult.ToProjection()` emits `valid`, ordered `issues`, and
  `normalizedValue` **only on success**. Normalized values are Boolean or String.
- `ElementDescriptor` contains immutable constraints, ordered ENUM literals and
  optional label/description. `ToProjection()` / `ToJson()` expose the complete
  contractual descriptor, with absent optional properties remaining absent.
- `Catalog.ElementIds` is an immutable ordinal-sorted list;
  `GetProvenance(id)` exposes diagnostics separately. `DictionaryIssue` supplies a
  typed error enum and the exact `ContractCode`; `ToProjection()` excludes provenance.

Constraints retain cloned, read-only `JsonElement` values. Numeric metadata stays
JSON Number and preserves its exact source lexeme, including huge integers,
integral decimal spellings and exponent notation. Export never passes through
`double`, `float` or native `decimal`.

Catalogs share no mutable registry or cache. The application owns contexts and
publishes a replacement only after a successful build, for example with
`Interlocked.Exchange(ref activeCatalog, build.Catalog)`. Readers retain their
selected immutable Catalog for a whole operation. Failure cannot mutate an older
snapshot or expose the new build's partial definitions.

## Exactness, parsing and safety

`ExactNumber` uses a BigInteger coefficient and BigInteger decimal exponent.
Source numbers are checked before conversion: at most 256 token characters,
absolute explicit exponent at most 128, and absolute magnitude below 10^128.
Magnitude comparison never expands exponents. Portable scalar numeric lexemes have the
contractual 4096-digit ceiling and are normalized without rounding. Divisibility
uses exact BigInteger arithmetic. Host-sized numeric types are only used for
bounded lengths, counters and calendar/tick operations.

JSON uses System.Text.Json with strict UTF-8 decoding, a token pass rejecting
all duplicate keys and invalid escaped surrogate sequences, and explicit depth
checks before DOM processing. Invalid source Unicode is not replaced by U+FFFD.

The only direct runtime NuGet dependency is **YamlDotNet 18.1.2**. Its events are
read without using object deserialization or custom constructors. Native scalar
resolution implements a disclosed YAML 1.2 JSON-compatible subset: only plain
`null`, `true`, `false` and JSON numeric lexemes get non-string kinds. Quoted
scalars remain strings; `yes/no/on/off`, dates, literal and folded text remain
text. Block and flow collections are supported. Tags, anchors, aliases, merge
keys, directives (including unknown directives), multiple documents and duplicate
mapping keys are rejected. Implicit built-in tag handles inserted by YamlDotNet
are distinguished from source-declared tags. All multiline plain and quoted
continuations are rejected; use literal or folded blocks with optional chomping.
Double-quoted escapes follow JSON; numeric block indentation indicators are rejected.

A dedicated portable-pattern parser and bounded position matcher enforce the ARP
grammar without exposing .NET regex extensions. Native scalar lexical recognizers
use fixed, non-backtracking expressions. Unicode lengths count scalar values;
invalid UTF-16 is rejected. Temporal normalization uses strict Gregorian dates,
explicit offset/tick arithmetic and seven fractional digits without consulting
local timezones. Base64 must decode and re-encode identically.

Default `CatalogLimits`: **1 MiB/source**, **2048 elements/source**, **128 collection
levels/source**. All are configurable. The contract's numeric/pattern ceilings
are fixed independently. Only known input rejections become dictionary issues;
resource failures and programming exceptions are not disguised as invalid values.


See [architecture](../../../architecture.md) and [getting started](../getting-started/getting-started.md).
