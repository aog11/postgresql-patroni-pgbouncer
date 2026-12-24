# PostgreSQL cluster with Patroni replication

Deployment of a Patroni cluster with Consul as DCS, PgBouncer for connection pooling and HAProxy as the entrypoint for connections to the database servers.

Every database node runs a Consul server, Patroni/PostgreSQL and a PgBouncer that pools connections to its local PostgreSQL. A separate HAProxy node routes clients by asking each node's Patroni REST API about its role:

| Port | Traffic |
|---|---|
| 31333 | HAProxy stats page |
| 31334 | Read-write, to the current primary |
| 31335 | Read-only, balanced across replicas lagging less than `haproxy_max_replica_lag` (default 16MB) |

Replicas are asynchronous, so a read sent to 31335 right after a write may not see it yet.

![image](https://user-images.githubusercontent.com/15926414/163116622-74a780ab-1db6-4b8f-a03f-d3acf25839a0.png)

## Infrastructure deployment with Vagrant

Due to infrastructure constraints, unlike the main branch, this deployment is made locally using Vagrant to create the virtual machines.

```
cd Vagrant/
./deploy.sh
```
> [!NOTE]
> This environment was created from WSL, and in order to get Vagrant, Windows, and WSL to interact, the following adjustments had to be done:
1. Add these variables to `.bashrc.`, this allows Vagrant to use Virtual Box as the provider from the Windows system.
```
export VAGRANT_WSL_ENABLE_WINDOWS_ACCESS="1"
export PATH="$PATH:/mnt/c/Program Files/Oracle/VirtualBox"
```
2. Create symbolic link to a Windows folder for the location of the machine files
```
ln -s /mnt/c/Users/<user>/Documents/Vagrant/ Vagrant
```

## Cluster setup with Ansible
```
cd ansible/
ansible-playbook -i inventory deploy.yml
```

The PostgreSQL major version (default is 17) is set with `postgres_version` in `ansible/vars/main.yml` (supported: 14, 15, 16, 17, 18) or in the command line:
```
ansible-playbook -i inventory deploy.yml -e postgres_version=16
```
The version only applies to new clusters. If a node already has a data directory from another version, the preflight check stops the run before anything is changed; major upgrades have to be done separately with `pg_upgrade`.

Patroni is pinned with `patroni_version`. Changing it on a running cluster upgrades Patroni in maintenance mode: the cluster is paused, Patroni is restarted on the affected nodes while PostgreSQL keeps running, and the cluster is resumed.

## Changelog

This version was tweaked with Claude to address several things:

1. Vagrant environment config files creation.
2. Introduce idempotency to the tasks executed by Ansible. The playbook can now be executed without affecting an existing cluster, observed during the testing done.
3. OS supported versions, the playbook works with RHEL-based systems.
4. Pin the Patroni version and handling a change to it.
5. Extending the PostgreSQL versions supported to install.
6. Readjusting temeplate files
7. Adding `preflight.yml` to check the existing configuration in the nodes before doing any changes to the cluster.
8. Rolling restart of Consul nodes to avoid the cluster losing quorum.
9. Splitting read-write traffic in `haproxy.cfg`.
