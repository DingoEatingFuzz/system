datacenter = "home"
data_dir = "/opt/nomad"

# plugin_dir is dynamic (nix things) and passed via systemd command

addresses = {
  http = "{{ GetInterfaceIP \"tailscale0\" }}"
  rpc = "{{ GetInterfaceIP \"tailscale0\" }}"
  serf = "{{ GetInterfaceIP \"tailscale0\" }}"
}

advertise = {
  http = "{{ GetInterfaceIP \"tailscale0\" }}"
  rpc = "{{ GetInterfaceIP \"tailscale0\" }}"
  serf = "{{ GetInterfaceIP \"tailscale0\" }}"
}

server {
  enabled = true
  bootstrap_expect = 1
}

client {
  enabled = true
  network_interface = "tailscale0"

  cni_path = "/opt/cni/bin"
  cni_config_dir = "/opt/cni/config"

  artifact {
    disable_filesystem_isolation = true
  }

  # When running nix jobs in isolated environments
  # we still need access to read/write from the store
  # Technically this means a jobs could blow away the store
  # if it wanted to be cheeky and nefarious, but it's good enough
  host_volume "nix" {
    path = "/nix"
    read_only = false
  }

  host_volume "dbus" {
    path = "/run/dbus"
    read_only = true
  }

  host_volume "immich" {
    path = "/mnt/photo"
    read_only = true
  }

  host_volume "immich_upload" {
    path = "/opt/immich/upload"
    read_only = false
  }

  host_volume "immich_cache" {
    path = "/opt/immich/cache"
    read_only = false
  }

  host_volume "immich_db" {
    path = "/opt/immich/postgres"
    read_only = false
  }

  host_volume "caddy_ts_data" {
    path = "/opt/caddy/data_ts"
    read_only = false
  }

  host_volume "caddy_lan_data" {
    path = "/opt/caddy/data_lan"
    read_only = false
  }

  host_volume "ts_state_immich" {
    path = "/opt/tailscale/state/immich"
    read_only = false
  }

  host_volume "ha_config" {
    path = "/opt/homeassistant/config"
    read_only = false
  }

  host_volume "zwave_store" {
    path = "/opt/zwave/store"
    read_only = false
  }

  host_network "eth" {
    interface = "enp129s0"
  }
}

# All cert files must first be pulled from 1password
tls {
  ca_file = "/nomad/nomad-agent-ca.pem"
  cert_file = "/nomad/global-server-nomad.pem"
  key_file = "/nomad/global-server-nomad-key.pem"

  verify_server_hostname = true
  verify_https_client = true
}

plugin "docker" {
  config {
    # All the defaults + net_raw + net_admin
    allow_caps = [
      "audit_write", "chown", "dac_override",
      "fowner", "fsetid", "kill",
      "mknod", "net_bind_service", "setfcap",
      "setgid", "setpcap", "setuid",
      "sys_chroot", "net_raw", "net_admin"
    ]
  }
}

plugin "nomad-driver-podman" {
  config {
    volumes {
      enabled = true
    }
  }
}

plugin "nomad-driver-virt" {
  config {
    emulator {
      uri      = "qemu:///system"
      user     = ""
      password = ""
    }
  }
}

plugin "nomad-driver-exec2" {
  config {
    unveil_paths = ["rwx:/nix/store", "rx:/run/current-system/sw/bin"]
    unveil_by_task = true
  }
}

plugin "raw_exec" {
  config {
    enabled = true
  }
}
