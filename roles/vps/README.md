# Коллекция Ansible: VPS

Коллекция ролей Ansible для настройки VPS.

* [thrnz/docker-wireguard-pia](https://hub.docker.com/r/thrnz/docker-wireguard-pia/tags)

## Зависимости

* Роль common/wireguard

## Контроль handshake WireGuard

У каждого интерфейса `vps_wireguard` можно задать необязательный `handshake_timeout`
(секунды). Тогда каждую минуту запускается watchdog `/opt/check_wg_<interface>.sh`
(cron-файл `/etc/cron.d/ansible_check_wg_<interface>`): если самый старый handshake
среди всех пиров старше порога (или пиры без handshake), выполняется
`systemctl restart wg-quick@<interface>`.
Аналогичный watchdog для контейнера wg-pia настраивается в `tasks/wg_pia.yml`.
