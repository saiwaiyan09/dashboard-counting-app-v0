resource "aws_instance" "dashboard_instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.dashboard_counting_key_pair.key_name
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.sg-dashboard.id]
  depends_on                  = [aws_instance.counting_instance]

  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Ubuntu uses apt
    apt-get update -y
    apt-get install -y unzip curl

    # Download Dashboard binary
    curl -L https://github.com/hashicorp/demo-consul-101/releases/download/v0.0.5/dashboard-service_linux_amd64.zip \
      -o /tmp/dashboard.zip
    cd /tmp && unzip -o dashboard.zip
    mv /tmp/dashboard-service_linux_amd64 /usr/local/bin/dashboard-service
    chmod +x /usr/local/bin/dashboard-service

    # Create systemd service
    cat <<'SERVICE' > /etc/systemd/system/dashboard.service
    [Unit]
    Description=Dashboard Service
    After=network.target

    [Service]
    Environment="PORT=${var.dashboard_port}"
    Environment="COUNTING_SERVICE_URL=http://${aws_instance.counting_instance.private_ip}:${var.counting_port}"
    ExecStart=/usr/local/bin/dashboard-service
    Restart=always
    RestartSec=5

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable --now dashboard

    # Copy private key so Dashboard EC2 can SSH into Counting EC2
    mkdir -p /home/ubuntu/.ssh
    echo "${tls_private_key.dashboard_counting_key.private_key_pem}" \
      > /home/ubuntu/.ssh/counting-access-key.pem
    chmod 600 /home/ubuntu/.ssh/counting-access-key.pem
    chown ubuntu:ubuntu /home/ubuntu/.ssh/counting-access-key.pem
  EOF

  tags = {
    Name = "${var.prefix}-dashboard-instance"
  }
}

resource "aws_instance" "counting_instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.dashboard_counting_key_pair.key_name
  associate_public_ip_address = false
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.sg-counting.id]

  user_data = <<-EOF
    #!/bin/bash
    set -e

    apt-get update -y
    apt-get install -y curl unzip

    # Download Counting binary
    curl -L https://github.com/hashicorp/demo-consul-101/releases/download/v0.0.5/counting-service_linux_amd64.zip \
      -o /tmp/counting.zip
    cd /tmp && unzip -o counting.zip
    mv /tmp/counting-service_linux_amd64 /usr/local/bin/counting-service
    chmod +x /usr/local/bin/counting-service

    # Create systemd service
    cat <<'SERVICE' > /etc/systemd/system/counting.service
    [Unit]
    Description=Counting Service
    After=network.target

    [Service]
    Environment="PORT=${var.counting_port}"
    ExecStart=/usr/local/bin/counting-service
    Restart=always
    RestartSec=5

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl daemon-reload
    systemctl enable --now counting
  EOF

  tags = {
    Name = "${var.prefix}-counting-instance"
  }
}
