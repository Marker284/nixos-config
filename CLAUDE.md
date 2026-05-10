# NixOS Config — Claude Code Instructions

## Что это

NixOS конфигурация на флэйках. Основной хост: `smallmarkerthinkpad`.

## Ключевые факты

- Флэйк: `~/.nixos/` (или `/home/mark/.nixos/`)
- Ветка nixpkgs: `nixos-unstable`
- `hardware-configuration.nix` лежит в `/etc/nixos/` и НЕ отслеживается git — поэтому везде нужен флаг `--impure`
- Конфиг железа подключается прямо в `flake.nix`, а не в `configuration.nix`

## Как применять конфиг

```bash
nix-shell -p git --run "echo 'ПАРОЛЬ' | sudo -SE nixos-rebuild switch --impure --flake ~/.nixos#smallmarkerthinkpad 2>&1"
```

> `nix-shell -p git` нужен потому что git может не быть в PATH при sudo.  
> `-SE` — передаёт окружение (включая PATH с git) в sudo.

## Как редактировать конфиг

Файлы в `~/.nixos/` редактируются напрямую (права есть без sudo).  
После редактирования — коммит и rebuild:

```bash
cd ~/.nixos && nix-shell -p git --run "git add -A && git commit -m 'описание'"
nix-shell -p git --run "echo 'ПАРОЛЬ' | sudo -SE nixos-rebuild switch --impure --flake ~/.nixos#smallmarkerthinkpad 2>&1"
```

## Запись файлов с sudo

Если нужно записать в `/etc/nixos/` — использовать временный файл:

```bash
# Записать во временный файл, потом скопировать через sudo
cat > /tmp/myfile && echo 'ПАРОЛЬ' | sudo -S cp /tmp/myfile /etc/nixos/myfile
```

## Добавление нового хоста

В `flake.nix` добавить новую запись в `nixosConfigurations`:

```nix
nixosConfigurations.НОВОЕ_ИМЯ = nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  modules = [
    ./configuration.nix
    /etc/nixos/hardware-configuration.nix
  ];
};
```

Затем на новом устройстве:
```bash
sudo nixos-generate-config  # генерирует /etc/nixos/hardware-configuration.nix
sudo nixos-rebuild switch --impure --flake ~/.nixos#НОВОЕ_ИМЯ
```

## Структура файлов

```
flake.nix          — inputs (nixpkgs) и nixosConfigurations
configuration.nix  — всё остальное: пакеты, сервисы, пользователь, алиасы
```

## Предупреждения которые можно игнорировать

- `warning: Git tree is dirty` — норма, т.к. hardware-configuration.nix в .gitignore
- `warning: $HOME is not owned by you` — норма при sudo -SE

## Предупреждения которые нужно исправить

- `'claude-code-bin' has been merged into 'claude-code'` — заменить пакет
- `services.xserver.desktopManager.gnome.enable has been renamed` — обновить опцию
- `services.xserver.displayManager.gdm.enable has been renamed` — обновить опцию
