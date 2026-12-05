# ==============================================================================
# Data sources
# Se usan para no dejar valores fijos en el código: la AMI y las zonas de
# disponibilidad se consultan en la cuenta al momento del plan.
# ==============================================================================

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
