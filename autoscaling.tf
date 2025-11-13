# ============================================
# LAUNCH TEMPLATE
# ============================================

resource "aws_launch_template" "application" {
  name_prefix   = "${var.vpc_name}-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.application.id]
    delete_on_termination       = true
  }

  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      encrypted             = true
      kms_key_id            = aws_kms_key.ebs.arn
      volume_size           = 25
      volume_type           = "gp2"
      delete_on_termination = true
    }
  }

  key_name = var.key_name != "" ? var.key_name : null

  user_data = base64encode(
    templatefile("${path.module}/user_data.sh", {
      db_host                       = aws_db_instance.main.address
      db_port                       = "5432"
      db_name                       = var.db_name
      db_user                       = var.db_user
      aws_region                    = var.aws_region
      s3_bucket_name                = aws_s3_bucket.image_storage.id
      from_email_address            = var.from_email_address
      sns_topic_arn                 = aws_sns_topic.user_verification.arn
      secrets_manager_db_secret_arn = aws_secretsmanager_secret.db_password.arn

      # REMOVED: secrets_manager_db_secret_arn
    })
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.vpc_name}-web-app-instance"
    }
  }

  depends_on = [
    aws_db_instance.main,
    aws_s3_bucket.image_storage
  ]
}

# ============================================
# AUTO SCALING GROUP
# ============================================

resource "aws_autoscaling_group" "application" {
  name                      = "${var.vpc_name}-asg"
  vpc_zone_identifier       = aws_subnet.public[*].id
  target_group_arns         = [aws_lb_target_group.application.arn]
  health_check_type         = "ELB"
  health_check_grace_period = var.asg_health_check_grace_period

  min_size         = var.asg_min_size
  max_size         = var.asg_max_size
  desired_capacity = var.asg_desired_capacity

  launch_template {
    id      = aws_launch_template.application.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.vpc_name}-asg-instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = var.environment
    propagate_at_launch = true
  }

  depends_on = [
    aws_lb.application,
    aws_lb_target_group.application
  ]
}

# ============================================
# AUTO SCALING POLICIES
# ============================================

# Scale Up Policy
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "${var.vpc_name}-scale-up"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 60
  autoscaling_group_name = aws_autoscaling_group.application.name
}

# Scale Down Policy
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "${var.vpc_name}-scale-down"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 60
  autoscaling_group_name = aws_autoscaling_group.application.name
}

# ============================================
# CLOUDWATCH ALARMS
# ============================================

# CloudWatch Alarm - High CPU (Scale Up)
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.vpc_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = var.scale_up_threshold
  alarm_description   = "This metric monitors high CPU utilization"
  alarm_actions       = [aws_autoscaling_policy.scale_up.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.application.name
  }
}

# CloudWatch Alarm - Low CPU (Scale Down)
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.vpc_name}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = var.scale_down_threshold
  alarm_description   = "This metric monitors low CPU utilization"
  alarm_actions       = [aws_autoscaling_policy.scale_down.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.application.name
  }
}
