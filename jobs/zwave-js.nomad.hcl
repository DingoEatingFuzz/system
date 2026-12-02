job "zwave-js" {
  datacenters = ["home"]
  type = "service"

  constraint {
    attribute = "${node.unique.name}"
    operator = "="
    value = "olares"
  }

  group "zwave" {
    restart { attempts = 0 }
    reschedule { attempts = 0 }
  }

  volume "nix" {
    type = "host"
    source = "nix"
  }

  volume "store" {
    type = "host"
    source = "zwave_store"
  }

  task "zwave" {
    driver = "exec"

    config {
      command = "nix"
      args = ["run", "nixpkgs#zwave-js-ui"]
    }

    env {
      STORE_DIR = "/opt/store"
    }

    volume_mount {
      volume = "nix"
      destination = "/nix"
    }

    volume_mount {
      volume = "store"
      destination = "/opt/store"
    }
  }
}
