# Residência+ — Milestone 3: Formal Proof

## Project overview

Formal specification and verification of two critical aspects of **Residência+**:
1. **Monthly Schedule Construction & Publication (`UC-02` / `BC-01`)** — completeness, unavailability conflict prevention, and delegate authorization.
2. **Cleaning Assignment Swap Requests (`UC-03` / `BC-02`)** — eligibility, outdated proposal rejection, and preservation of the published schedule.

Course: Requisitos e Especificações de Software  
University of Coimbra — 2026/2027

## Requirements

- Dafny 4.11.0
- .NET SDK 8.0
- Z3 4.12.1

## Project structure

- `ResidenciaPlus.dfy` — Domain model, predicates, invariants, formal contracts, implementation and verification scenarios.
- `.gitignore` — Excludes generated compilation files and learning exercises.

## Formal verification

Run the following command:

`dafny verify ResidenciaPlus.dfy`

## Execution

Run the following command:

`dafny run ResidenciaPlus.dfy`

## Verification results

The final implementation was verified locally with:

**33 verified, 0 errors**

## Scope

The formal model addresses:

- Complete and conflict-free schedule publication by the authorized floor delegate (`UC-02`).
- Rejection of incomplete, conflicted, or unauthorized publication attempts without altering the draft/published state.
- Eligibility of swap requests (`UC-03`).
- Detection and rejection of outdated proposals.
- Preservation of the published cleaning schedule when creating or rejecting swap requests.
- Correct registration and retrieval of pending requests.
- Preservation of existing requests when an invalid proposal is rejected.

Authentication, graphical interfaces, database persistence and the subsequent acceptance of swap requests are outside the scope of this formal model.

## Version control

Git version control was introduced after the initial implementation and verification phase. Therefore, the repository does not contain the complete history of the earlier development iterations.