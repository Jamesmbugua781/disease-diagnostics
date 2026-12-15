# Assignment 2: A Prolog Disease-Diagnosis System

## What the project does
An interactive expert system written in SWI-Prolog. It asks the user yes/no
questions about their symptoms (using `read/1`), then diagnoses which of four
diseases they most likely have: **malaria, typhoid, influenza, common cold**.
It diagnoses in two ways (strict and certainty-based), reports a confidence
percentage, and can explain which symptoms led to the diagnosis.

## Files
| File | Purpose |
|------|---------|
| `diagnosis.pl` | The full knowledge base, rules, explanation and interactive interface |
| `tests.pl` | Automated demo queries (success + failure for each approach) |
| `sample_output_tests.txt` | Recorded output of `tests.pl` |
| `sample_output_interactive.txt` | Recorded output of two interactive sessions |
| `README.md` | This file, including the written explanation |

## How to run
1. Install SWI-Prolog (https://www.swi-prolog.org/Download.html, or `sudo apt install swi-prolog`).
2. Unzip the folder and open a terminal inside it.

**Interactive mode**
```
swipl diagnosis.pl
?- start.
```
Answer every question with `yes.` or `no.` **including the full stop** (required by `read/1`).

**Automated demo queries**
```
swipl -q -f tests.pl -t run_tests
```

**Manual queries** (inside `swipl diagnosis.pl`)
```
?- load_patient([fever, chills, sweating]).
?- strict_diagnosis(D).          % Approach 1
?- best_diagnosis(D, Conf).      % Approach 2
?- explain(malaria).             % explanation facility
```

## Requirement checklist
1. **Facts** - `disease/1`, `disease_symptom/3` (symptoms of each disease with a certainty weight), `core_symptoms/2`, and the patient's facts `has_symptom/1` (asserted from the user's answers).
2. **Rules (recursive, both approaches)**
   - Approach 1 (all symptoms): `strict_diagnosis/1` uses the recursive `all_present/1`.
   - Approach 2 (enough symptoms / severity): `certainty_diagnosis/2` uses the recursive `score_list/3` and a 50% threshold.
3. **Queries** - see `sample_output_tests.txt` (a successful and a failed query for each approach). Take screenshots of the same commands from your own terminal for submission.
4. **Overlapping diseases** - fever is shared by malaria, typhoid and influenza; headache and fatigue by several; cough by influenza and cold. `best_diagnosis/2` picks the highest confidence, so the same fever gives *malaria* with chills and sweating but *typhoid* with abdominal pain.
5. **Explanation** - below.
6. **Interactive** - `start/0` uses `read/1`.
7. **Certainty factor** - each symptom-disease link has a weight (1-10); confidence is reported as a percentage.
8. **Explanation facility** - `explain(Disease)` lists the matching symptoms and their weights.

## Written explanation

**Diseases modelled and why.** Malaria, typhoid, influenza and the common cold. They are common, well documented, and (especially in Kenya) frequently confused because they share fever, headache and fatigue. That overlap forces the rules to *distinguish* between diseases rather than always returning one answer.

**How the diagnosis rule works.**
- *Approach 1 (strict):* each disease has a list of core symptoms. The recursive rule `all_present/1` walks the list and succeeds only if the patient has every one. Otherwise there is no diagnosis.
- *Approach 2 (certainty):* each symptom has a weight showing how strongly it points to a disease. The recursive `score_list/3` adds up the weights of the symptoms the patient has. Dividing by the disease's total possible weight gives a confidence percentage. A disease is diagnosed if its confidence is at least 50%, and `best_diagnosis/2` returns the highest one. Because rarer symptoms such as chills (malaria) or abdominal pain (typhoid) carry high weights for one disease only, they decide between diseases that share fever.

**Limitation and how to address it.** The weights are hand-assigned estimates, not derived from real medical data, and the system ignores factors such as symptom duration, severity, age, location and test results, so it can be wrong (e.g. when a patient has two diseases at once). It could be improved by learning the weights from real clinical datasets (or using Bayesian probabilities), adding questions on duration/travel/severity, and having a doctor review the knowledge base.

*This is a teaching project, not medical advice.*
