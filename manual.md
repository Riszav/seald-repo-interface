# Seald Interface — Инструкция по использованию

Пошаговая инструкция по запуску и работе с веб-интерфейсом Seald.

---

## Шаг 1. Установить Node.js

Убедитесь, что установлен Node.js 18+ и npm 9+:

```bash
node -v    # должен вывести v18.x или выше
npm -v     # должен вывести 9.x или выше
```

Если не установлен — поставить через Homebrew (macOS):

```bash
brew install node
```

## Шаг 2. Установить sealdctl

### macOS (Apple Silicon / arm64)

```bash
curl -fsSL -o /tmp/sealdctl.tar.gz https://github.com/DawnBreather/gitseal/releases/download/v0.1.5/sealdctl_0.1.5_darwin_arm64.tar.gz
tar xzf /tmp/sealdctl.tar.gz -C /tmp
mkdir -p ~/.local/bin
cp /tmp/sealdctl ~/.local/bin/
```

Добавить `~/.local/bin` в PATH (если ещё не добавлен), в `~/.zshrc`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### macOS (Intel / amd64)

```bash
curl -fsSL -o /tmp/sealdctl.tar.gz https://github.com/DawnBreather/gitseal/releases/download/v0.1.5/sealdctl_0.1.5_darwin_amd64.tar.gz
tar xzf /tmp/sealdctl.tar.gz -C /tmp
mkdir -p ~/.local/bin
cp /tmp/sealdctl ~/.local/bin/
```

### Linux (amd64)

```bash
curl -fsSL -o /tmp/sealdctl.tar.gz https://github.com/DawnBreather/gitseal/releases/download/v0.1.5/sealdctl_0.1.5_linux_amd64.tar.gz
tar xzf /tmp/sealdctl.tar.gz -C /tmp
sudo cp /tmp/sealdctl /usr/local/bin/
```

### Из исходников (Go 1.26+)

```bash
go install github.com/dawnbreather/gitseal/cmd/sealdctl@latest
```

### Проверить

```bash
sealdctl version
# sealdctl 0.1.5 (go1.26.5 darwin/arm64)
```

> Все релизы: https://github.com/DawnBreather/gitseal/releases

---

## Шаг 3. Настроить SSH-ключ

SSH-ключ нужен для операций seal/unseal и клонирования репозиториев.

```bash
# Добавить ключ в SSH-агент
ssh-add ~/.ssh/id_ed25519

# Проверить, что ключ добавлен
ssh-add -l

# Проверить доступ к GitLab
ssh -T git@gitlab.geekstudio.kg
```

SSH-ключ должен быть добавлен в GitLab: **Profile → SSH Keys**.

---

## Шаг 4. Установить зависимости проекта

Перейти в папку проекта и запустить установку:

```bash
cd seald-repo-interface
npm run install:all
```

Команда установит зависимости для корневого проекта, backend и frontend.

---

## Шаг 5. Запустить приложение

```bash
npm run dev
```

Запустятся два сервера:
- **Backend** (Express) → `http://localhost:3001`
- **Frontend** (Vite + React) → `http://localhost:5173`

Открыть в браузере: **http://localhost:5173**

---

## Шаг 6. Настроить подключение (Settings)

После запуска перейти на вкладку **Settings** (в боковом меню) и заполнить:

| Поле | Что вводить | Пример |
|---|---|---|
| **Путь к репозиторию** | Рабочая директория (заполнится автоматически при клонировании) | `/home/user/repos/gs-deploy` |
| **URL брокера** | Адрес seald-брокера | `https://seald.geekstudio.kg` |
| **URL GitLab** | Адрес GitLab-сервера | `https://gitlab.geekstudio.kg` |
| **Personal Access Token** | Токен GitLab с правом `read_api` | `glpat-xxxxxxxxxxxxxxxxxxxx` |
| **Транспорт** | Выбрать SSH (рекомендуется) или HTTPS + токен | SSH |

Нажать **Сохранить**.

> **Важно:** Personal Access Token нужен **всегда** — даже при выборе SSH-транспорта. Токен используется для получения списка репозиториев через GitLab API. Без токена вкладка «Репозитории» будет пустой. SSH влияет только на клонирование и push — git-операции пойдут по SSH, а API-запросы к GitLab — через токен.

### Как получить Personal Access Token

1. Открыть GitLab → **Profile (аватар) → Edit profile → Access Tokens**.
2. Нажать **Add new token**.
3. Имя — любое (например, `seald-interface`).
4. Scope — отметить **`read_api`**.
5. Нажать **Create personal access token**.
6. Скопировать токен (он показывается один раз) и вставить в поле **Personal Access Token** в Settings.

> Настройки хранятся в `~/.seald-interface/settings.json`.

---

## Шаг 7. Клонировать репозиторий (Repos)

1. Перейти на вкладку **Репозитории** в боковом меню.
2. Дождаться загрузки списка gs-deploy репозиториев из GitLab.
3. Найти нужный репозиторий и нажать **Клонировать**.
4. Дождаться завершения — появится метка «клонирован».
5. Нажать **Открыть** — перейдёт на страницу секретов, рабочая директория обновится автоматически.

> Репозитории клонируются в `~/.seald-interface/repos/{namespace}/{name}/`.

---

## Шаг 8. Загрузить секреты (Secrets)

1. Перейти на вкладку **Secrets**.
2. В выпадающем списке **Сервис** выбрать нужный сервис.
3. В выпадающем списке **Окружение** выбрать нужный env (dev, staging, prod и т.д.).
4. Нажать кнопку **Загрузить**.
5. Дождаться расшифровки — откроется таблица с ключами и значениями.

> SSH-агент должен быть активен для расшифровки (unseal).

---

## Шаг 9. Изменить секреты

В таблице секретов доступны следующие действия:

- **Показать/скрыть значение** — кнопка с иконкой глаза (или «Показать все» / «Скрыть все» вверху таблицы).
- **Изменить значение** — кликнуть на поле значения и ввести новое. Строка подсветится жёлтым с меткой «изменено».
- **Добавить новый секрет** — нажать **Добавить** вверху таблицы, ввести ключ (в верхнем регистре) и значение, нажать **Добавить**. Строка подсветится зелёным с меткой «новое».
- **Удалить секрет** — нажать иконку корзины. Строка подсветится красным с меткой «удалено». Можно восстановить кнопкой отмены.
- **Копировать значение** — кнопка копирования рядом с каждым ключом.

---

## Шаг 10. Сохранить изменения

1. Внизу экрана появится панель с количеством изменений (изменено / добавлено / удалено).
2. Нажать **Сохранить изменения** — запустится `sealdctl seal`, секреты будут зашифрованы.
3. Дождаться сообщения «Секреты сохранены».

---

## Шаг 11. Запушить в GitLab (Commit & Push)

После успешного сохранения появится панель с кнопкой **Commit & Push**:

1. Нажать **Commit & Push**.
2. Выполнится: `git add -A` → `git commit` → `git pull --rebase` → `git push`.
3. Дождаться сообщения об успехе.

---

## Дополнительные разделы

### Dashboard

Главная страница со статусом системы:
- Состояние брокера (online/offline).
- Версия sealdctl и результат `sealdctl doctor`.
- Количество доступных окружений.
- Кнопка **git pull** для обновления рабочей директории.

### Environments (Окружения)

Список всех окружений из репозитория с уровнями доступа.

### Tree (Структура)

Обзор структуры сервисов и имён ключей в репозитории.

### Verify (Проверка)

Запуск `sealdctl verify` для проверки целостности зашифрованных бандлов.

---

## Полный рабочий цикл (кратко)

```
Settings → Repos → Клонировать → Secrets → Выбрать сервис/env →

Загрузить → Изменить → Сохранить → Commit & Push
```
