% =====================================================================
%  Assignment 2: A Prolog Disease-Diagnosis System
%  Diseases modelled: malaria, typhoid, influenza, common_cold
%  Run with SWI-Prolog:   swipl diagnosis.pl     then   ?- start.
% =====================================================================

:- dynamic has_symptom/1.      % patient facts, asserted at run time
:- dynamic lacks_symptom/1.    % symptoms the patient said "no" to

% ---------------------------------------------------------------------
% (1) FACTS
% ---------------------------------------------------------------------

% disease(Name).
disease(malaria).
disease(typhoid).
disease(influenza).
disease(common_cold).

% disease_symptom(Disease, Symptom, Certainty)
% Certainty (1-10) = how strongly the symptom points to that disease.
% Symptoms overlap between diseases (e.g. fever, headache, fatigue),
% so the rules must distinguish between the diseases.

% Malaria
disease_symptom(malaria, fever,            9).
disease_symptom(malaria, chills,           9).
disease_symptom(malaria, sweating,         7).
disease_symptom(malaria, headache,         5).
disease_symptom(malaria, muscle_pain,      4).
disease_symptom(malaria, nausea,           4).
disease_symptom(malaria, fatigue,          5).

% Typhoid
disease_symptom(typhoid, fever,            9).
disease_symptom(typhoid, abdominal_pain,   8).
disease_symptom(typhoid, headache,         5).
disease_symptom(typhoid, fatigue,          6).
disease_symptom(typhoid, diarrhoea,        6).
disease_symptom(typhoid, loss_of_appetite, 6).

% Influenza
disease_symptom(influenza, fever,          8).
disease_symptom(influenza, cough,          8).
disease_symptom(influenza, muscle_pain,    8).
disease_symptom(influenza, headache,       6).
disease_symptom(influenza, fatigue,        7).
disease_symptom(influenza, sore_throat,    4).

% Common cold
disease_symptom(common_cold, runny_nose,   9).
disease_symptom(common_cold, sneezing,     9).
disease_symptom(common_cold, sore_throat,  6).
disease_symptom(common_cold, cough,        5).
disease_symptom(common_cold, fatigue,      2).

% Core symptoms: ALL must be present for a STRICT diagnosis (approach 1)
core_symptoms(malaria,     [fever, chills, sweating]).
core_symptoms(typhoid,     [fever, abdominal_pain, loss_of_appetite]).
core_symptoms(influenza,   [fever, cough, muscle_pain]).
core_symptoms(common_cold, [runny_nose, sneezing]).

% Minimum certainty (%) needed for the CERTAINTY approach (approach 2)
threshold(50).

% Every symptom the system knows about (used by the interview)
all_symptoms(Symptoms) :-
    setof(S, D^C^disease_symptom(D, S, C), Symptoms).

% ---------------------------------------------------------------------
% (2) RULES
% ---------------------------------------------------------------------

% ---- Approach 1: strict "all symptoms present" (recursive) ----------
% all_present(List): every symptom in List is shown by the patient.
all_present([]).
all_present([S|Rest]) :-
    has_symptom(S),
    all_present(Rest).

strict_diagnosis(Disease) :-
    disease(Disease),
    core_symptoms(Disease, Core),
    all_present(Core).

% ---- Approach 2: certainty / "enough symptoms" (recursive) ----------
% score_list(+Disease, +Symptoms, -Score): sum of certainty factors of
% the symptoms in the list that the patient has.
score_list(_, [], 0).
score_list(D, [S|Rest], Score) :-
    score_list(D, Rest, RestScore),
    (   has_symptom(S), disease_symptom(D, S, W)
    ->  Score is RestScore + W
    ;   Score = RestScore
    ).

% max_score(+Disease, -Max): total certainty available for a disease.
max_score(D, Max) :-
    findall(W, disease_symptom(D, _, W), Ws),
    sum_list(Ws, Max).

% confidence(+Disease, -Percent)
confidence(D, Percent) :-
    findall(S, disease_symptom(D, S, _), Symptoms),
    score_list(D, Symptoms, Score),
    max_score(D, Max),
    Percent is round(100 * Score / Max).

certainty_diagnosis(Disease, Confidence) :-
    disease(Disease),
    confidence(Disease, Confidence),
    threshold(T),
    Confidence >= T.

% Best (most likely) disease: the highest confidence that passes the
% threshold. This is what distinguishes overlapping diseases.
best_diagnosis(Disease, Confidence) :-
    findall(C-D, certainty_diagnosis(D, C), Pairs),
    Pairs \= [],
    keysort(Pairs, Sorted),
    last(Sorted, Confidence-Disease).

% ---------------------------------------------------------------------
% Explanation facility
% ---------------------------------------------------------------------
% explain(+Disease): lists which of the patient's symptoms led to it.
explain(Disease) :-
    disease(Disease),
    findall(S-W, (disease_symptom(Disease, S, W), has_symptom(S)), Matched),
    (   Matched == []
    ->  format("No symptoms of the patient match ~w.~n", [Disease])
    ;   format("Symptoms that point to ~w:~n", [Disease]),
        print_matches(Matched),
        confidence(Disease, C),
        format("Overall confidence: ~w%~n", [C])
    ),
    findall(S, (disease_symptom(Disease, S, _), \+ has_symptom(S)), Missing),
    (   Missing == []
    ->  true
    ;   format("Symptoms of ~w the patient does NOT have: ~w~n",
               [Disease, Missing])
    ).

print_matches([]).
print_matches([S-W|Rest]) :-
    format("  - ~w (certainty weight ~w)~n", [S, W]),
    print_matches(Rest).

% ---------------------------------------------------------------------
% Patient helpers
% ---------------------------------------------------------------------
reset_patient :-
    retractall(has_symptom(_)),
    retractall(lacks_symptom(_)).

% load_patient(+List): non-interactive way to set symptoms (for tests)
load_patient(List) :-
    reset_patient,
    forall(member(S, List), assertz(has_symptom(S))).

% ---------------------------------------------------------------------
% Interactive interface using read/1
% ---------------------------------------------------------------------
% Answer each question with  yes.  or  no.  (note the full stop!)
ask_symptom(S) :-
    atomic_list_concat(Parts, '_', S),
    atomic_list_concat(Parts, ' ', Nice),
    format("Do you have ~w? (yes./no.): ", [Nice]),
    read(Answer),
    (   memberchk(Answer, [yes, y])
    ->  assertz(has_symptom(S))
    ;   memberchk(Answer, [no, n])
    ->  assertz(lacks_symptom(S))
    ;   writeln('Please answer yes. or no.'),
        ask_symptom(S)
    ).

ask_all([]).
ask_all([S|Rest]) :-
    ask_symptom(S),
    ask_all(Rest).

start :-
    writeln('=== Prolog Disease-Diagnosis System ==='),
    writeln('Answer each question with  yes.  or  no.  (include the full stop)'),
    nl,
    reset_patient,
    all_symptoms(Symptoms),
    ask_all(Symptoms),
    nl,
    report.

% report: prints results of both approaches, best diagnosis, explanation
report :-
    writeln('--- Approach 1: strict (all core symptoms present) ---'),
    findall(D, strict_diagnosis(D), Strict),
    (   Strict == []
    ->  writeln('No disease matched ALL of its core symptoms.')
    ;   forall(member(D, Strict), format("Strict diagnosis: ~w~n", [D]))
    ),
    nl,
    writeln('--- Approach 2: certainty factors ---'),
    forall(disease(D),
           ( confidence(D, C), format("  ~w: ~w%~n", [D, C]) )),
    (   best_diagnosis(Best, BC)
    ->  format("~nMost likely diagnosis: ~w (confidence ~w%)~n~n", [Best, BC]),
        explain(Best)
    ;   threshold(T),
        format("~nNo diagnosis: no disease reached the ~w% threshold.~n", [T])
    ),
    nl,
    writeln('Note: this is a teaching system, not medical advice. See a doctor.').
