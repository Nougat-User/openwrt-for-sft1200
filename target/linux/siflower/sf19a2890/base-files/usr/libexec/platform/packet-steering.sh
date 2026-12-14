#!/bin/sh
# The 5 GHz wifi interrupt and its tasklet run on CPU3. Doing the ethernet
# receive work there too keeps the wifi TX path on the same CPU, the two
# fight over the wifi driver's TX lock otherwise.

for q in /sys/class/net/*/queues/rx-*/rps_cpus; do
	echo 0 > "$q"
done

[ "$1" = 0 ] && exit 0

for q in /sys/class/net/eth0/queues/rx-*/rps_cpus; do
	echo 8 > "$q"
done

for q in /sys/class/net/phy*-ap*/queues/rx-*/rps_cpus; do
	[ -e "$q" ] && echo f > "$q"
done

exit 0
