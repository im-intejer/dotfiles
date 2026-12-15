lib: config:
{
  name,
  domain_name ? null,
  description,
  upstream ? null,
  proxy ? true,
  options ? { },
  imports ? [ ],
}:
body:
let
  domain_extension = if domain_name != null then domain_name else name;
  port = config.me.ports.${name} or null;
in
assert lib.assertMsg (lib.isFunction body) ''
  mkService for "${name}" expects its body to be a function taking `port`, for example
    mkService { name = "${name}"; description = "..."; } (port: { ... })
  but it received a value of type "${builtins.typeOf body}". Wrap the body in `port:`, even if it does not use the port.
'';

{
  inherit imports;

  options.me.services.${name} = {
    enable = lib.mkEnableOption description;
  }
  // options;

  config = lib.mkIf config.me.services.${name}.enable (
    lib.mkMerge [
      (lib.mkIf (port != null && proxy) {
        me.proxy.services.${domain_extension} = port;
      })
      (lib.optionalAttrs (upstream != null && proxy) { me.proxy.upstreamConfig.${domain_extension} = upstream; })
      (body port)
    ]
  );
}
