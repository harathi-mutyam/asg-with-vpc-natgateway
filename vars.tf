variable "region" {
  default = "us-east-1"
}
variable "custom_vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "vpc_avaliablitiy_zones" {
    type = list(string)
    default = [ "us-east-1a","us-east-1b","us-east-1c" ]
}
variable "instancetype" {
    default = "t2.micro"
}
variable "asg_desired_capacity" {
    default = 2
}
variable "asg_min" {
    default = 1
}
variable "asg_max" {
    default = 3
}
