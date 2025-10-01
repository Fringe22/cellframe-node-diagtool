# 📋 Cellframe DiagTool - Инструкция по установке для Linux

## 🎯 Что это такое?

**Cellframe DiagTool** - это инструмент диагностики и мониторинга для Cellframe Node. Он собирает информацию о состоянии ноды, системе и отправляет телеметрию для улучшения сети.

## ⚡ Быстрая установка

### Шаг 1: Проверьте, что у вас установлена нода
```bash
# Проверьте, что нода установлена и работает
systemctl status cellframe-node

# Проверьте CLI
/opt/cellframe-node/bin/cellframe-node-cli version
```

### Шаг 2: Установите DiagTool
```bash
# Установите скачанный DEB пакет
sudo dpkg -i cellframe-diagtool-1.0.0-linux.deb

# Если есть ошибки зависимостей, исправьте их:
sudo apt-get install -f
```

### Шаг 3: Готово!
DiagTool автоматически запустится как системная служба.

---

## 📖 Подробная инструкция

### 🔍 Требования

- **Операционная система**: Ubuntu 18.04+ / Debian 10+
- **Cellframe Node**: версия 1.0.0 или выше
- **Права**: sudo для установки
- **Место на диске**: ~1MB

### 📦 Установка

#### 1. Убедитесь, что нода работает
```bash
# Проверьте статус ноды
systemctl status cellframe-node

# Должно показать: Active: active (running)
```

#### 2. Установите DiagTool
```bash
# Перейдите в папку со скачанным файлом
cd ~/Downloads  # или где у вас лежит файл

# Установите пакет
sudo dpkg -i cellframe-diagtool-1.0.0-linux.deb
```

**Что происходит при установке:**
- ✅ Проверяется наличие Cellframe Node
- ✅ Устанавливается исполняемый файл в `/opt/cellframe-node/bin/`
- ✅ Создается конфигурационный файл
- ✅ Настраивается системная служба
- ✅ Служба автоматически запускается

#### 3. Проверьте установку
```bash
# Проверьте статус службы
systemctl status cellframe-diagtool

# Должно показать: Active: active (running)
```

### 🚀 Использование

#### Проверка статуса
```bash
# Статус службы DiagTool
systemctl status cellframe-diagtool

# Статус обеих служб
systemctl status cellframe-node cellframe-diagtool
```

#### Просмотр логов
```bash
# Логи DiagTool
journalctl -u cellframe-diagtool

# Последние 20 записей
journalctl -u cellframe-diagtool -n 20

# Следить за логами в реальном времени
journalctl -u cellframe-diagtool -f
```

#### Управление службой
```bash
# Остановить DiagTool
sudo systemctl stop cellframe-diagtool

# Запустить DiagTool
sudo systemctl start cellframe-diagtool

# Перезапустить DiagTool
sudo systemctl restart cellframe-diagtool

# Отключить автозапуск
sudo systemctl disable cellframe-diagtool

# Включить автозапуск
sudo systemctl enable cellframe-diagtool
```

### ⚙️ Конфигурация

Файл конфигурации находится в `/opt/cellframe-node/etc/diagdata.json`

```bash
# Посмотреть конфигурацию
cat /opt/cellframe-node/etc/diagdata.json

# Отредактировать конфигурацию
sudo nano /opt/cellframe-node/etc/diagdata.json

# После изменений перезапустите службу
sudo systemctl restart cellframe-diagtool
```

**Основные настройки:**
- `enabled`: включить/выключить отправку данных
- `send_data_delay`: интервал отправки (в миллисекундах)
- `allowed_data`: какие данные собирать

### 🔧 Устранение проблем

#### DiagTool не запускается
```bash
# Проверьте логи
journalctl -u cellframe-diagtool -n 50

# Проверьте, что нода работает
systemctl status cellframe-node

# Проверьте CLI ноды
/opt/cellframe-node/bin/cellframe-node-cli version
```

#### Служба не стартует автоматически
```bash
# Проверьте зависимости
systemctl list-dependencies cellframe-diagtool

# Включите автозапуск
sudo systemctl enable cellframe-diagtool
```

#### Ошибки при установке
```bash
# Если ошибка "зависимости не удовлетворены"
sudo apt-get install -f

# Если ошибка "нода не найдена"
# Сначала установите Cellframe Node
```

### 📊 Что делает DiagTool?

**DiagTool собирает и отправляет:**
- 📈 Статус ноды (версия, сети, соединения)
- 💾 Информацию о системе (CPU, RAM, диск)
- 🌐 Состояние сетевых подключений
- 📋 Информацию о блокчейне (последние блоки, мемпул)

**DiagTool НЕ собирает:**
- 🔒 Приватные ключи
- 💰 Информацию о кошельках
- 📄 Личные данные
- 🔐 Пароли или токены

### 🗑️ Удаление

```bash
# Остановить службу
sudo systemctl stop cellframe-diagtool

# Удалить пакет
sudo dpkg -r cellframe-diagtool

# Или полностью с конфигурацией
sudo dpkg --purge cellframe-diagtool
```

---

## 🆘 Поддержка

### Полезные команды для диагностики
```bash
# Проверить все службы Cellframe
systemctl status cellframe-*

# Проверить файлы DiagTool
ls -la /opt/cellframe-node/bin/cellframe-diagtool
ls -la /opt/cellframe-node/etc/diagdata.json

# Проверить версию
/opt/cellframe-node/bin/cellframe-diagtool --version 2>/dev/null || echo "GUI приложение"
```

### Логи для отправки в поддержку
```bash
# Собрать логи для поддержки
journalctl -u cellframe-node -n 50 > node-logs.txt
journalctl -u cellframe-diagtool -n 50 > diagtool-logs.txt
systemctl status cellframe-node cellframe-diagtool > services-status.txt
```

### Контакты
- **Документация**: https://cellframe.net/docs
- **Поддержка**: support@demlabs.net
- **Сообщество**: https://t.me/cellframe

---

## ✅ Проверочный список

После установки убедитесь:

- [ ] `systemctl status cellframe-node` показывает `active (running)`
- [ ] `systemctl status cellframe-diagtool` показывает `active (running)`
- [ ] `/opt/cellframe-node/bin/cellframe-node-cli version` работает
- [ ] В логах нет ошибок: `journalctl -u cellframe-diagtool -n 10`
- [ ] Файл конфигурации существует: `ls /opt/cellframe-node/etc/diagdata.json`

**Если все пункты выполнены - DiagTool работает корректно!** ✅

---

*DiagTool версии 1.0.0 - Инструмент диагностики Cellframe Node*
