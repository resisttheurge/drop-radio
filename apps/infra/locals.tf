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

  tlds      = [for tld in ["drop-radio.info", "dropradio.info", "drop-radio.org", "dropradio.org"] : "${local.env_domain_prefix}${tld}"]
  canon_tld = "${local.env_domain_prefix}drop-radio.info"

  stream_domains      = [for tld in local.tlds : "stream.${tld}"]
  canon_stream_domain = "stream.${local.canon_tld}"

  server_domains      = [for tld in local.tlds : "api.${tld}"]
  canon_server_domain = "api.${local.canon_tld}"

  ui_domains      = concat(local.tlds, [for tld in local.tlds : "ui.${tld}"])
  canon_ui_domain = local.canon_tld
}