#!/bin/bash

for h in db{1..3}
do
	ssh $h "sudo systemctl stop patroni && sudo rm -rf /var/lib/pgsql/17/main"
done
