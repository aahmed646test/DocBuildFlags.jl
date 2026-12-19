# DocBuildFlags.jl

A small Julia package for inspecting documentation-build environments without
disclosing credentials. It returns only booleans and makes no network requests.

```julia
using DocBuildFlags
flags = environment_flags()
flags.ci # true in many CI environments
```

The documentation build prints these booleans once. It never reads or prints
credential values or file contents.
