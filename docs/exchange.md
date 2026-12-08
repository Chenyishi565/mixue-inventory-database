# Exchange — learning from India and Thailand
Sources consulted 4 December 2026. These are external guidance, not evidence of Mixue implementation.

## India: CERT-In
Government of India, Indian Computer Emergency Response Team, advisory CIAD-2025-0018 for micro, small and medium enterprises. https://www.cert-in.org.in/s2cMainServlet?VLCODE=CIAD-2025-0018&pageid=PUBVLNOTES02

The advisory emphasizes affordable security for small firms, regular offline backup, restoration testing and staff awareness. For Mixue, these ideas translate into an inexpensive protected removable copy stored separately, a monthly test restore and a simple shift-leader checklist. The current remote database alone does not meet the offline-copy principle. A large enterprise security operations team is not realistic for this prototype; named staff and an escalation route are more appropriate.

## Thailand: BMSP
Thai technology provider BMSP, article on backup failure impacts and prevention (Thai language). https://www.bmsp.tech/th/knowledge/backup-failure-impact-and-prevention/

The article explains that ransomware may also damage backups sharing the original system or access rights, and discusses keeping multiple copies on separate storage with one separated from the primary system. This applies directly to the unencrypted D: drive and the need to avoid a single shared failure point. Mixue can use a separate encrypted copy, separate credentials and verification before deleting old copies. Enterprise-grade immutable infrastructure may exceed a small shop's budget; it should be evaluated rather than claimed as implemented. A cloud copy that is stale or expires is not sufficient on its own.

## Practical conclusion
Combine the local daily task, protected independent off-site storage, routine recovery drills and staff training. Measure copy age and recovery results rather than simply counting successful configurations. The project demonstrates a portion of these measures; peer testing has now passed with minor assistance; raw-storage encryption, reliable independent scheduled off-site copies and the separate version-2 retest remain open. The 5 December OneDrive download/restore provides evidence for one older snapshot, not ongoing synchronization.
