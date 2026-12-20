locals {
  # Каталог Yandex Cloud.
  folder_id = "b1g9s0cgnie04dt751o7"

  # Зона доступности по указанию преподавателя.
  zone = "ru-central1-d"

  # Префикс имен облачных ресурсов.
  prefix = "vvot09"

  # Доменное имя Nextcloud.
  domain = "files.vvot09.itiscl.ru"

  # Путь к публичному SSH-ключу.
  pub-key = "~/.ssh/vvot09_nextcloud.pub"

  # Фактическое имя существующей публичной DNS-зоны.
  dns_zone_name = "vvot09-zone"

  # Адресный диапазон новой подсети.
  subnet_cidr = "10.10.9.0/24"
}
