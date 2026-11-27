# =====================================================================
# corridor.spc - GR(1) SPECIFICATION OF THE CORRIDOR MANAGER (delivered)
# FMDHS Assignment 1, Part 3 - Tommaso Belle (VR564554)
# Assumptions: A1 pedestrians (ENVGOAL), A2 mission persistence (ENVTRANS)
# Guarantees: motion, R1-R3 (SYSTRANS); R10 and waiting AGVs enter (SYSGOAL)
# Check: gr1c -r corridor.spc  (expected: Realizable)
# Synthesis: gr1c -t json -o strategy.json corridor.spc
# =====================================================================
# Abstract Layout : 0 = WB , 1 = C1, 2 = C2, 3 = EB


ENV: qa qb ped;
SYS: la [0,3] lb [0,3] ea eb;

ENVINIT: !ped;
ENVTRANS:
  # A2: the mission of a waiting AGV does not change until it crosses
  [](la=0 & qa -> qa')
  & [](la=3 & qa -> qa')
  & [](lb=0 & qb -> qb')
  & [](lb=3 & qb -> qb')
;

ENVGOAL:
  # A1: the pedestrian crossing becomes free infinitely often
  []<>(!ped)
;

SYSINIT: la = 0 & ea & lb = 3 & !eb;


SYSTRANS:
    # a : adjacent moves only, no turning inside the corridor (C1, C3)
    [] (la = 0 -> (la' = 0 | la' = 1))
    & [] (la = 1 & ea -> (la' = 1 | la' = 2))
    & [] (la = 1 & !ea -> (la' = 1 | la' = 0))
    & [] (la = 2 & ea -> (la' = 2 | la' = 3))
    & [] (la = 2 & !ea -> (la' = 2 | la' = 1))
    & [] (la = 3 -> (la' = 3 | la' = 2))
    # a : direction of the last corridor entry
    & [] (la = 0 & la' = 1 -> ea')
    & [] (la = 3 & la' = 2 -> !ea')
    & [] (!(la = 0 & la' = 1) & !(la = 3 & la' = 2) -> (ea' <-> ea))
    # a : crosses only if its mission requires it 
    & [](la = 0 & !qa -> la'=0)  
    & [](la = 3 & !qa -> la'=3)  

    # b: adjacent moves only, no turning inside the corridor (C1, C3)
    & [](lb=1 & eb -> (lb'=1 | lb'=2))
    & [](lb=1 & !eb -> (lb'=1 | lb'=0))
    & [](lb=2 & eb -> (lb'=2 | lb'=3))
    & [](lb=2 & !eb -> (lb'=2 | lb'=1))
    & [](lb=0 -> (lb'=0 | lb'=1))
    & [](lb=3 -> (lb'=3 | lb'=2))
    # b: direction of the last corridor entry
    & [](lb=0 & lb'=1 -> eb')
    & [](lb=3 & lb'=2 -> !eb')
    & [](!(lb=0 & lb'=1) & !(lb=3 & lb'=2) -> (eb' <-> eb))
    # b: crosses only if its mission requires it
    & [](lb=0 & !qb -> lb'=0)
    & [](lb=3 & !qb -> lb'=3)

    # R1: nevere in the ssame corridor cell
    & [] (!(la' = 1 & lb' = 1 ))
    & [] (!(la' = 2 & lb' = 2 ))
    # R1: never swap positions across WB-C1, C1-C2, C2-EB
    & [](!(la=0 & lb=1 & la'=1 & lb'=0))
    & [](!(la=1 & lb=0 & la'=0 & lb'=1))
    & [](!(la=1 & lb=2 & la'=2 & lb'=1))
    & [](!(la=2 & lb=1 & la'=1 & lb'=2))
    & [](!(la=2 & lb=3 & la'=3 & lb'=2))
    & [](!(la=3 & lb=2 & la'=2 & lb'=3))
    # R2: both in the corridor -> same direction
    & [](((la'=1 | la'=2) & (lb'=1 | lb'=2)) -> (ea' <-> eb'))
    # R3: no corridor entry while a pedestrian is on the crossing
    & [](ped -> !((la=0 & la'=1) | (la=3 & la'=2)))
    & [](ped -> !((lb=0 & lb'=1) | (lb=3 & lb'=2)))
;

SYSGOAL:
  # R10: an AGV in the corridor eventually leaves it
  []<>(!(la=1 | la=2))
  & []<>(!(lb=1 | lb=2))
  # an AGV waiting to cross eventually enters the corridor
  & []<>(!((la=0 | la=3) & qa))
  & []<>(!((lb=0 | lb=3) & qb))
;