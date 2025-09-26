provider "aws" { region = var.region }

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "tf-pro-dashboard"
  dashboard_body = jsonencode({
    widgets = [{
      type = "metric", x = 0, y = 0, width = 12, height = 6,
      properties = { metrics = [["AWS/EC2","CPUUtilization","AutoScalingGroupName","*"]], period = 60, stat = "Average", region = var.region, title = "EC2 CPU" }
    }]
  })
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "ALB-HTTP-5xx-High"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_ELB_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Sum"
  threshold           = 5
}

variable "region" { type = string }
