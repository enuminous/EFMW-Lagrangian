import EFMWLagrangian.Core
import Mathlib.Logic.Relation

/-!
# Church–Rosser analysis for the EFMW polynomial normalizer

This formalizes a deliberately explicit *macro-step* reduction relation:
a polynomial may take one step to the output of the existing `normalize`
function, provided that output differs from the input.

This is not yet a decomposition into the individual sorting, collection,
and zero-elimination rewrite rules. The theorem below therefore establishes
confluence of the normalizer-induced reduction, not confluence of every
possible fine-grained implementation of those operations.
-/

namespace EFMWLagrangian

/-- One macro-reduction step applies the existing canonicalizer. -/
def normalizeStep (p q : Poly) : Prop :=
  q = normalize p ∧ p ≠ q

/-- The macro-step relation has at most one successor from any source. -/
theorem normalizeStep_deterministic (p q r : Poly)
    (hpq : normalizeStep p q) (hpr : normalizeStep p r) : q = r := by
  exact hpq.1.trans hpr.1.symm

/-- Any one-step fork is immediately joinable (indeed, its branches coincide). -/
theorem normalizeStep_local_join (p q r : Poly)
    (hpq : normalizeStep p q) (hpr : normalizeStep p r) :
    ∃ s, Relation.ReflGen normalizeStep q s ∧
      Relation.ReflTransGen normalizeStep r s := by
  have hqr : q = r := normalizeStep_deterministic p q r hpq hpr
  subst r
  exact ⟨q, Relation.ReflGen.refl, Relation.ReflTransGen.refl⟩

/-- Church–Rosser for the reduction relation induced by `normalize`.

Given any two finite reduction sequences from a common polynomial, their
endpoints have a common reduct. This follows from the local diamond property
above using Mathlib's abstract Church–Rosser theorem.
-/
theorem normalizeStep_church_rosser {p q r : Poly}
    (hpq : Relation.ReflTransGen normalizeStep p q)
    (hpr : Relation.ReflTransGen normalizeStep p r) :
    Relation.Join (Relation.ReflTransGen normalizeStep) q r :=
  Relation.church_rosser normalizeStep_local_join hpq hpr

end EFMWLagrangian
