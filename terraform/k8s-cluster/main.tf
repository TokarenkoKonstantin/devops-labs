resource "libvirt_network" "k8s" {
  name      = "k8s-net"
  mode      = "nat"
  domain    = "k8s.local"
  addresses = ["192.168.11.0/24"]
  dhcp { enabled = true }
  dns  { enabled = true }
}

resource "libvirt_volume" "base" {
  name   = "ubuntu-24.04-base.qcow2"
  source = "/var/lib/libvirt/images/ubuntu-24.04-cloud.img"
  format = "qcow2"
  pool   = "default"
}

resource "libvirt_volume" "node" {
  for_each       = { for node in var.nodes : node.name => node }
  name           = "${each.key}.qcow2"
  base_volume_id = libvirt_volume.base.id
  size           = var.disk_gb * 1073741824
  format         = "qcow2"
  pool           = "default"
}

resource "libvirt_cloudinit_disk" "node" {
  for_each = { for node in var.nodes : node.name => node }
  name     = "${each.key}-cloudinit.iso"
  pool     = "default"

  user_data = templatefile("${path.module}/cloud-init/user-data.yaml", {
    hostname       = each.key
    ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key)))
  })

  network_config = templatefile("${path.module}/cloud-init/network-config.yaml", {
    ip_address = each.value.ip
  })
}

resource "libvirt_domain" "node" {
  for_each  = { for node in var.nodes : node.name => node }
  name      = each.key
  memory    = var.memory_mb
  vcpu      = var.vcpu
  cloudinit = libvirt_cloudinit_disk.node[each.key].id

  cpu { mode = "host-passthrough" }

  disk {
    volume_id = libvirt_volume.node[each.key].id
  }

  network_interface {
    network_id     = libvirt_network.k8s.id
    wait_for_lease = false
  }

  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }

  graphics {
    type        = "vnc"
    listen_type = "address"
    autoport    = true
  }

  autostart = true
}

output "nodes" {
  value = {
    for name, domain in libvirt_domain.node :
    name => domain.network_interface[0].addresses
  }
}
