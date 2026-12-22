# Constraint Matrix Analysis

## What Each Package Requires

This table shows the version constraints each package places on shared dependencies.

| Package (version)             | gleam_json | gleam_stdlib | gleam_time | dream_quality | dream_snippets | dream_standards | dream_test |
|-------------------------------|------------|--------------|------------|---------------|----------------|-----------------|------------|
| gleam_json (3.1.0)            | -          | >= 0.51.0    | -          | -             | -              | -               | -          |
| gleam_stdlib (1.0.5)          | -          | -            | -          | -             | -              | -               | -          |
| gleam_time (1.6.0)            | -          | >= 0.44.0    | -          | -             | -              | -               | -          |
| dream_quality (1.0.0) [dev]   | >= 3.0.0   | >= 1.0.0     | -          | -             | -              | -               | -          |
| dream_snippets (1.0.0) [dev]  | -          | >= 1.0.0     | -          | -             | -              | -               | -          |
| dream_standards (1.0.0) [dev] | -          | >= 1.0.0     | -          | >= 1.0.0      | -              | -               | -          |
| dream_test (3.0.0) [dev]      | >= 3.0.2   | >= 0.60.0    | -          | -             | -              | -               | -          |

## Bottleneck Analysis

These packages are forcing the highest minimum versions:

- **gleam_json**: Minimum >= 3.0.2 (forced by: dream_test)
- **gleam_stdlib**: Minimum >= 1.0.0 (forced by: dream_quality, dream_snippets, dream_standards)
- **dream_quality**: Minimum >= 1.0.0 (forced by: dream_standards)



## Interpretation

- If you want to support older versions of a dependency, you need to also
  support older versions of the packages that force it higher.
- Packages marked with `-` don't have a direct dependency on that column's package.
- Packages marked with `[dev]` are dev-dependencies.