#!/bin/bash

cd ~/Vagrant

for dir in $(ls -d */)
do
	cd $dir
	echo "Starting `pwd`"
	vagrant up; echo;
	cd ..
done
