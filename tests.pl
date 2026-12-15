% Automated demo queries for both approaches (success + failure each).
% Run:  swipl -q -f tests.pl -t run_tests
:- consult(diagnosis).

q(Title, Goal) :-
    format("~n?- ~q.   %% ~w~n", [Goal, Title]),
    (   call(Goal) -> format("true. Result: ~q~n", [Goal]) ; writeln('false.') ).

run_tests :-
    writeln('######## APPROACH 1: STRICT ########'),
    load_patient([fever, chills, sweating, headache]),
    q('SUCCESS: malaria patient', strict_diagnosis(_)),
    load_patient([fever, headache, fatigue]),
    q('FAIL: fever/headache only, no disease fully matched', strict_diagnosis(_)),
    writeln('\n######## APPROACH 2: CERTAINTY ########'),
    load_patient([fever, cough, muscle_pain, headache, fatigue]),
    q('SUCCESS: influenza with confidence', best_diagnosis(_, _)),
    q('explanation', explain(influenza)),
    load_patient([headache]),
    q('FAIL: one vague symptom, below threshold', best_diagnosis(_, _)),
    writeln('\n######## OVERLAP: same fever, different diagnosis ########'),
    load_patient([fever, chills, sweating, headache]),
    q('malaria-pattern', best_diagnosis(_, _)),
    load_patient([fever, abdominal_pain, loss_of_appetite, diarrhoea]),
    q('typhoid-pattern', best_diagnosis(_, _)).
