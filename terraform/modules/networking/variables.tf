variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "customer_name" {
  type = string
}

variable "azs" {
  type    = list(string)
  default = ["ap-south-1a", "ap-south-1b"]
}
