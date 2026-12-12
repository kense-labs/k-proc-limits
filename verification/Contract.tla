---- MODULE Contract ----
\* sync: 7ee444ccc2ece3d449114683154d8e5beaefc87a
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:4@7ee444c
\* anchor accepted: verification/model.k:4@7ee444c
\* anchor post: verification/model.k:4@7ee444c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {14,15,17,18,23,24,26,27}
Observed == {14,15,17,18,23,24,26,27}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:4@7ee444c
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
