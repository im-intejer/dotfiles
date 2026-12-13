lib: config:
{
  name,
  description,
  port ? null,
  upstream ? null,
  options ? { },
}:
body: {
  options.me.services.${name} = {
    enable = lib.mkEnableOption description;
  }
  // options;
  config = lib.mkIf config.me.services.${name}.enable (
    lib.mkMerge [
      (lib.optionalAttrs (port != null) { me.proxy.services.${name} = port; })
      (lib.optionalAttrs (upstream != null) { me.proxy.upstreamConfig.${name} = upstream; })
      body
    ]
  );
}
