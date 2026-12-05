# Defense speaking notes
My ROOTED project is a separate PostgreSQL inventory prototype inspired by a visit to Mixue in Muak Lek. It uses synthetic data and does not connect to the company's live system. Inventory loss could interrupt replenishment and make stock movements difficult to trace.

I implemented products, inventory, users, movements and an audit table. The record_sale procedure validates a sale and updates stock within a transaction; an audit trigger records changes. I demonstrated stock changing from 15 to 14 and returning to 15 after rollback.

I configured a daily 02:00 custom-format backup, SHA256 verification and failure retry. I found missed backups when Docker was unavailable. After repairs, a manually triggered scheduled task succeeded. Unattended reliability still requires evidence. A 7z AES-256 archive was decrypted and its hash matched the original. I restored it into an isolated database; all six count checks matched. The latest automated recovery workflow took about 0.956 seconds, which is not a full disaster recovery time. The CP3 full drill took approximately 155 seconds.

The Aiven copy and independent cloud restore were tested with TLS verification and restricted staff permissions. A point-in-time cloud copy is not automatic off-site synchronization. My original RPO is 24 hours and RTO is two hours. I met the RTO in the tested drill, but missed the RPO during backup interruptions. Original 30-day retention and 30-item targets also require improvement. I will present actual outcomes, not claim unverified success.

Demo: show repository, backup log, hash evidence, recovery script output, inventory transaction and rollback, cloud evidence, and the original target comparison. Explain remaining limitations and show genuine peer feedback only if collected.
