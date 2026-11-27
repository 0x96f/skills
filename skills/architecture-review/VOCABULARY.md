# Architecture vocabulary

A short version of the `codebase-design` skill's vocabulary. If `codebase-design` is installed, load it instead: it covers the same terms in more depth. Use these terms exactly in briefs, reports, and conversation.

## Terms

- **Module**: anything with an interface and an implementation, at any scale: a function, class, package, or a slice through several tiers. Not "unit", "component", or "service".
- **Interface**: everything a caller must know to use the module correctly: types, plus invariants, ordering constraints, error modes, required configuration, and performance characteristics. Not "API" or "signature", which name only the type-level surface.
- **Implementation**: the code inside a module.
- **Depth**: how much behaviour a caller or test can exercise per unit of interface they must learn. A **deep** module has a lot of behaviour behind a small interface. A **shallow** module's interface is nearly as complex as its implementation.
- **Seam**: a place where behaviour can change without editing that place; where a module's interface lives. Not "boundary".
- **Adapter**: a concrete thing that satisfies an interface at a seam. It names a role, not a size.
- **Leverage**: what callers gain from depth: more capability per unit of interface, paid back across every call site and test.
- **Locality**: what maintainers gain from depth: change, bugs, and verification concentrate in one place.

## Principles

- **The deletion test.** Imagine deleting the module. If complexity disappears, it was a pass-through. If complexity reappears across its callers, it was earning its keep.
- **The interface is the test surface.** Callers and tests cross the same seam. Needing to test past the interface means the module is the wrong shape.
- **One adapter means a hypothetical seam; two adapters mean a real one.** Add a seam only where something actually varies, usually production and test.
- **Depth belongs to the interface, not the implementation.** A deep module may be built from small parts internally, with internal seams its own tests use; they stay out of its interface.

## Dependency categories

Classify a candidate's dependencies. The category decides how the deepened module is tested.

| Category | Example | How to deepen and test |
|---|---|---|
| `in-process` | Pure computation, in-memory state | Merge the modules; test through the new interface. No adapter. |
| `local-substitutable` | Postgres with PGLite, an in-memory filesystem | Run the local stand-in in tests. The seam stays internal. |
| `ports & adapters` | Your own services over a network | Define a port at the seam; HTTP or queue adapter in production, in-memory adapter in tests. |
| `mock` | Third-party services you do not control | Inject the dependency as a port; tests supply a mock adapter. |

## Testing after deepening: replace, don't layer

Write tests at the deepened module's interface and delete the old tests on the shallow modules it absorbed. Tests assert observable outcomes, so they survive internal refactors.
