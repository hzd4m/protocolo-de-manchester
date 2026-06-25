% =====================================================================
% Classificador de Triagem Hospitalar - Paradigma Logico (Prolog)
% Protocolo de Manchester simplificado.
%
% Filosofia logica respeitada:
%   - Conhecimento expresso como FATOS e REGRAS (clausulas).
%   - SEM assertz/retract: nenhum estado mutavel (exigencia da secao 4.1).
%   - Prioridade modelada por PESO inteiro de gravidade associado a cada
%     cor; a cor final e a de maior peso entre as regras satisfeitas.
%   - O motor usa findall para coletar TODAS as regras verdadeiras.
%
% Testado em SWI-Prolog.
% Executar:  swipl -g principal -t halt triagem.pl
% Ou no REPL: ?- [triagem].  e depois  ?- principal.
% =====================================================================

peso(azul,     0).
peso(verde,    1).
peso(amarelo,  2).
peso(laranja,  3).
peso(vermelho, 4).

tem_sintoma(paciente(_,_,_,Sintomas,_), S) :- member(S, Sintomas).

regra(vermelho, P, 'sintoma: dor_peito')        :- tem_sintoma(P, dor_peito).
regra(vermelho, P, 'sintoma: falta_ar')         :- tem_sintoma(P, falta_ar).
regra(vermelho, paciente(_,_,FC,_,_), 'frequencia_cardiaca > 150') :- FC > 150.

regra(laranja, paciente(T,_,_,_,_), 'temperatura > 39.5')          :- T > 39.5.
regra(laranja, paciente(_,Pr,_,_,_), 'pressao_sistolica > 180')    :- Pr > 180.
regra(laranja, paciente(_,_,FC,_,_), 'frequencia_cardiaca > 120')  :- FC > 120.

regra(amarelo, paciente(T,_,_,_,_), 'temperatura > 38')            :- T > 38.0.
regra(amarelo, paciente(_,Pr,_,_,_), 'pressao_sistolica > 140')    :- Pr > 140.
regra(amarelo, paciente(_,_,_,_,I), 'idade > 70')                  :- I > 70.

regra(verde, paciente(T,_,_,_,_), 'temperatura entre 37.5 e 38')   :- T >= 37.5, T =< 38.0.
regra(verde, paciente(_,Pr,_,_,_), 'pressao_sistolica entre 130 e 140') :- Pr >= 130, Pr =< 140.

justificativas(P, Lista) :-
    findall(Cor-Texto, regra(Cor, P, Texto), Lista).

nivel_mais_grave([], azul).
nivel_mais_grave(Pares, NivelFinal) :-
    Pares \= [],
    findall(Peso-Cor,
            ( member(Cor-_, Pares), peso(Cor, Peso) ),
            PesosCores),
    max_par(PesosCores, _-NivelFinal).

max_par([X], X).
max_par([P1-C1 | Resto], Maior) :-
    max_par(Resto, P2-C2),
    ( P1 >= P2 -> Maior = P1-C1 ; Maior = P2-C2 ).

triagem(P, NivelFinal, Justs) :-
    justificativas(P, Pares),
    nivel_mais_grave(Pares, NivelFinal),
    formatar(Pares, Justs).

formatar([], []).
formatar([Cor-Texto | T], [Linha | TR]) :-
    upcase_atom(Cor, CorMai),
    atomic_list_concat(['[', CorMai, '] ', Texto], Linha),
    formatar(T, TR).

mostra(Titulo, P) :-
    format("=== ~w ===~n", [Titulo]),
    triagem(P, Nivel, Justs),
    upcase_atom(Nivel, NivelMai),
    format("Nivel de urgencia: ~w~n", [NivelMai]),
    writeln("Justificativas:"),
    ( Justs == []
      -> writeln("  (nenhuma regra ativada)")
      ;  forall(member(J, Justs), format("  - ~w~n", [J])) ),
    nl.

principal :-
    mostra('CASO 1 (secao 3)', paciente(39.8, 175, 118, [febre, tontura], 45)),
    mostra('CASO 2 (secao 8)', paciente(39.8, 135, 110, [febre], 72)).
