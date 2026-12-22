---- MODULE Contract ----
\* sync: 4250bba712d2827218f0b410c96b14a3f92d4843
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:4@4250bba
\* anchor accepted: verification/model.k:4@4250bba
\* anchor post: verification/model.k:4@4250bba
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {14,15,17,18,23,24,26,27,28,29,30}
Observed == {14,15,17,18,23,24,26,27,28,29,30}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:4@4250bba
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
