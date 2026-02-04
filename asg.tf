#2. Application Load Balancer
resource "aws_lb" "app_lb" {
  name               = "my-app-lb"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = aws_subnet.public_subnet[*].id   #aws_subnet.public_subnet[*].id
  depends_on         = [aws_internet_gateway.igw_vpc]
  tags = {
    Name = "my_app-LB"
  }
}
#target group for alb
resource "aws_lb_target_group" "alb_target_group" {
  name = "alb-target-group"
  port = 80
  protocol = "HTTP"
  vpc_id = aws_vpc.custom_vpc.id
  target_type = "instance"  
  health_check {
  path = "/"
    }
  tags = {
    Name = "my_target_group"
  }
  
}
resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.app_lb.arn
  port = "80"
  protocol = "HTTP"
  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.alb_target_group.arn
  }
  tags = {
    Name = "my_alb_listener"
  }
}
#Launch template
resource "aws_launch_template" "web_launch_template" {
  name = "my_web_server-Lt"
  image_id = data.aws_ami.amazon_linux.id
  instance_type = var.instancetype
  network_interfaces {
    associate_public_ip_address = false
    security_groups = [aws_security_group.ec2_sg.id]
  }
  user_data = filebase64("userdata.sh")
tag_specifications {
  resource_type = "instance"
  tags = {
    Name = "asg_Instance"
    }
  }
}
resource "aws_autoscaling_group" "demo_asg" {
  name = "my_asg_demo"
  desired_capacity = var.asg_desired_capacity
  min_size = var.asg_min
  max_size = var.asg_max
  target_group_arns = [ aws_lb_target_group.alb_target_group.arn ]
  vpc_zone_identifier = aws_subnet.private_subnet[*].id
  launch_template {
    id = aws_launch_template.web_launch_template.id
    version = "$Latest"
  }
  health_check_type = "EC2"
   tag {
    key                 = "Name"
    value               = "autoscaling-instance"
    propagate_at_launch = true
  }
}
