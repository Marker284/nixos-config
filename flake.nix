{
  description = "Конфигурация NixOS для smallmarkerthinkpad";

  # ──────────────────────────────────────────────
  # Входные зависимости (sources)
  # ──────────────────────────────────────────────
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";  # Стабильная ветка NixOS 25.11
  };

  # ──────────────────────────────────────────────
  # Выходные данные флэйка
  # ──────────────────────────────────────────────
  outputs = { self, nixpkgs }: {

    nixosConfigurations.smallmarkerthinkpad = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix  # Основная конфигурация системы
      ];
    };

  };
}
