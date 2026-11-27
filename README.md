# quick-enum

Быстрый Bash-скрипт для начальной разведки цели (пентест, CTF).

## Что делает

- Проверяет доступность хоста (ICMP).
- Сканирует все TCP-порты через Nmap.
- Снимает HTTP/HTTPS-заголовки.
- Для доменов собирает DNS-записи (A, AAAA, MX, NS, TXT), для IP — обратный PTR.
- Сохраняет всё в отчёт `report_<цель>.txt`.

## Установка и запуск

```bash
git clone <адрес-вашего-репозитория>
cd quick-enum
chmod +x quick_enum.sh
./quick_enum.sh example.com
