{ lib }:
rec {
  flatten =
    tags: if builtins.isList tags then tags else lib.unique (lib.concatMap lib.toList (lib.attrValues tags));

  # spec = null is the base system
  resolve =
    meta: spec:
    let
      base = flatten (meta.tags or [ ]);
      s = (meta.specialisations or { }).${spec} or { };
    in
    if spec == null then
      base
    else
      lib.unique (lib.subtractLists (s.remove or [ ]) base ++ (s.add or [ ]));
}
