#Project properties
variable "project" { }

variable "region" { }

variable "zone" { }

#Instance properties
variable "pgsql_vm_name" { }

variable "consul_vm_name" { }

variable "haproxy_vm_name" { }

variable "vm_image_name" {
  default = "rocky-linux-cloud/rocky-linux-8"
}

variable "machine_type" {
  default = "n1-standard-1"
}

#Public IP variable to connect to the VMs
variable "user_public_ip" {
  default = "179.52.155.5"
}
