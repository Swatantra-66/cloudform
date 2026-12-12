resource "aws_security_group" "app" {
  name        = "${var.name_prefix}-app-sg"
  description = "Allow HTTP traffic only from the ALB"
  vpc_id      = var.vpc_id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}-app-sg"
    Tier = "Application"
  }
}

resource "aws_launch_template" "app" {
  name_prefix   = "${var.name_prefix}-app-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.app.id]

  monitoring {
    enabled = var.enable_monitoring
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              cat <<'HTML' > /var/www/html/index.html
              <!DOCTYPE html>
              <html lang="en">
              <head>
                <meta charset="UTF-8" />
                <meta name="viewport" content="width=device-width, initial-scale=1.0" />
                <title>CloudForm | Three-Tier Architecture</title>
                <style>
                  * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; }
                  body { background: #ffffff; color: #16191f; line-height: 1.5; }
                  header { border-bottom: 1px solid #eaeded; padding: 14px 32px; display: flex; justify-content: space-between; align-items: center; background: #ffffff; }
                  .logos { display: flex; align-items: center; gap: 10px; }
                  .cross { color: #879596; font-size: 14px; font-weight: 600; }
                  .env-pill { background: #16191f; color: #ffffff; font-size: 12px; font-weight: 600; padding: 5px 12px; border-radius: 4px; }
                  main { max-width: 960px; margin: 40px auto; padding: 0 24px; }
                  h1 { font-size: 26px; font-weight: 700; margin-bottom: 6px; color: #16191f; }
                  .subtitle { color: #545b64; font-size: 15px; margin-bottom: 28px; }
                  table { width: 100%; border-collapse: collapse; border: 1px solid #d5dbdb; border-radius: 4px; overflow: hidden; }
                  thead th { background: #16191f; color: #ffffff; text-align: left; padding: 14px 18px; font-size: 13px; font-weight: 600; }
                  tbody tr { border-bottom: 1px solid #eaeded; }
                  tbody tr:nth-child(even) { background: #f7f7f5; }
                  tbody td { padding: 16px 18px; font-size: 14px; color: #16191f; vertical-align: top; }
                  .tier-name { font-weight: 600; }
                  .check { color: #1d8102; font-weight: 600; }
                  .meta { margin-top: 20px; font-size: 13px; color: #545b64; display: flex; justify-content: space-between; }
                </style>
              </head>
              <body>
                <header>
                  <div class="logos">
                    <svg height="24" viewBox="0 0 60 36" xmlns="http://www.w3.org/2000/svg" aria-label="AWS">
                      <text x="2" y="21" font-family="Arial, sans-serif" font-weight="800" font-size="22" fill="#16191f">aws</text>
                      <path d="M4 26 Q28 36 52 25" stroke="#ff9900" stroke-width="2.8" fill="none" stroke-linecap="round"/>
                      <path d="M48 22 L54 25 L50 30" stroke="#ff9900" stroke-width="2.5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
                    </svg>
                    <span class="cross">&times;</span>
                    <svg height="24" viewBox="0 0 36 40" xmlns="http://www.w3.org/2000/svg" aria-label="Terraform">
                      <polygon points="12,2 23,8.5 23,21 12,14.5" fill="#7b42bc"/>
                      <polygon points="25,9.5 36,3 36,15.5 25,22" fill="#5c4ee5"/>
                      <polygon points="12,17 23,23.5 23,36 12,29.5" fill="#7b42bc"/>
                      <polygon points="0,0 10.5,6 10.5,18.5 0,12.5" fill="#7b42bc"/>
                    </svg>
                  </div>
                  <div class="env-pill">CloudForm</div>
                </header>
                <main>
                  <h1>Modular Terraform Three-Tier Stack</h1>
                  <p class="subtitle">Provisioned with Terraform workspaces and S3 remote state locking in ap-south-1.</p>
                  <table>
                    <thead>
                      <tr>
                        <th>Tier</th>
                        <th>AWS Service</th>
                        <th>Network Placement</th>
                        <th>Status</th>
                      </tr>
                    </thead>
                    <tbody>
                      <tr>
                        <td class="tier-name">Tier 1: Presentation</td>
                        <td>Application Load Balancer (HTTP :80)</td>
                        <td>Public Subnets (2 AZs)</td>
                        <td class="check">&#10003; Active</td>
                      </tr>
                      <tr>
                        <td class="tier-name">Tier 2: Application</td>
                        <td>Auto Scaling Group (Amazon Linux 2023)</td>
                        <td>Private App Subnets</td>
                        <td class="check">&#10003; Healthy</td>
                      </tr>
                      <tr>
                        <td class="tier-name">Tier 3: Database</td>
                        <td>Amazon RDS PostgreSQL 15 (Encrypted)</td>
                        <td>Private DB Subnets (Isolated)</td>
                        <td class="check">&#10003; Isolated</td>
                      </tr>
                      <tr>
                        <td class="tier-name">State Management</td>
                        <td>Amazon S3 Remote Backend (use_lockfile)</td>
                        <td>ap-south-1</td>
                        <td class="check">&#10003; Enabled</td>
                      </tr>
                    </tbody>
                  </table>
                  <div class="meta">
                    <span>Managed by Terraform</span>
                    <span>Environment: ${var.name_prefix}</span>
                  </div>
                </main>
              </body>
              </html>
              HTML
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.name_prefix}-app-instance"
      Tier = "Application"
    }
  }
}

resource "aws_autoscaling_group" "app" {
  name                = "${var.name_prefix}-app-asg"
  vpc_zone_identifier = var.private_app_subnet_ids
  target_group_arns   = [var.target_group_arn]
  health_check_type   = "ELB"
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.name_prefix}-app-asg"
    propagate_at_launch = true
  }
}
