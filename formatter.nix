{
  treefmt,
  writeShellApplication,
  deadnix,
  mdformat,
  nixfmt,
  statix,
}:
let
  # statix takes a single target per run, and `statix fix` exits 0 while
  # leaving the lints it cannot fix, which only `statix check` reports.
  treefmt-statix = writeShellApplication {
    name = "treefmt-statix";
    runtimeInputs = [ statix ];
    text = ''
      status=0
      for file in "$@"; do
        statix fix -- "$file"
        statix check -- "$file" || status=1
      done
      exit "$status"
    '';
  };
in
treefmt.withConfig {
  runtimeInputs = [
    deadnix
    mdformat
    nixfmt
    treefmt-statix
  ];
  settings = {
    tree-root-file = "flake.nix";
    on-unmatched = "info";
    formatter = {
      deadnix = {
        command = "deadnix";
        options = [ "--edit" ];
        includes = [ "*.nix" ];
      };
      statix = {
        command = "treefmt-statix";
        includes = [ "*.nix" ];
      };
      # Runs after the linters, so that their edits get formatted too.
      nixfmt = {
        command = "nixfmt";
        includes = [ "*.nix" ];
        priority = 1;
      };
      mdformat = {
        command = "mdformat";
        includes = [ "*.md" ];
      };
    };
  };
}
