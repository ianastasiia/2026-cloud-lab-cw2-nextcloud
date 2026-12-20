terraform {
  required_version = ">= 1.0.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.250.0"
    }
  }
}

provider "yandex" {
  folder_id = local.folder_id
  zone      = local.zone
}
