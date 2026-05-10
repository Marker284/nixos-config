# NixOS Config — Marker284

Конфигурация NixOS на флэйках для `smallmarkerthinkpad`.

## Структура

```
~/.nixos/
├── flake.nix                 # Точка входа флэйка (ветка nixos-unstable)
├── configuration.nix         # Основная конфигурация системы
├── flake.lock                # Зафиксированные версии зависимостей
├── .gitignore                # hardware-configuration.nix игнорируется (device-specific)
└── CLAUDE.md                 # Инструкции для Claude Code
```

`hardware-configuration.nix` не хранится в репозитории — он генерируется на каждом устройстве отдельно.

## Установка на новое устройство

### 1. Установи NixOS

Стандартная установка с сайта nixos.org.

### 2. Включи флэйки временно

```bash
nix-shell -p git
```

### 3. Клонируй конфиг

```bash
git clone https://github.com/Marker284/nixos-config ~/.nixos
```

### 4. Сгенерируй конфиг железа

```bash
sudo nixos-generate-config
# Файл появится в /etc/nixos/hardware-configuration.nix — он там и должен лежать
```

### 5. Добавь новый хост в flake.nix (если имя компьютера другое)

Открой `~/.nixos/flake.nix` и добавь новую запись:

```nix
nixosConfigurations.НОВОЕ_ИМЯ = nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  modules = [
    ./configuration.nix
    /etc/nixos/hardware-configuration.nix
  ];
};
```

### 6. Примени конфигурацию

```bash
nix-shell -p git --run "sudo nixos-rebuild switch --impure --flake ~/.nixos#ИМЯ_ХОСТА"
```

---

## Алиасы (после первого применения конфига)

| Алиас | Команда | Описание |
|-------|---------|----------|
| `nrs` | `sudo nixos-rebuild switch --impure --flake ~/.nixos#...` | Применить конфиг |
| `nrt` | `sudo nixos-rebuild test --impure --flake ~/.nixos#...` | Протестировать |
| `nrb` | `sudo nixos-rebuild boot --impure --flake ~/.nixos#...` | Применить при перезагрузке |
| `nfu` | `nix flake update + nixos-rebuild switch` | Обновить все пакеты |
| `f`   | `fastfetch` | Информация о системе |

## Важные детали

- Флэйк использует **nixos-unstable**
- `hardware-configuration.nix` подключается из `/etc/nixos/` через `--impure`
- git нужен для флэйков — установлен в `systemPackages`
- Для команд с `sudo` используй `nix-shell -p git --run "sudo -E ..."` если git не в PATH

## Что установлено

- **Рабочий стол:** GNOME + GDM
- **Браузеры:** Firefox, Google Chrome
- **Разработка:** VS Code + nixd LSP, Git, GitHub CLI
- **Игры:** Steam, Prism Launcher
- **Мессенджеры:** Telegram, Vesktop (Discord + Vencord)
- **Медиа:** VLC, Spotify
- **GNOME расширения:** Dash to Dock, Blur my Shell, GSConnect
- **Прочее:** Obsidian, RustDesk, Fastfetch
