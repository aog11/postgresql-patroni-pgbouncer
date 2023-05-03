terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
      version = "4.63.1"
    }
  }
}

provider "google" {
  project = var.project
  region = var.region
  zone = var.zone
}

data "google_compute_network" "default" {
  name = "default"
}

data "google_compute_subnetwork" "default" {
  name = "default"
}

# Configure internet access for VMs
resource "google_compute_router" "router" {
  name    = "router"
  region  = var.region
  network = data.google_compute_network.default.name
}

resource "google_compute_router_nat" "router-nat" {
  name                               = "router-nat"
  router                             = google_compute_router.router.name
  region                             = google_compute_router.router.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

#Public access to haproxy node through ports 31333, 31334
resource "google_compute_firewall" "haproxy_public_access" {
  name    = "fw-public-haproxy-access"
  network = data.google_compute_network.default.name
  source_ranges = [var.user_public_ip]
  target_tags = ["haproxy-server"]

  allow {
    protocol = "tcp"
    ports    = ["31333", "31334"]
  }
}

#PostgreSQL VMs creation
resource "google_compute_instance" "postgres-vm" {
  count = 3
  name = "${var.pgsql_vm_name}${count.index + 1}"
  machine_type = var.machine_type
  tags = ["postgres-servers"]
  network_interface {
    network = data.google_compute_network.default.self_link
  }
  boot_disk {
    initialize_params {
      image = var.vm_image_name
      type = "pd-ssd"
    }
  }
}

#Consul nodes creation
resource "google_compute_instance" "pgbouncer-vm" {
  count = 3
  name = "${var.consul_vm_name}${count.index + 1}"
  machine_type = var.machine_type
  tags = ["consul-servers", "pgbouncer-servers"]
  network_interface {
    network = data.google_compute_network.default.self_link
  }
  boot_disk {
    initialize_params {
      image = var.vm_image_name
      type = "pd-ssd"
    }
  }
}

#HAProxy VM creation
resource "google_compute_instance" "haproxy-vm" {
  name = "${var.haproxy_vm_name}"
  machine_type = var.machine_type
  tags = ["haproxy-server"]
  network_interface {
    network = data.google_compute_network.default.self_link
    access_config {
    }
  }
  boot_disk {
    initialize_params {
      image = var.vm_image_name
      type = "pd-ssd"
    }
  }
}
