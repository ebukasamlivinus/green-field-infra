variable "admin_cidr" {
  type        = string
  description = "Trusted administrator public IPv4 address /32"
  validation {
    condition     = can(cidrnetmask(var.admin_cidr)) && endswith(var.admin_cidr, "/32")
    error_message = "Supply a valid IPv4 /32 CIDR."
  }
}
variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/greenfield_lab.pub"
}
variable "storage_account_name" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Use 3-24 lowercase letters or digits."
  }
}
variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}

