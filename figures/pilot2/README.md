# Magna Pilot 2

![Damages ratings by injury, liability type and victim carelessness](Magna-Pilot-2-Damages.png)

[Download the figure as a PDF](Magna-Pilot-2-Damages.pdf)

The 319 participants evaluated one case of each liability type. There were 161 participants in the victim-careless condition and 158 in the victim-not-careless condition. Points show mean ratings on the 1–7 scale. Error bars show 95% participant-bootstrap intervals.

## Did causal judgments help explain damages judgments?

**Yes. Both damages judgments showed an indirect effect through the injured person’s perceived contribution.** Describing the injured person as careless increased their perceived contribution to the harm by 0.80 points (95% CI 0.52 to 1.06). Taking perceived company contribution into account, attributing more harm to the injured person was associated with slightly lower compensatory ratings and higher punitive ratings. The company’s perceived contribution showed no clear indirect effect for either kind of damages.

| Difference in ratings, careless minus not careless | Compensatory damages | Punitive damages |
| --- | ---: | ---: |
| Overall effect of the careless description | −0.205 [−0.376, −0.037] | −0.197 [−0.410, 0.016] |
| Indirect effect through the injured person | −0.048 [−0.093, −0.003] | +0.113 [0.052, 0.189] |
| Indirect effect through the company | −0.062 [−0.154, 0.027] | −0.070 [−0.179, 0.030] |

The compensation pathway accounts for a small part of the overall reduction. For punitive damages, the positive indirect effect runs in the opposite direction from the overall estimate. The data leave the overall effect on punitive ratings uncertain. Participants reported their causal judgments, so these associations cannot establish the order in which people reasoned about causation and damages.

## Where did the injured-person pathway show up?

| Liability type | Compensatory damages | Punitive damages |
| --- | ---: | ---: |
| Intentional harm | −0.035 [−0.088, 0.003] | −0.025 [−0.077, 0.006] |
| Negligence | **−0.075 [−0.147, −0.023]** | +0.045 [−0.031, 0.133] |
| Strict liability | **−0.134 [−0.243, −0.050]** | **+0.111 [0.030, 0.222]** |
| Control | −0.037 [−0.154, 0.074] | **+0.132 [0.036, 0.242]** |

Bold entries have individual 95% bootstrap intervals that exclude zero. Only the injured-person pathway to **punitive** damages showed clear evidence of differences across the four liability types (Holm-adjusted *p* = .045). No single pair of types could be distinguished after adjusting for all pairwise comparisons. For **compensation**, the intervals excluded zero in negligence and strict liability, but the evidence for a difference across types was weak (adjusted *p* = .637).

Both analyses pooled the randomized question orders and adjusted for order and assigned case set. The overall model used each participant’s four-case means. Each type-specific model used one case per participant. We estimated the two mediators together for each outcome and resampled whole participants 10,000 times. Excluding the five participants who missed the final attention check gave similar results.

[Model estimates and figure data](../../data/pilot2) · [Analysis code](../../code/R/pilot2)
