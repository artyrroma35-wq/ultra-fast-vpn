# 🔥 ULTRA FAST VPN для России 2026

**Обходим ТСПУ, DPI, белые списки и глушение — с максимальной скоростью.**
**Бесплатно (Oracle Cloud) или от 150 ₽/мес.**

---

## ⚡ Быстрый старт (3 минуты)

### 1. Получить сервер

| Вариант | Цена | Где |
|---------|:----:|-----|
| 🆓 Oracle Cloud Free | **0 ₽** | 4 ARM CPU, 24GB RAM, 200GB NVMe |
| 💰 VDSina | **150 ₽/мес** | 1 vCPU, 1GB RAM, 10GB NVMe, Амстердам |
| 💰 Beget | **210 ₽/мес** | 1 vCPU, 1GB RAM, NVMe, Рига (35ms из РФ!) |

### 2. Запустить установку одной командой

```bash
# Подключись к серверу по SSH и выполни:
bash <(curl -Ls https://raw.githubusercontent.com/artyrroma35-wq/ultra-fast-vpn/main/scripts/deploy.sh)
```

### 3. Подключиться с телефона/ПК

Скрипт выдаст готовые ссылки. Скопируй их в **Hiddify**:
- 📱 [Скачать Hiddify](https://github.com/hiddify/hiddify-next/releases)
- Открыть → "+" → "Добавить профиль из буфера" → Connect

---

## 🧠 Как это работает

```
Ваш трафик → VLESS+REALITY → маскируется под HTTPS Google/Microsoft → 🛡️ DPI не видит
                                  ↓
Ваш трафик → Hysteria 2 → QUIC (как YouTube/HTTP3) → 🚀 Максимальная скорость
```

### Протоколы

| Протокол | Стелс | Скорость | Когда использовать |
|----------|:-----:|:--------:|--------------------|
| **VLESS + Reality** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Всегда. Маскируется под HTTPS.microsoft.com |
| **Hysteria 2** | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Мобильные сети, высокие потери, стриминг |
| **AmneziaWG** | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Роутеры, OpenWrt, Keenetic |

---

## 📂 Структура репозитория

```
ultra-fast-vpn/
├── scripts/
│   ├── deploy.sh              # 🚀 Главный установщик (всё сразу)
│   ├── sing-box-install.sh    # 📦 Sing-box: Reality + Hysteria2
│   ├── 3x-ui-install.sh       # 📡 3X-UI панель с Reality
│   ├── optimize.sh            # ⚡ BBRv3 + sysctl тюнинг
│   └── oracle-setup.sh        # 🆓 Подготовка Oracle Cloud
├── docker/
│   ├── docker-compose.yml     # 🐳 Docker-стек (Xray + Hy2 + AWG)
│   └── .env                   # Переменные для Docker
├── configs/
│   ├── server/                # Серверные конфиги (примеры)
│   └── client/                # Клиентские конфиги и инструкции
├── docs/
│   └── RESEARCH.md            # 📖 Как работает цензура и протоколы
├── README.md                  # Этот файл
└── LICENSE                    # MIT
```

---

## 💎 Сравнение: бесплатно vs 150-250 ₽

| Параметр | Oracle (0 ₽) | VDSina/Beget (150-210 ₽) |
|----------|:----------:|:------------------------:|
| **CPU/RAM** | 4 ядра, 24GB 🏆 | 1 ядро, 1GB |
| **Пинг из РФ** | 50-80 мс | **35-55 мс** 🏆 |
| **Гарантия** | ❌ Нет | ✅ SLA 99.9% 🏆 |
| **Блокировка IP** | Высокий риск | **Низкий риск** 🏆 |
| **Время на setup** | 3-10 дней | **5 минут** 🏆 |
| **Регистрация из РФ** | 🔴 Сложно | 🟢 **2 клика** 🏆 |
| **Скорость** | **~500-700 Мбит/с** 🏆 | ~300-500 Мбит/с |

> **Вердикт:** Начни с VDSina за **150 ₽/мес**. Это стоит меньше шаурмы и работает сразу. Oracle — для энтузиастов с запасным планом.

---

## 🔧 Команды управления

```bash
systemctl status sing-box    # Статус
systemctl restart sing-box   # Перезапуск
journalctl -u sing-box -f    # Логи в реальном времени
nano /etc/sing-box/config.json  # Конфиг
```

---

**🔥 Ultra Fast VPN — потому что интернет должен быть свободным.**
