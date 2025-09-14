variable "region" { type = string, default = "ap-south-1" }
variable "tfstate_bucket" { type = string }
variable "tfstate_lock_table" { type = string }
variable "db_user" { type = string }
variable "db_password" { type = string, sensitive = true }
variable "instance_type" { type = string, default = "t3.medium" }
