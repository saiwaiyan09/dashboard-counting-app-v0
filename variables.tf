variable "region" {
  description = "The region where the resources are created."
  default     = "ap-southeast-1"
}

variable "prefix" {
  description = "This prefix will be included in the name of most resources."
}

variable "address_space" {
  description = "The address space that is used by the virtual network. You can supply more than one address space. Changing this forces a new resource to be created."
  default     = "192.168.0.0/24"
}

variable "environment" {
  default     = "Production"
  description = "target environment"
}

variable "subnet_public" {
  description = "The address prefix to use for the subnet."
  default     = "192.168.0.0/26"
}

variable "subnet_private" {
  description = "The address prefix to use for the subnet."
  default     = "192.168.0.64/26"
}

variable "instance_type" {
  description = "Specifies the AWS instance type."
  default     = "t2.micro"
}

#ssh Key
variable "key_name" {
  type        = string
  description = "description"
  default     = "dashboard-counting-key-pair"
}

variable "filepath" {
  type        = string
  description = "description"
  default     = "/home/sai-wai-yan/.ssh/dashboard-counting-key-pair.pem"
}

variable "dashboard_port" {
  description = "Port for Dashboard service"
  type        = number
  default     = 9002
}

variable "counting_port" {
  description = "Port for Counting service"
  type        = number
  default     = 9003
}