# SMAART results — half-page working summary
Specific: protect inventory and stock movement information. Measurable: use backup age, recovery duration, checksums and recovery tests. Achievable: small PostgreSQL prototype. Accountable: proposed IT custodian and manager. Relevant: inventory continuity. Time-bound: evidence as at 4 December 2026.

Original S1/S2 mission and numerical targets have not been supplied. The table compares proposed or assignment-defined targets, not purported original goals. Replace with every original target verbatim after retrieving the planning document.

| Target | Actual result | Explanation / status |
|---|---|---|
| Proposed RPO <=24 h | ~107 h 42 min between verified backups 30 Nov–4 Dec | Missed; Docker unavailable, repairs configured; unattended follow-up pending |
| Proposed RTO <=30 min | 2.58 min full CP3 drill | Met in drill only; full outage not measured |
| Daily 02:00 backup | Configured; missed runs occurred | Manual task on 4 Dec successful |
| Seven-day retention | Implemented age-based deletion | Not seven guaranteed restore points |
| Checksum match | True in local and encrypted recovery tests | Demonstrated |
| Matching six count checks | 6/6 for CP4 and encrypted restore | Demonstrated on synthetic data |
| Assignment >=12 commits | 14 reported after the evidence push | Count met; verify final git log |
| Assignment >=8 commit dates | 1 at preparation time | Not attainable by 9 Dec using only new dates; seek genuine older history or teacher guidance |
