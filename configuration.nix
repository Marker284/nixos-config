# Главный конфигурационный файл NixOS.
# Справка: man configuration.nix или команда 'nixos-help'.

{ config, pkgs, ... }:

{
  # ──────────────────────────────────────────────
  # Импорты
  # ──────────────────────────────────────────────
  imports = [];  # Железо подключается в flake.nix (device-specific)


  # ──────────────────────────────────────────────
  # Файл подкачки (Swap)
  # ──────────────────────────────────────────────
  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16 * 1024;  # 16 GiB
  }];


  # ──────────────────────────────────────────────
  # Псевдонимы командной оболочки
  # ──────────────────────────────────────────────
  environment.shellAliases = {
    nrs = "sudo nixos-rebuild switch --impure --flake ~/.nixos#smallmarkerthinkpad";                                          # Применить конфиг
    nrt = "sudo nixos-rebuild test   --impure --flake ~/.nixos#smallmarkerthinkpad";                                          # Протестировать конфиг
    nrb = "sudo nixos-rebuild boot   --impure --flake ~/.nixos#smallmarkerthinkpad";                                          # Применить при следующей загрузке
    nfu = "nix flake update --flake ~/.nixos && sudo nixos-rebuild switch --impure --flake ~/.nixos#smallmarkerthinkpad";     # Обновить все пакеты и применить
    f   = "fastfetch";                                                                                                # Системная информация
  };


  # ──────────────────────────────────────────────
  # Загрузчик
  # ──────────────────────────────────────────────
  boot.loader.systemd-boot.enable      = true;  # Использовать systemd-boot
  boot.loader.efi.canTouchEfiVariables = true;  # Разрешить запись EFI-переменных
  boot.kernelPackages                  = pkgs.linuxPackages_latest;  # Последнее ядро


  # ──────────────────────────────────────────────
  # Сеть
  # ──────────────────────────────────────────────
  networking.hostName              = "smallmarkerthinkpad";  # Имя компьютера в сети
  networking.networkmanager.enable = true;     # Управление сетью через NetworkManager

  # networking.wireless.enable = true;  # Wi-Fi через wpa_supplicant (альтернатива)
  # networking.proxy.default = "http://user:password@proxy:port/";  # Прокси


  # ──────────────────────────────────────────────
  # Время и локализация
  # ──────────────────────────────────────────────
  time.timeZone      = "Asia/Almaty";   # Часовой пояс
  i18n.defaultLocale = "en_US.UTF-8";  # Основной язык интерфейса

  i18n.extraLocaleSettings = {          # Региональные форматы (русская локаль)
    LC_ADDRESS        = "ru_RU.UTF-8";
    LC_IDENTIFICATION = "ru_RU.UTF-8";
    LC_MEASUREMENT    = "ru_RU.UTF-8";
    LC_MONETARY       = "ru_RU.UTF-8";
    LC_NAME           = "ru_RU.UTF-8";
    LC_NUMERIC        = "ru_RU.UTF-8";
    LC_PAPER          = "ru_RU.UTF-8";
    LC_TELEPHONE      = "ru_RU.UTF-8";
    LC_TIME           = "ru_RU.UTF-8";
  };


  # ──────────────────────────────────────────────
  # Рабочий стол (GNOME)
  # ──────────────────────────────────────────────
  services.xserver.enable                      = true;  # Включить X11
  services.xserver.displayManager.gdm.enable   = true;  # Экран входа GDM
  services.xserver.desktopManager.gnome.enable = true;  # Рабочий стол GNOME

  services.xserver.xkb = {  # Раскладка клавиатуры
    layout  = "us";
    variant = "";
  };


  # ──────────────────────────────────────────────
  # Звук (PipeWire)
  # ──────────────────────────────────────────────
  services.pulseaudio.enable = false;  # PulseAudio отключён — используем PipeWire
  security.rtkit.enable      = true;   # Приоритет реального времени для звука

  services.pipewire = {
    enable            = true;  # Основной звуковой сервер
    alsa.enable       = true;  # Поддержка ALSA
    alsa.support32Bit = true;  # Поддержка 32-битных приложений (Wine и др.)
    pulse.enable      = true;  # Совместимость с PulseAudio
    # jack.enable     = true;  # Поддержка JACK (для профессионального аудио)
  };


  # ──────────────────────────────────────────────
  # Печать
  # ──────────────────────────────────────────────
  services.printing.enable = true;  # Поддержка принтеров через CUPS


  # ──────────────────────────────────────────────
  # Пользователь
  # ──────────────────────────────────────────────
  users.users.mark = {
    isNormalUser = true;
    description  = "mark";
    extraGroups  = [ "networkmanager" "wheel" ];  # wheel — доступ к sudo
    shell        = pkgs.fish;                     # Оболочка по умолчанию: Fish
    packages     = with pkgs; [
      # Пользовательские пакеты (не системные):
      # thunderbird
    ];
  };


  # ──────────────────────────────────────────────
  # Программы
  # ──────────────────────────────────────────────
  programs.firefox.enable = true;  # Браузер Firefox
  programs.fish.enable    = true;  # Оболочка Fish (нужна для systemd-интеграции)
  programs.steam.enable   = true;  # Steam (включает 32-битные библиотеки и udev-правила)


  # ──────────────────────────────────────────────
  # Системные пакеты
  # ──────────────────────────────────────────────
  nixpkgs.config.allowUnfree = true;  # Разрешить несвободные пакеты

  environment.systemPackages = with pkgs; [
    google-chrome                  # Браузер Google Chrome
    vlc                            # Медиаплеер
    rustdesk-flutter               # Удалённый рабочий стол
    telegram-desktop               # Мессенджер Telegram
    spotify                        # Музыкальный стриминг
    obsidian                       # Заметки (Markdown)
    fastfetch                      # Системная информация в терминале
    chafa                          # Вывод изображений в терминале (для fastfetch)
    fish                           # Командная оболочка Fish
    kdePackages.kate               # Текстовый редактор Kate
    kdePackages.dolphin            # Файловый менеджер Dolphin
    gnomeExtensions.dash-to-dock    # Расширение GNOME: Dock-панель
    gnomeExtensions.blur-my-shell   # Расширение GNOME: размытие панели и дока
    gnomeExtensions.gsconnect       # KDE Connect для GNOME (синхронизация с телефоном)
    claude-code-bin                # Claude Code (AI-ассистент в терминале)
    vesktop                        # Discord + Vencord (модифицированный клиент)
    vscode                         # Редактор кода
    nixd                           # Языковой сервер для Nix (автодополнение, ошибки)
    prismlauncher                  # Лаунчер Minecraft (Prism Launcher)
    git                            # Система контроля версий (нужна для флэйков)
    gh                             # GitHub CLI (управление репозиториями)
    vencord
  ];


  # ──────────────────────────────────────────────
  # Дополнительные сервисы (отключены)
  # ──────────────────────────────────────────────
  # services.openssh.enable = true;       # SSH-сервер
  # programs.mtr.enable = true;           # Утилита трассировки сети
  # programs.gnupg.agent.enable = true;   # GPG-агент

  # networking.firewall.allowedTCPPorts = [ ... ];  # Открытые TCP-порты
  # networking.firewall.allowedUDPPorts = [ ... ];  # Открытые UDP-порты
  # networking.firewall.enable = false;             # Отключить файрвол


  # ──────────────────────────────────────────────
  # Nix: Флэйки и новые команды
  # ──────────────────────────────────────────────
  nix.settings.experimental-features = [ "nix-command" "flakes" ];


  # ──────────────────────────────────────────────
  # Версия состояния системы
  # ──────────────────────────────────────────────
  # Не меняй это значение после установки — оно отвечает за совместимость
  # статических данных (базы, пути файлов). Подробнее: man configuration.nix
  system.stateVersion = "25.11";
}
