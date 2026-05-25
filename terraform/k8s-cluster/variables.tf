variable "nodes" {
  description = "Список нод кластера"
  type = list(object({
    name    = string
    ip      = string
    role    = string
  }))
  default = [
    { name = "k8s-node-1", ip = "192.168.11.101", role = "master" },
    { name = "k8s-node-2", ip = "192.168.11.102", role = "worker" },
    { name = "k8s-node-3", ip = "192.168.11.103", role = "worker" },
    { name = "k8s-node-4", ip = "192.168.11.104", role = "worker" },
    { name = "k8s-node-5", ip = "192.168.11.105", role = "worker" },
  ]
}

variable "memory_mb" {
  description = "RAM на каждую ноду в мегабайтах"
  default     = 4096
}

variable "vcpu" {
  description = "Количество виртуальных CPU на ноду"
  default     = 2
}

variable "disk_gb" {
  description = "Размер диска в гигабайтах"
  default     = 20
}

variable "ssh_public_key" {
  description = "Публичный SSH ключ для доступа к VM"
  default     = "~/.ssh/k8s-lab.pub"
}
