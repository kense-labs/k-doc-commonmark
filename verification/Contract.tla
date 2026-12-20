---- MODULE Contract ----
\* sync: 427909885c7c7b3294a72b6d972a5d9f8f0f363e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@4279098
\* anchor accepted: verification/model.k:5@4279098
\* anchor post: verification/model.k:5@4279098
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,4,5,6,8,9,10,12,13,14,16,17,18,20,21,22,24}
Observed == {1,2,4,5,6,8,9,10,12,13,14,16,17,18,20,21,22,24}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@4279098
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
