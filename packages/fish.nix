{ fish }:

# fish 4.x makes --no-config imply private mode (no command history);
# drop that so the wrapper can keep passing --no-config while history works
fish.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./fish-no-private-mode-with-no-config.patch
  ];
})
