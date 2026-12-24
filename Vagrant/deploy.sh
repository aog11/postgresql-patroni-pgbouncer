#!/bin/bash

for dir in $(ls -d */)
do
	cd $dir
	echo "Creating `pwd`"
	vagrant up; echo;
	cd ..
done