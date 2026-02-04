resource "aws_vpc" "custom_vpc" {
  cidr_block = var.custom_vpc_cidr
  enable_dns_hostnames = true   
  enable_dns_support = true
  tags = {
    Name ="my_vpc"
  }
}
resource "aws_subnet" "public_subnet" {
  vpc_id = aws_vpc.custom_vpc.id
  count = length(var.vpc_avaliablitiy_zones)
  cidr_block = cidrsubnet(aws_vpc.custom_vpc.cidr_block,8,count.index+1)
  availability_zone = element(var.vpc_avaliablitiy_zones,count.index)
  tags = {
    Name= "custom Vpc Public Subnet ${count.index+1}"
  }

}
resource "aws_subnet" "private_subnet" {
  vpc_id = aws_vpc.custom_vpc.id
  count = length(var.vpc_avaliablitiy_zones)
  #cidr_block = cidrsubnet(aws_vpc.custom_vpc.cidr_block,8,count.index+4)
  cidr_block = cidrsubnet(aws_vpc.custom_vpc.cidr_block,8,count.index+8)
  availability_zone = element(var.vpc_avaliablitiy_zones,count.index)
  tags = {
    Name = "custom vpc private subnet ${count.index+1}"
  }
}
resource "aws_internet_gateway" "igw_vpc" {
  vpc_id = aws_vpc.custom_vpc.id
  tags = {
    Name ="custom-Internet_gateway"
  }
}
resource "aws_route_table" "my_route_table_public_subnet" {
  vpc_id = aws_vpc.custom_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw_vpc.id
  }
  tags = {
    Name ="Public Subnet Route Table"
  }
}
resource "aws_route_table_association" "public_subnet_RTassociation" {
  route_table_id = aws_route_table.my_route_table_public_subnet.id
  count = length(var.vpc_avaliablitiy_zones)
  subnet_id = element(aws_subnet.public_subnet[*].id,count.index)
}

resource "aws_eip" "eip" {
  domain = "vpc"
  depends_on = [ aws_internet_gateway.igw_vpc ]
}

# nat gateway
resource "aws_nat_gateway" "my_nat_gateway" {
  allocation_id = aws_eip.eip.id
  subnet_id = element(aws_subnet.public_subnet[*].id,0)
  depends_on = [aws_internet_gateway.igw_vpc ]
  tags = {
    Name = "my_nat_gateway"
  }
}
#Route table for Private subnet
resource "aws_route_table" "my_route_table_private_subnet" {
  depends_on = [ aws_nat_gateway.my_nat_gateway ]
  vpc_id = aws_vpc.custom_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.my_nat_gateway.id
  }
   tags = {
    Name ="Private Subnet Route Table"
  } 
}
resource "aws_route_table_association" "private_subnet_RTassociation" {
  route_table_id = aws_route_table.my_route_table_private_subnet.id
  count = length(var.vpc_avaliablitiy_zones)
  subnet_id = element(aws_subnet.private_subnet[*].id , count.index)
}
