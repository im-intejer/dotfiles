lib: config:
{
  name,
  domain_name ? null,
  description,
  port ? null,
  upstream ? null,
  options ? { },
  imports ? [ ],
}:
body:
let
  domain_extension = if domain_name != null then domain_name else name;
in
{
  inherit imports;

  options.me.services.${name} = {
    enable = lib.mkEnableOption description;
  }
  // options;
  config = lib.mkIf config.me.services.${name}.enable (
    lib.mkMerge [
      (lib.optionalAttrs (port != null) {
        me.proxy.services.${domain_extension} = port;
      })
      (lib.optionalAttrs (upstream != null) { me.proxy.upstreamConfig.${name} = upstream; })
      body
    ]
  );
}
