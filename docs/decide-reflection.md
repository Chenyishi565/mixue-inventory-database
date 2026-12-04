# Decide — reflection draft for student review
Working on the Mixue inventory prototype has shown me that data resilience is not only a technical problem. When a shop cannot find reliable stock information, employees must spend time reconstructing quantities instead of serving customers. A database design is useful only when people can operate it and recover from failures.

The backup failures were an important lesson. A scheduled task looked correct, but Docker was unavailable on several days. A success message or a cloud account is not enough to prove protection. I learned to check the backup age, verify a checksum, restore to a separate database and test that stock movements still work. I also learned to distinguish encryption during a connection from encryption of a stored backup. One encrypted archive does not make all copies secure.

In the future, I would like to work on data problems faced by small organisations that cannot afford a large IT team, such as local retailers, community organisations and schools. I would focus on practical systems, clear instructions, sensible access permissions and affordable recovery plans. The people who use the information should have a voice in deciding how much data loss or downtime is acceptable.

This work belongs where technical skills meet everyday operations. It matters because reliable records support decisions, reduce wasted effort and make responsibilities clearer. The next improvement would be to test instructions with a non-expert, protect every backup and verify off-site recovery regularly. I should be honest about gaps rather than presenting a successful laboratory test as a guarantee for a real shop.

Student review required: confirm that this draft reflects your own experience and future interests; revise in your own words before submission. No peer feedback or personal preference has been independently verified.
