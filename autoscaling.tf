# Adding Auto Scaling

# Launch Template
resource "aws_launch_template" "launch-template" {
  name                   = "wordpress-template"
  image_id               = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.aws_webserver_sg.id, aws_security_group.aws_ssh_sg.id]
  user_data              = base64encode(templatefile("${path.module}/userdata-asg.sh", {
    rds_endpoint = aws_db_instance.mysql.endpoint
    db_username1  = var.db_username1
    db_password1 = var.db_password1
    db_name1      = var.db_name1
    alb_dns_name = aws_lb.capstone_lb.dns_name}))
  key_name               = "vockey"
}

# Auto Scaling Group
resource "aws_autoscaling_group" "autoscaling-group" {
  depends_on       = [aws_nat_gateway.nat,aws_lb.capstone_lb,aws_lb_listener.capstone_listener]
  default_cooldown = 30
  launch_template {
    id      = aws_launch_template.launch-template.id
    version = "$Latest"
  }
  desired_capacity = 1 # 1 for testing
  min_size         = 1 # 1 for testing
  max_size         = 3 # 2 for testing

  target_group_arns   = [aws_lb_target_group.capstone_tg.arn]
  vpc_zone_identifier = [aws_subnet.private_subnet_1.id, aws_subnet.private_subnet_2.id]
  tag {
    key                 = "Name"
    value               = "AutoScale-Wordpress"
    propagate_at_launch = true
  }
}

# Scaling Policy
resource "aws_autoscaling_policy" "scale-out-policy" {
  name                      = "scale-out-policy"
  autoscaling_group_name    = aws_autoscaling_group.autoscaling-group.name
  policy_type               = "TargetTrackingScaling"
  estimated_instance_warmup = 30
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50.0 # 20 for testing
  }
}

# Group Attachment
resource "aws_autoscaling_attachment" "asg_attachment" {
  autoscaling_group_name = aws_autoscaling_group.autoscaling-group.id
  lb_target_group_arn    = aws_lb_target_group.capstone_tg.arn
}