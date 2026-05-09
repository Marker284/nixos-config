{
  description = "Конфигурация NixOS для smallmarkerthinkpad";

  # ──────────────────────────────────────────────
  # Входные зависимости (sources)
  # ──────────────────────────────────────────────
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";  # Ветка nixos-unstable (текущая)
  };

  # ──────────────────────────────────────────────
  # Выходные данные флэйка
  # ──────────────────────────────────────────────
  outputs = { self, nixpkgs }: {

    nixosConfigurations.smallmarkerthinkpad = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix                    # Основная конфигурация системы
        /etc/nixos/hardware-configuration.nix  # Железо (генерируется на каждом устройстве)
      ];
    };

  };
}
