resource "aws_cloudwatch_log_group" "frontend" {
  name              = "/ecs/${var.project_prefix}-frontend"
  retention_in_days = 7

  tags = {
    Name = "${var.project_prefix}-frontend-logs"
  }
}

resource "aws_cloudwatch_log_group" "backend" {
  name              = "/ecs/${var.project_prefix}-backend"
  retention_in_days = 7

  tags = {
    Name = "${var.project_prefix}-backend-logs"
  }
}

# TODO: Tambahkan ECS Service Auto Scaling untuk jalanhalus-backend-svc:
# 1. resource "aws_appautoscaling_target" "backend"
#    (min_capacity = 2, max_capacity = 4, service_namespace = "ecs",
#     scalable_dimension = "ecs:service:DesiredCount",
#     resource_id = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.backend.name}")
#
# 2. resource "aws_appautoscaling_policy" "backend_cpu"
#    (name = "${var.project_prefix}-backend-cpu-scaling",
#     policy_type = "TargetTrackingScaling", ECSServiceAverageCPUUtilization,
#     target_value = 70, scale_in_cooldown = 300, scale_out_cooldown = 300,
#     referensi resource_id, scalable_dimension, dan service_namespace dari aws_appautoscaling_target.backend)

# TODO: Tambahkan resource "aws_cloudwatch_metric_alarm" "alb_5xx":
# - alarm_name          = "${var.project_prefix}-alb-5xx-alarm"
# - namespace           = "AWS/ApplicationELB"
# - metric_name         = "HTTPCode_Target_5XX_Count"
# - statistic           = "Sum", period = 300, evaluation_periods = 1
# - comparison_operator = "GreaterThanOrEqualToThreshold", threshold = 5
# - treat_missing_data  = "notBreaching"
# - dimensions          = { LoadBalancer = aws_lb.main.arn_suffix }
# - tags                = { Name = "${var.project_prefix}-alb-5xx-alarm" }
