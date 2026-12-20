# Получаем актуальный образ Ubuntu 24.04 LTS.
data "yandex_compute_image" "ubuntu" {
  family    = "ubuntu-2404-lts"
  folder_id = "standard-images"
}

# Получаем информацию о существующей DNS-зоне.
# Terraform не создает и не изменяет саму зону.
data "yandex_dns_zone" "existing" {
  name      = local.dns_zone_name
  folder_id = local.folder_id
}

# Виртуальная сеть.
resource "yandex_vpc_network" "network" {
  name = "${local.prefix}-network"
}

# Подсеть в зоне ru-central1-d.
resource "yandex_vpc_subnet" "subnet" {
  name           = "${local.prefix}-subnet"
  zone           = local.zone
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = [local.subnet_cidr]
}

# Группа безопасности виртуальной машины.
resource "yandex_vpc_security_group" "nextcloud" {
  name        = "${local.prefix}-security-group"
  description = "Security group for Nextcloud"
  network_id  = yandex_vpc_network.network.id

  # Входящие SSH-подключения.
  ingress {
    description    = "Allow SSH"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # Доступ к веб-интерфейсу Nextcloud по HTTP.
  ingress {
    description    = "Allow HTTP"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  # Разрешаем весь исходящий трафик.
  egress {
    description    = "Allow all outgoing traffic"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Виртуальная машина для Nextcloud.
resource "yandex_compute_instance" "nextcloud" {
  name        = "${local.prefix}-nextcloud"
  zone        = local.zone
  platform_id = "standard-v3"

  resources {
    cores         = 4
    memory        = 8
    core_fraction = 100
  }

  # Используем прерываемую виртуальную машину.
  scheduling_policy {
    preemptible = true
  }

  # Загрузочный SSD-диск с Ubuntu 24.04 LTS.
  boot_disk {
    auto_delete = true

    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      type     = "network-ssd"
      size     = 20
    }
  }

  # Сетевой интерфейс с публичным IPv4-адресом.
  network_interface {
    subnet_id = yandex_vpc_subnet.subnet.id
    nat       = true
    security_group_ids = [
      yandex_vpc_security_group.nextcloud.id
    ]
  }

  # Передаем публичный SSH-ключ пользователю ubuntu.
  metadata = {
    ssh-keys = "ubuntu:${file(pathexpand(local.pub-key))}"
  }
}

# A-запись для доступа к Nextcloud по доменному имени.
resource "yandex_dns_recordset" "nextcloud" {
  zone_id = data.yandex_dns_zone.existing.id
  name    = "${local.domain}."
  type    = "A"
  ttl     = 600

  data = [
    yandex_compute_instance.nextcloud.network_interface[0].nat_ip_address
  ]
}

