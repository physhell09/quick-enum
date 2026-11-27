#!/usr/bin/env bash
set -euo pipefail

# quick_enum.sh — быстрый сбор базовой информации о цели
# Только для тестирования собственных или явно разрешённых систем.

if [ "$#" -ne 1 ]; then
  echo "Использование: $0 <target>"
  echo "  target — домен или IP-адрес"
  exit 1
fi

TARGET="$1"
REPORT="report_${TARGET//./_}.txt"

# Проверка наличия зависимостей
for tool in nmap curl dig; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Ошибка: утилита '$tool' не установлена."
    echo "Установите её и запустите скрипт снова (например: sudo apt install $tool)."
    exit 1
  fi
done

echo "=== Начало разведки: $TARGET ===" | tee "$REPORT"
echo "Дата: $(date)" | tee -a "$REPORT"

# --- 1. Проверка доступности (ICMP) ---
echo -e "\n=== Проверка доступности ===" | tee -a "$REPORT"
if ping -c 2 -W 2 "$TARGET" &>/dev/null; then
  echo "Хост отвечает на ICMP" | tee -a "$REPORT"
else
  echo "ICMP заблокирован или хост не отвечает (это нормально, продолжаем)" | tee -a "$REPORT"
fi

# --- 2. Скан портов Nmap ---
echo -e "\n=== Nmap: быстрый скан портов ===" | tee -a "$REPORT"
# -Pn  — не полагаться на ping, сканировать напрямую
# -p-  — все 65535 портов (замените на -F, если нужен только топ-1000)
# --min-rate 1000 — ускорение скана
nmap -Pn -p- --min-rate 1000 "$TARGET" -T4 | tee -a "$REPORT"

# --- 3. HTTP/HTTPS заголовки ---
echo -e "\n=== HTTP/HTTPS заголовки ===" | tee -a "$REPORT"
for proto in http https; do
  echo -e "\n--- ${proto}://${TARGET} ---" | tee -a "$REPORT"
  if headers=$(curl -s -I -m 5 "${proto}://${TARGET}" 2>/dev/null); then
    if [ -n "$headers" ]; then
      echo "$headers" | tee -a "$REPORT"
    else
      echo "Пустой ответ (сервис, вероятно, не работает)" | tee -a "$REPORT"
    fi
  else
    echo "Не удалось получить заголовки для ${proto}" | tee -a "$REPORT"
  fi
done

# --- 4. DNS-разведка (только для доменов) ---
if [[ "$TARGET" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo -e "\n=== Цель — IP-адрес, DNS-разведка пропущена ===" | tee -a "$REPORT"
else
  echo -e "\n=== DNS записи ===" | tee -a "$REPORT"
  for type in A AAAA MX NS TXT; do
    echo -e "\n--- $type ---" | tee -a "$REPORT"
    dig +short "$TARGET" "$type" 2>/dev/null | tee -a "$REPORT"
  done
done

# --- 5. Обратный DNS для IP ---
if [[ "$TARGET" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo -e "\n=== Обратный DNS (PTR) ===" | tee -a "$REPORT"
  dig +short -x "$TARGET" 2>/dev/null | tee -a "$REPORT" || true
fi

echo -e "\n=== Конец разведки ===" | tee -a "$REPORT"
echo "Отчёт сохранён в: $REPORT"
