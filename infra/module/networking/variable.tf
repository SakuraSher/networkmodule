variable "vpcname" {
    type = string
    default = "eks3tier"
  
}

variable "default_tags" {
    type = map(string)
    default = {
      name = "mainvpc",
      project = "demo"
    }
  
}

variable "env" {
    type = string
    default = "dev"
  
}

variable "cidr_block" {
    type = string
    default = "10.0.0.0/16"
  
}

variable "need_single_nat_gateway" {
    type = bool
    default = false
}

variable "neednatgateway" {
    type = bool
}

variable "private_subnet" {
   type = list(object({
    cidr = string
    availability_zone = string
    prefix = string
}))
  validation {
    condition = (
        var.need_single_nat_gateway ||
    length(var.public_subnet) == lenght(var.private_subnet))
    error_message = "When using multiple NAT Gateways, public and private subnet counts must be equal."
  }
  default = [ {
    cidr = "10.0.3.0/24"
    availability_zone = "ap-south-1a"
    prefix = "private"
  },
  {
    cidr = "10.0.4.0/24"
    availability_zone = "ap-south-1b"
    prefix = "private"
  }
   ]
  
}

variable "public_subnet" {
    type = list(object({
        cidr = string
        availability_zone = string
        prefix = string
    }))

    default = [ {
      cidr = "10.0.1.0/24"
      availability_zone = "ap-south-1a"
      prefix = "public"
    },
    {
      cidr = "10.0.2.0/24"
      availability_zone = "ap-south-1b"
      prefix = "public"
    }
     ]

  
}

variable "enable_dns_hostname" {
    type = bool
  
}

variable "enable_dns_support" {
  type = bool
}

