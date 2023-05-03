# PostgreSQL cluster with Patroni replication

Deployment of a Patroni cluster with Consul as DCS, PgBouncer for connection pooling and HAProxy as the entrypoint for connections to the database servers.

![image](https://user-images.githubusercontent.com/15926414/163116622-74a780ab-1db6-4b8f-a03f-d3acf25839a0.png)

## Infrastructure deployment with Terraform
```
cd terraform/
terraform init
terraform plan
terraform apply
```
## Cluster setup with Ansible
```
cd ansible
ansible-playbook deploy.yml
```
## Special thanks and credits to

- [@vitabaks](https://github.com/vitabaks) and contributors for their work in https://github.com/vitabaks/postgresql_cluster

- StackOverflow user [lotjuh](https://stackoverflow.com/users/2166054/lotjuh) for the wrappers to connect to GCP instances from Ansible [here](https://stackoverflow.com/questions/58996471/ansible-gcp-iap-tunnel).