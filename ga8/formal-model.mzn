% MiniZinc model -- GA8 Formaliser's Gauntlet
% Meridian Logistics night-shift packing-line assignment
% instance token: FG-88F03C3568
% jobs J1..J18 across lines M1..M6; minimise total running cost

enum JOBS = { J1, J2, J3, J4, J5, J6, J7, J8, J9, J10, J11, J12, J13, J14, J15, J16, J17, J18 };
enum LINES = { M1, M2, M3, M4, M5, M6 };

array[JOBS,LINES] of int: cost = array2d(JOBS, LINES, [
  11, 13, 8, 13, 2, 10,   %% J1
  1, 9, 11, 9, 9, 7,   %% J2
  8, 13, 13, 8, 8, 1,   %% J3
  11, 13, 7, 1, 12, 13,   %% J4
  2, 12, 10, 8, 10, 11,   %% J5
  3, 10, 10, 8, 9, 12,   %% J6
  9, 12, 1, 11, 13, 10,   %% J7
  8, 12, 8, 7, 3, 7,   %% J8
  9, 11, 3, 9, 11, 11,   %% J9
  13, 12, 7, 1, 9, 7,   %% J10
  8, 9, 8, 1, 10, 12,   %% J11
  7, 10, 12, 9, 9, 3,   %% J12
  9, 11, 13, 1, 10, 12,   %% J13
  7, 9, 9, 1, 2, 10,   %% J14
  10, 3, 7, 7, 9, 13,   %% J15
  10, 1, 12, 7, 7, 12,   %% J16
  13, 8, 1, 7, 13, 13,   %% J17
  9, 1, 8, 8, 7, 11,   %% J18
]);

array[JOBS] of set of LINES: cleared = [
  {M1, M5},   % J1
  {M1, M3, M4},   % J2
  {M2, M6},   % J3
  {M3, M4},   % J4
  {M1, M4},   % J5
  {M1, M2, M5, M6},   % J6
  {M3, M6},   % J7
  {M1, M5},   % J8
  {M3, M4, M6},   % J9
  {M2, M3, M4},   % J10
  {M2, M4, M5, M6},   % J11
  {M1, M6},   % J12
  {M2, M4},   % J13
  {M1, M4, M5, M6},   % J14
  {M1, M2, M3, M4},   % J15
  {M2, M3, M4, M6},   % J16
  {M3, M5, M6},   % J17
  {M2, M4, M6},   % J18
];

array[JOBS] of var LINES: assign;

% Section B: each job only on a cleared line (J10 cleared for M4 per Section G waiver)
constraint forall(j in JOBS)( assign[j] in cleared[j] );

% Section A: no line runs more than 4 jobs
constraint forall(m in LINES)( sum(j in JOBS)(assign[j] = m) <= 4 );

% Section E2 (HARD): line M1 runs exactly 3 jobs
constraint sum(j in JOBS)(assign[j] = M1) = 3;

% Section C: separations -- these pairs never share a line
constraint assign[J15] != assign[J9];
constraint assign[J15] != assign[J4];
constraint assign[J12] != assign[J17];
constraint assign[J16] != assign[J3];
constraint assign[J13] != assign[J3];

% Section D: tier precedence -- first job on a strictly higher-priority (lower-numbered) tier
constraint assign[J6] < assign[J3];
constraint assign[J5] < assign[J13];
constraint assign[J16] < assign[J17];
constraint assign[J16] < assign[J14];

var int: total_cost = sum(j in JOBS)( cost[j, assign[j]] );
constraint total_cost <= 31;   %% objective_target
solve minimize total_cost;

output [ "FG-88F03C3568\n" ] ++ [ show(j) ++ " -> " ++ show(assign[j]) ++ "\n" | j in JOBS ] ++ [ "total=" ++ show(total_cost) ++ "\n" ];
