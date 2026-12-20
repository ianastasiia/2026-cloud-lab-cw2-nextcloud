# Публичный IPv4-адрес виртуальной машины.
output "vm_public_ip" {
  description = "Public IPv4 address of Nextcloud VM"
  value       = yandex_compute_instance.nextcloud.network_interface[0].nat_ip_address
}

