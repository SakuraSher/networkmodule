resource "aws_vpc" "vpc"{
    tags = var.default_tags
    cidr_block = var.cidr_block
    enable_dns_hostnames = var.enable_dns_hostname
    enable_dns_support = var.enable_dns_support 
}

resource "aws_subnet" "private_subnet" {
    vpc_id = aws_vpc.vpc.id
    count = length(var.private_subnet)
    cidr_block = var.private_subnet[count.index].cidr
    availability_zone = var.private_subnet[count.index].availability_zone

    tags = {
      prefix = var.private_subnet[count.index].prefix
    }
  
}


resource "aws_eip" "eip" {
    count =  (var.neednatgateway ? (var.need_single_nat_gateway? 1:length(var.private_subnet)):0)
  
}

resource "aws_nat_gateway" "nat" {
    
   count = var.neednatgateway? var.need_single_nat_gateway? 1:length(var.private_subnet):0
   allocation_id = aws_eip.eip[count.index].id
   subnet_id = aws_subnet.public_subnet[count.index].id
}

resource "aws_route_table" "private" {
    vpc_id = aws_vpc.vpc.id
    
  
}

resource "aws_route_table_association" "private" {
    count = length(var.private_subnet)
    subnet_id = aws_subnet.private_subnet[count.index].id
    route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "public" {
    count = length(var.public_subnet)
    subnet_id = aws_subnet.public_subnet[count.index].id
    route_table_id = aws_route_table.publicrt.id
}

resource "aws_route" "privatert" {
    route_table_id = aws_route_table.private.id
    count = var.neednatgateway ? var.need_single_nat_gateway ? 1 : length(var.private_subnet):0
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat[count.index].id
  
}

resource "aws_subnet" "public_subnet" {
  vpc_id = aws_vpc.vpc.id
  count = length(var.public_subnet)
  cidr_block = var.public_subnet[count.index].cidr
  tags = {
    prefix = var.public_subnet[count.index].prefix
  }
}

resource "aws_route_table" "publicrt"{
    vpc_id = aws_vpc.vpc.id
   
}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.vpc.id
  
}

resource "aws_route" "publicrt" {
    count = length(var.public_subnet)
    route_table_id = aws_route_table.publicrt.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
   
  
}
