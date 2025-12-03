# Bitrix24 cluster automation

Этот каталог содержит плейбуки Ansible и конфигурацию GitLab CI/CD для автоматизации развертывания инфраструктуры Bitrix24 на кластере виртуальных машин.

## Роли и назначение
- **balancer**: Nginx с балансировкой нагрузки на backend-ноды приложения.
- **app**: Nginx + PHP-FPM + PHP-расширения + Memcached для веб-приложения.
- **db**: PostgreSQL с подготовкой базы и пользователя для Bitrix.
- **push**: Redis, Node.js и системный сервис Bitrix Push Server.
- **sphinx**: OpenSearch в режиме single-node для полнотекстового поиска.

## Инвентарь
Пример инвентаря находится в `ansible/inventories/example/hosts.yml` и содержит роли узлов с базовыми переменными: имя домена, бэкенды балансировщика, параметры базы данных и пути установки. Настройки по умолчанию вынесены в `group_vars/all.yml`.

## Запуск вручную
```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook -i inventories/example/hosts.yml playbooks/deploy.yml
```
При необходимости задайте переменные среды `ANSIBLE_PRIVATE_KEY_FILE` и `ANSIBLE_HOST_KEY_CHECKING` для доступа по SSH.

## CI/CD
Файл `.gitlab-ci.yml` запускает два этапа:
1. **lint** – проверяет плейбук `deploy.yml` с помощью `ansible-lint`.
2. **deploy** – выполняет плейбук против инвентаря (по умолчанию `inventories/example/hosts.yml`) из ветки `main` и требует ручного запуска. Для приватного ключа используйте переменную `ANSIBLE_PRIVATE_KEY` в GitLab, она будет сохранена во временный файл перед запуском.

При необходимости поменяйте переменные `INVENTORY_PATH` и `PLAYBOOK_PATH` в `.gitlab-ci.yml`.
