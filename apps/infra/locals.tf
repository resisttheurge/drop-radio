locals {
  traefik_version  = "3.8.3"
  mediamtx_version = "1.22.1"
  caddy_version    = "2.11.9-alpine"

  env               = terraform.workspace == "default" ? "dev" : terraform.workspace
  is_live           = terraform.workspace == "live"
  env_prefix        = local.is_live ? "" : "${local.env}-"
  env_domain_prefix = local.is_live ? "" : "${local.env}."

  proxy_web_port = 80
  proxy_api_port = 8080

  stream_api_port  = 9997
  stream_hls_port  = 8888
  stream_rtmp_port = 1935

  server_api_port = 8081

  ui_web_port = 8082

  ui_dist_folder = "${path.module}/../ui/dist"

  tlds = ["drop-radio.info", "dropradio.info", "dropradio.org"]
  dns_zones = [for tld in local.tlds : replace(tld, ".", "-")]

  env_tlds  = [for tld in local.tlds : "${local.env_domain_prefix}${tld}"]
  canon_tld = "${local.env_domain_prefix}drop-radio.info"

  stream_domain_prefix = "stream."
  stream_domains      = [for tld in local.env_tlds : "${local.stream_domain_prefix}${tld}"]
  canon_stream_domain = "${local.stream_domain_prefix}${local.canon_tld}"

  server_domain_prefix = "api."
  server_domains      = [for tld in local.env_tlds : "${local.server_domain_prefix}${tld}"]
  canon_server_domain = "${local.server_domain_prefix}${local.canon_tld}"

  ui_domain_prefix = "ui."
  ui_domains      = concat(local.env_tlds, [for tld in local.env_tlds : "${local.ui_domain_prefix}${tld}"])
  canon_ui_domain = local.canon_tld
}