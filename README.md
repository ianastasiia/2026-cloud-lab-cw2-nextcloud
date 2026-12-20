# Развёртывание Nextcloud в Yandex Cloud

Учебный проект по дисциплине «Облачные технологии».

## Описание

Автоматизированное развёртывание файлового облачного хранилища Nextcloud в Yandex Cloud.

Инфраструктура создаётся с помощью Terraform, установка и настройка программного обеспечения выполняется посредством Ansible.

Доступ к Nextcloud:

`http://files.vvot09.itiscl.ru/`

## Используемые технологии

| Компонент | Версия |
|---|---|
| Ubuntu | 24.04 LTS |
| Terraform | 1.17.x |
| Yandex Cloud Provider | 0.250.x |
| Ansible Core | 2.16.x |
| Apache | 2.4 |
| PHP | 8.3 |
| PostgreSQL | 16 |
| Nextcloud | 30.0.17 |

Nextcloud устанавливается из официального архива, без Docker и Snap.

## Структура проекта

- `terraform/` — описание облачной инфраструктуры.
- `ansible/` — автоматизация установки Nextcloud.
- `ansible/templates/` — шаблоны конфигурации Apache и PHP.
- `.gitignore` — исключение секретов и временных файлов.
- `.env` — локальные пароли, не публикуется в Git.

## Требования

Для работы необходимы:

- Ubuntu 24.04 или WSL с Ubuntu 24.04.
- Yandex Cloud CLI.
- Terraform.
- Ansible Core.
- Python 3.
- SSH-ключ Ed25519.

## Развёртывание инфраструктуры

Получение IAM-токена:

```bash
export YC_TOKEN="$(yc iam create-token)"
```

Переход в каталог Terraform:

```bash
cd terraform
```

Инициализация:

```bash
terraform init
```

Проверка:

```bash
terraform fmt
terraform validate
terraform plan
```

Создание облачных ресурсов:

```bash
terraform apply
```

Получение публичного IP:

```bash
terraform output -raw vm_public_ip
```

Terraform создаёт виртуальную сеть, подсеть, группу безопасности, виртуальную машину и DNS-запись типа A в существующей публичной DNS-зоне.

Зона доступности: `ru-central1-d`.

## Настройка Ansible

Переход в каталог Ansible:

```bash
cd ../ansible
```

Получение IP созданной виртуальной машины:

```bash
VM_IP="$(terraform -chdir=../terraform output -raw vm_public_ip)"
```

Формирование inventory:

```bash
cat > inventory.ini <<EOF
[nextcloud]
nextcloud-vm ansible_host=${VM_IP} ansible_user=ubuntu ansible_ssh_private_key_file=${HOME}/.ssh/vvot09_nextcloud
EOF
```

Загрузка переменных окружения с паролями:

```bash
set -a
source ../.env
set +a
```

Проверка подключения:

```bash
ansible nextcloud -m ping
```

Запуск Playbook:

```bash
ansible-playbook playbook.yml
```

Playbook устанавливает и настраивает Apache, PostgreSQL, PHP и Nextcloud. Первоначальная установка выполняется командой `occ maintenance:install`.

## Проверка работы

Проверка DNS:

```bash
dig +short files.vvot09.itiscl.ru
```

Проверка DNS-записей в Yandex Cloud:

```bash
yc dns zone list-records vvot09-zone
```

Проверка HTTP:

```bash
curl -sI http://files.vvot09.itiscl.ru/
curl -sI http://$(terraform -chdir=../terraform output -raw vm_public_ip)/
```

Ожидаемый результат — HTTP 200 или 302.

Вход в Nextcloud:

- Логин: `admin`
- Пароль: хранится в локальном `.env`, переменная `NC_ADMIN_PASSWORD`.

## Удаление облачной инфраструктуры

После завершения демонстрации:

```bash
cd ../terraform
terraform destroy
```

Удаляются ресурсы, созданные Terraform для контрольной работы, включая виртуальную машину, сеть, подсеть, группу безопасности и DNS A-запись.

Существующая DNS-зона и сертификат Certificate Manager остаются нетронутыми.

## Безопасность

Пароли администратора и базы данных передаются через переменные окружения.

Файлы `.env`, `terraform.tfstate*`, `.terraform/` и рабочий Ansible inventory не должны публиковаться в репозитории.

В рамках учебного задания используется HTTP без TLS согласно требованиям преподавателя. Такая конфигурация не предназначена для эксплуатации реального облачного хранилища.

