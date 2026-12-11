-- SPDX-FileCopyrightText: © 2026, Serhii “GooRoo” Olendarenko
-- SPDX-License-Identifier: BlueOak-1.0.0

import Lean

inductive Operation where
  | add : Int → Operation
  | sub : Int → Operation
  deriving Repr

inductive Condition where
  | always
  | lt : Int → Condition
  | gt : Int → Condition
  deriving Repr

structure Instruction where
  op   : Operation
  cond : Condition
  deriving Repr

def Condition.check (cond : Condition) (acc : Int) : Bool :=
  match cond with
  | .always => true
  | .lt n   => acc < n
  | .gt n   => acc > n

def Operation.apply (op : Operation) (acc : Int) : Int :=
  match op with
  | .add n => acc + n
  | .sub n => n - acc

def Instruction.execute (instr : Instruction) (acc : Int) : Int :=
  if instr.cond.check acc then
    instr.op.apply acc
  else
    acc

def exampleInstruction : Instruction :=
  { op := .add 48, cond := .lt 460 }

-- #eval exampleInstruction
-- #eval exampleInstruction.execute 100
-- #eval exampleInstruction.execute 500

def execute (program : List Instruction) (acc : Int) : Int :=
  program.foldl (fun acc instr => instr.execute acc) acc

-- #eval execute [
--   { op := .add (-3), cond := .always },
--   { op := .sub 93, cond := .always }
-- ] 11

def parseOperation (tokens : List String) : Option Operation :=
  match tokens with
  | ["acc", "+", n] => Operation.add <$> n.toInt?
  | [n, "-", "acc"] => Operation.sub <$> n.toInt?
  | _ => none

def parseCondition (tokens : List String) : Option Condition :=
  match tokens with
  | [] => some .always
  | ["if", "acc", "<", n] => Condition.lt <$> n.toInt?
  | ["if", "acc", ">", n] => Condition.gt <$> n.toInt?
  | _ => none

def parseInstruction (line : String) : Option Instruction := do
  let tokens := line.splitOn " "
  match tokens with
  | "acc" :: "=" :: rest =>
    let op ← parseOperation (rest.take 3)
    let cond ← parseCondition (rest.drop 3)
    return { op := op, cond := cond }
  | _ => none

-- #eval parseInstruction "acc = acc + 48 if acc < 460"
-- #eval parseInstruction "acc = 1538 - acc"
-- #eval parseInstruction "acc = acc + -8 if acc > 1554"
-- #eval parseInstruction "invalid"

def parseProgram (input : String) : Option (List Instruction) :=
  let lines := input.splitOn "\n"
  lines
    |>.map (fun s => s.trimAscii.toString)
    |>.filter (· != "")
    |>.mapM parseInstruction

/-!
# Task 2
-/

structure AccRange where
  lo : Int
  hi : Int
  deriving Repr

def AccRange.valid (r : AccRange) : Option AccRange :=
  if r.lo ≤ r.hi then some r else none

def Operation.inverseRange (op : Operation) (r : AccRange) : AccRange :=
  match op with
  | .add n => ⟨r.lo - n, r.hi - n⟩
  | .sub n => ⟨n - r.hi, n - r.lo⟩

def Condition.restrict
    (cond : Condition) (r : AccRange) (taken : Bool)
    : Option AccRange :=
  match cond, taken with
  | .always, true  => some r
  | .always, false => none
  | .lt n, true  => { r with hi := min r.hi (n - 1) }.valid
  | .lt n, false => { r with lo := max r.lo n }.valid
  | .gt n, true  => { r with lo := max r.lo (n + 1) }.valid
  | .gt n, false => { r with hi := min r.hi n }.valid

def Instruction.inverseRange
    (instr : Instruction) (r : AccRange) : List AccRange :=
  let applied := instr.cond.restrict (instr.op.inverseRange r) true
  let skipped := instr.cond.restrict r false
  applied.toList ++ skipped.toList

-- #eval testInstr.inverseRange ⟨100, 105⟩

def mergeStep (acc : List AccRange) (r : AccRange)
    : List AccRange :=
  match acc with
  | [] => [r]
  | prev :: rest =>
    if r.lo ≤ prev.hi + 1 then
      { prev with hi := max prev.hi r.hi } :: rest
    else
      r :: acc

def mergeRanges (ranges : List AccRange) : List AccRange :=
  let sorted := ranges.mergeSort (fun a b => a.lo ≤ b.lo)
  (sorted.foldl mergeStep []).reverse

-- #eval mergeRanges [
--   ⟨10, 12⟩,
--   ⟨1, 5⟩,
--   ⟨4, 9⟩,
--   ⟨20, 25⟩
-- ]

def executeInverseRanges
    (program : List Instruction) (acc : Int) : List AccRange :=
  program.reverse.foldl
    (fun ranges instr =>
      mergeRanges (ranges.flatMap instr.inverseRange))
    [⟨acc, acc⟩]

def AccRange.size (r : AccRange) : Nat :=
  (r.hi - r.lo + 1).toNat

def solve2 (program : List Instruction) : Nat :=
  (executeInverseRanges program 2026)
    |>.map AccRange.size
    |>.sum

def main (args : List String) : IO Unit := do
  let path := args.headD "day11/data/task.example"
  let input ← IO.FS.readFile path

  match parseProgram input with
  | none => throw (IO.userError "Invalid program")
  | some program =>
    IO.println s!"Part 1: {execute program 2026}"
    IO.println s!"Part 2: {solve2 program}"

/-!
# Proof by AI
-/

def AccRange.contains (r : AccRange) (x : Int) : Prop :=
  r.lo ≤ x ∧ x ≤ r.hi

theorem Operation.inverseRange_correct
    (op : Operation) (r : AccRange) (x : Int) :
    (op.inverseRange r).contains x ↔
      r.contains (op.apply x) := by
  cases op <;>
    simp [Operation.inverseRange, Operation.apply, AccRange.contains] <;>
    omega

def optionContains (r : Option AccRange) (x : Int) : Prop :=
  match r with
  | none => False
  | some r => r.contains x

theorem AccRange.valid_correct (r : AccRange) (x : Int) :
    optionContains r.valid x ↔ r.contains x := by
  unfold AccRange.valid
  split <;>
    simp [optionContains, AccRange.contains] <;>
    omega

theorem Condition.restrict_correct
    (cond : Condition) (r : AccRange)
    (taken : Bool) (x : Int) :
    optionContains (cond.restrict r taken) x ↔
      (r.contains x ∧ cond.check x = taken) := by
  cases cond <;> cases taken
  all_goals
    simp only [Condition.restrict]
    try rw [AccRange.valid_correct]
    simp [Condition.check, optionContains, AccRange.contains] <;>
      omega +splitMinMax

def rangesContain (rs : List AccRange) (x : Int) : Prop :=
  ∃ r ∈ rs, r.contains x

theorem rangesContain_toList (r : Option AccRange) (x : Int) :
    rangesContain r.toList x ↔ optionContains r x := by
  cases r <;>
    simp [rangesContain, optionContains, Option.toList]

theorem rangesContain_append (a b : List AccRange) (x : Int) :
    rangesContain (a ++ b) x ↔
      rangesContain a x ∨ rangesContain b x := by
  simp only [rangesContain, List.mem_append]
  constructor
  · intro ⟨r, hr, hx⟩
    cases hr with
    | inl h => exact Or.inl ⟨r, h, hx⟩
    | inr h => exact Or.inr ⟨r, h, hx⟩
  · intro h
    cases h with
    | inl h =>
      obtain ⟨r, hr, hx⟩ := h
      exact ⟨r, Or.inl hr, hx⟩
    | inr h =>
      obtain ⟨r, hr, hx⟩ := h
      exact ⟨r, Or.inr hr, hx⟩

theorem Instruction.inverseRange_correct
    (instr : Instruction) (r : AccRange) (x : Int) :
    rangesContain (instr.inverseRange r) x ↔
      r.contains (instr.execute x) := by
  simp only [
    Instruction.inverseRange,
    rangesContain_append,
    rangesContain_toList,
    Condition.restrict_correct,
    Operation.inverseRange_correct
  ]
  cases h : instr.cond.check x <;>
    simp [Instruction.execute, h]

theorem AccRange.merge_correct
    (a b : AccRange) (x : Int)
    (hSorted : a.lo ≤ b.lo)
    (hAdjacent : b.lo ≤ a.hi + 1) :
    ({ a with hi := max a.hi b.hi }).contains x ↔
      (a.contains x ∨ b.contains x) := by
  simp only [AccRange.contains]
  omega +splitMinMax

theorem rangesContain_cons
    (r : AccRange) (rs : List AccRange) (x : Int) :
    rangesContain (r :: rs) x ↔
      (r.contains x ∨ rangesContain rs x) := by
  change rangesContain ([r] ++ rs) x ↔ _
  rw [rangesContain_append]
  have h : rangesContain [r] x ↔ r.contains x := by
    simp [rangesContain]
  rw [h]

theorem mergeStep_correct
    (acc : List AccRange) (r : AccRange) (x : Int)
    (hSorted : ∀ p ∈ acc, p.lo ≤ r.lo) :
    rangesContain (mergeStep acc r) x ↔
      (rangesContain acc x ∨ r.contains x) := by
  cases acc with
  | nil =>
    simp [mergeStep, rangesContain]
  | cons prev rest =>
    have hs : prev.lo ≤ r.lo :=
      hSorted prev (by simp)

    by_cases h : r.lo ≤ prev.hi + 1
    · simp [mergeStep, h]
      simp only [
        rangesContain_cons,
        AccRange.merge_correct prev r x hs h
      ]
      simp only [or_left_comm, or_comm]
    · simp [mergeStep, h]
      simp only [rangesContain_cons]
      simp only [or_left_comm, or_comm]

theorem mergeStep_bounded
    (acc : List AccRange) (r : AccRange) (bound : Int)
    (hAcc : ∀ p ∈ acc, p.lo ≤ bound)
    (hR : r.lo ≤ bound) :
    ∀ p ∈ mergeStep acc r, p.lo ≤ bound := by
  intro p hp
  cases acc with
  | nil =>
    simp [mergeStep] at hp
    subst p
    exact hR
  | cons prev rest =>
    by_cases h : r.lo ≤ prev.hi + 1
    · simp [mergeStep, h] at hp
      rcases hp with hp | hp
      · subst p
        exact hAcc prev (by simp)
      · exact hAcc p (by simp [hp])
    · simp [mergeStep, h] at hp
      rcases hp with hp | hp
      · subst p
        exact hR
      · exact hAcc p (by simpa only [List.mem_cons] using hp)

theorem mergeFold_correct
    (rs acc : List AccRange) (x : Int)
    (hSorted : rs.Pairwise (fun a b => a.lo ≤ b.lo))
    (hAcc : ∀ p ∈ acc, ∀ q ∈ rs, p.lo ≤ q.lo) :
    rangesContain (rs.foldl mergeStep acc) x ↔
      (rangesContain acc x ∨ rangesContain rs x) := by
  induction rs generalizing acc with
  | nil =>
    simp [rangesContain]

  | cons r rs ih =>
    have hs := List.pairwise_cons.mp hSorted

    have hCurrent : ∀ p ∈ acc, p.lo ≤ r.lo := by
      intro p hp
      exact hAcc p hp r (by simp)

    have hNext :
        ∀ p ∈ mergeStep acc r, ∀ q ∈ rs, p.lo ≤ q.lo := by
      intro p hp q hq
      exact mergeStep_bounded acc r q.lo
        (fun t ht => hAcc t ht q (by simp [hq]))
        (hs.1 q hq)
        p hp

    change rangesContain
      (rs.foldl mergeStep (mergeStep acc r)) x ↔ _

    rw [ih (acc := mergeStep acc r) hs.2 hNext]
    rw [mergeStep_correct acc r x hCurrent]
    rw [rangesContain_cons]
    exact or_assoc

theorem rangesContain_reverse (rs : List AccRange) (x : Int) :
    rangesContain rs.reverse x ↔ rangesContain rs x := by
  simp only [rangesContain, List.mem_reverse]

theorem mergeRanges_correct (rs : List AccRange) (x : Int) :
    rangesContain (mergeRanges rs) x ↔ rangesContain rs x := by
  let sorted := rs.mergeSort (fun a b => a.lo ≤ b.lo)

  have hSorted : sorted.Pairwise (fun a b => a.lo ≤ b.lo) := by
    have h := List.pairwise_mergeSort
      (le := fun (a b : AccRange) => decide (a.lo ≤ b.lo))
      (by
        intro a b c hab hbc
        simp only [decide_eq_true_eq] at hab hbc ⊢
        omega)
      (by
        intro a b
        simp only [Bool.or_eq_true, decide_eq_true_eq]
        omega)
      rs
    simpa only [decide_eq_true_eq] using h

  have hAcc :
      ∀ p ∈ ([] : List AccRange), ∀ q ∈ sorted, p.lo ≤ q.lo := by
    simp

  change rangesContain (sorted.foldl mergeStep []).reverse x ↔ _

  rw [rangesContain_reverse]
  rw [mergeFold_correct sorted [] x hSorted hAcc]
  simp [rangesContain, sorted]

theorem inverseStep_correct
    (instr : Instruction) (rs : List AccRange) (x : Int) :
    rangesContain (mergeRanges (rs.flatMap instr.inverseRange)) x ↔
      rangesContain rs (instr.execute x) := by
  rw [mergeRanges_correct]
  constructor
  · intro ⟨r, hr, hx⟩
    obtain ⟨s, hs, hr⟩ := List.mem_flatMap.mp hr
    exact ⟨s, hs,
      (Instruction.inverseRange_correct instr s x).mp ⟨r, hr, hx⟩⟩
  · intro ⟨s, hs, hx⟩
    obtain ⟨r, hr, hx⟩ :=
      (Instruction.inverseRange_correct instr s x).mpr hx
    exact ⟨r, List.mem_flatMap.mpr ⟨s, hs, hr⟩, hx⟩

theorem inverseFold_correct
    (program : List Instruction) (rs : List AccRange) (x : Int) :
    rangesContain
      (program.reverse.foldl
        (fun ranges instr =>
          mergeRanges (ranges.flatMap instr.inverseRange))
        rs) x ↔
      rangesContain rs (execute program x) := by
  induction program generalizing x with
  | nil => rfl
  | cons instr rest ih =>
    simp only [
      List.reverse_cons,
      List.foldl_append,
      List.foldl_cons,
      List.foldl_nil,
      execute
    ]
    rw [inverseStep_correct]
    exact ih (instr.execute x)

-- $$
-- \forall P,\ \forall x,y \in \mathbb{Z},\quad
-- x \in \operatorname{inverse}(P,y)
-- \iff \operatorname{execute}(P,x) = y
-- $$
theorem executeInverseRanges_correct
    (program : List Instruction) (x y : Int) :
    rangesContain (executeInverseRanges program y) x ↔
      execute program x = y := by
  unfold executeInverseRanges
  rw [inverseFold_correct]
  simp [rangesContain, AccRange.contains] <;> omega

----------

def separated (rs : List AccRange) : Prop :=
  rs.Pairwise (fun a b => b.hi < a.lo)

theorem mergeStep_separated
    (acc : List AccRange) (r : AccRange)
    (hSep : separated acc)
    (hSorted : ∀ p ∈ acc, p.lo ≤ r.lo) :
    separated (mergeStep acc r) := by
  unfold separated at hSep ⊢
  cases acc with
  | nil =>
    simp [mergeStep]
  | cons prev rest =>
    have hs := List.pairwise_cons.mp hSep
    by_cases h : r.lo ≤ prev.hi + 1
    · have hm : mergeStep (prev :: rest) r =
          { prev with hi := max prev.hi r.hi } :: rest := by
        simp [mergeStep, h]
      rw [hm]
      exact List.pairwise_cons.mpr ⟨hs.1, hs.2⟩
    · have hm : mergeStep (prev :: rest) r =
          r :: prev :: rest := by
        simp [mergeStep, h]
      rw [hm]
      apply List.pairwise_cons.mpr
      refine ⟨?_, hSep⟩
      intro q hq
      rcases List.mem_cons.mp hq with heq | hmem
      · subst q
        omega
      · have h₁ := hs.1 q hmem
        have h₂ := hSorted prev (by simp)
        omega

theorem mergeFold_separated
    (rs acc : List AccRange)
    (hSorted : rs.Pairwise (fun a b => a.lo ≤ b.lo))
    (hAcc : ∀ p ∈ acc, ∀ q ∈ rs, p.lo ≤ q.lo)
    (hSep : separated acc) :
    separated (rs.foldl mergeStep acc) := by
  induction rs generalizing acc with
  | nil =>
    exact hSep
  | cons r rs ih =>
    have hs := List.pairwise_cons.mp hSorted

    have hCurrent : ∀ p ∈ acc, p.lo ≤ r.lo := by
      intro p hp
      exact hAcc p hp r (by simp)

    have hNext :
        ∀ p ∈ mergeStep acc r, ∀ q ∈ rs, p.lo ≤ q.lo := by
      intro p hp q hq
      exact mergeStep_bounded acc r q.lo
        (fun t ht => hAcc t ht q (by simp [hq]))
        (hs.1 q hq)
        p hp

    have hSepNext : separated (mergeStep acc r) :=
      mergeStep_separated acc r hSep hCurrent

    change separated
      (rs.foldl mergeStep (mergeStep acc r))

    exact ih (acc := mergeStep acc r) hs.2 hNext hSepNext

def separatedAsc (rs : List AccRange) : Prop :=
  rs.Pairwise (fun a b => a.hi < b.lo)

theorem mergeRanges_separated (rs : List AccRange) :
    separatedAsc (mergeRanges rs) := by
  let sorted := rs.mergeSort (fun a b => a.lo ≤ b.lo)

  have hSorted : sorted.Pairwise (fun a b => a.lo ≤ b.lo) := by
    have h := List.pairwise_mergeSort
      (le := fun (a b : AccRange) => decide (a.lo ≤ b.lo))
      (by
        intro a b c hab hbc
        simp only [decide_eq_true_eq] at hab hbc ⊢
        omega)
      (by
        intro a b
        simp only [Bool.or_eq_true, decide_eq_true_eq]
        omega)
      rs
    simpa only [decide_eq_true_eq] using h

  have hSep : separated (sorted.foldl mergeStep []) :=
    mergeFold_separated sorted [] hSorted (by simp)
      (by simp [separated])

  change separatedAsc (sorted.foldl mergeStep []).reverse

  unfold separatedAsc
  rw [List.pairwise_reverse]
  exact hSep

theorem inverseFold_separated
    (program : List Instruction) (rs : List AccRange)
    (hSep : separatedAsc rs) :
    separatedAsc
      (program.foldl
        (fun ranges instr =>
          mergeRanges (ranges.flatMap instr.inverseRange))
        rs) := by
  induction program generalizing rs with
  | nil =>
    exact hSep
  | cons instr rest ih =>
    change separatedAsc
      (rest.foldl
        (fun ranges instr =>
          mergeRanges (ranges.flatMap instr.inverseRange))
        (mergeRanges (rs.flatMap instr.inverseRange)))
    exact ih
      (mergeRanges (rs.flatMap instr.inverseRange))
      (mergeRanges_separated (rs.flatMap instr.inverseRange))

theorem executeInverseRanges_separated
    (program : List Instruction) (y : Int) :
    separatedAsc (executeInverseRanges program y) := by
  unfold executeInverseRanges
  apply inverseFold_separated
  simp [separatedAsc]

def AccRange.elements (r : AccRange) : List Int :=
  (List.range r.size).map (fun i => r.lo + Int.ofNat i)

theorem AccRange.elements_correct (r : AccRange) (x : Int) :
    x ∈ r.elements ↔ r.contains x := by
  simp only [
    AccRange.elements,
    List.mem_map,
    List.mem_range,
    AccRange.size,
    Int.ofNat_eq_natCast
  ]
  constructor
  · intro ⟨i, hi, he⟩
    unfold AccRange.contains
    omega
  · intro h
    unfold AccRange.contains at h
    refine ⟨(x - r.lo).toNat, ?_, ?_⟩ <;> omega

theorem AccRange.size_correct (r : AccRange) :
    r.elements.length = r.size := by
  simp [AccRange.elements]

theorem AccRange.elements_nodup (r : AccRange) :
    r.elements.Nodup := by
  unfold AccRange.elements List.Nodup
  rw [List.pairwise_map]
  have h : (List.range r.size).Nodup :=
    List.nodup_range
  refine h.imp ?_
  intro a b hab
  change r.lo + Int.ofNat a ≠ r.lo + Int.ofNat b
  simp only [Int.ofNat_eq_natCast]
  omega

theorem rangesElements_nodup
    (rs : List AccRange)
    (hSep : separatedAsc rs) :
    (rs.flatMap AccRange.elements).Nodup := by
  unfold List.Nodup
  rw [List.pairwise_flatMap]
  constructor
  · intro r _
    exact r.elements_nodup
  · unfold separatedAsc at hSep
    refine hSep.imp ?_
    intro a b hab x hx y hy
    have hxa := (AccRange.elements_correct a x).mp hx
    have hyb := (AccRange.elements_correct b y).mp hy
    unfold AccRange.contains at hxa hyb
    omega

theorem rangesElements_length (rs : List AccRange) :
    (rs.flatMap AccRange.elements).length =
      (rs.map AccRange.size).sum := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    simp [AccRange.size_correct, ih]

theorem rangesElements_correct (rs : List AccRange) (x : Int) :
    x ∈ rs.flatMap AccRange.elements ↔ rangesContain rs x := by
  simp only [
    List.mem_flatMap,
    AccRange.elements_correct,
    rangesContain
  ]

/--
The inverse execution algorithm computes the exact number
of distinct inputs that produce the target value `2026`.

The proof establishes soundness, completeness,
and absence of duplicate solutions.

$$
\forall P,\quad
\operatorname{solve2}(P) =
\left|\{x \in \mathbb{Z} \mid
\operatorname{execute}(P,x)=2026\}\right|
$$
-/
theorem solve2_correct (program : List Instruction) :
    ∃ solutions : List Int,
      solutions.Nodup ∧
      solutions.length = solve2 program ∧
      (∀ x : Int, x ∈ solutions ↔ execute program x = 2026) := by
  let rs := executeInverseRanges program 2026

  refine ⟨rs.flatMap AccRange.elements, ?_, ?_, ?_⟩

  · exact rangesElements_nodup rs
      (executeInverseRanges_separated program 2026)

  · exact rangesElements_length rs

  · intro x
    rw [rangesElements_correct, executeInverseRanges_correct]

#print axioms solve2_correct
