locals {
  name       = "intern-task-app"
  tags       = merge({ Name = local.name }, var.tags)
  app_source = "${path.module}/../../intern-task-app"
  dockerfile = file("${local.app_source}/Dockerfile")
  app_port   = tonumber(regex("(?m)^EXPOSE[ \\t]+([0-9]+)", local.dockerfile)[0])

  cloud_config = {
    package_update = true
    packages       = ["docker.io", "ufw"]

    users = [
      merge(
        {
          name        = var.admin_user
          shell       = "/bin/bash"
          sudo        = "ALL=(ALL) NOPASSWD:ALL"
          lock_passwd = true
        },
        var.ssh_public_key == null ? {} : { ssh_authorized_keys = [var.ssh_public_key] }
      )
    ]

    write_files = [
      {
        path        = "/opt/intern-task-app/Dockerfile"
        permissions = "0644"
        content     = local.dockerfile
      },
      {
        path        = "/opt/intern-task-app/app/app.py"
        permissions = "0644"
        content     = file("${local.app_source}/app/app.py")
      },
      {
        path        = "/etc/systemd/system/intern-task-app.service"
        permissions = "0644"
        content     = file("${path.module}/files/intern-task-app.service")
      },
      {
        path        = "/usr/local/sbin/bootstrap-intern-task-app"
        permissions = "0755"
        content = templatefile("${path.module}/files/bootstrap.sh.tftpl", {
          app_port = local.app_port
          ssh_cidr = var.ssh_cidr
        })
      }
    ]

    runcmd = [["/usr/local/sbin/bootstrap-intern-task-app"]]
  }
}

resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = true
  user_data                   = "#cloud-config\n${yamlencode(local.cloud_config)}"
  tags                        = local.tags

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  lifecycle {
    ignore_changes = [user_data]
  }

  depends_on = [
    aws_route.internet,
    aws_route_table_association.public,
    aws_vpc_security_group_egress_rule.all,
  ]
}
