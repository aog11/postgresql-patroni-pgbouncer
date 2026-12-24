#!/bin/bash

for dir in $(ls -d */)
do
	cd $dir
	echo "Destroying `pwd`"
	vagrant destroy -f; echo;
	cd ..
done