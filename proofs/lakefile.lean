import Lake
open Lake DSL

package quantization where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "v4.16.0"

@[default_target]
lean_lib Quantization where
  srcDir := "."
  globs := #[.submodule `Quantization]
