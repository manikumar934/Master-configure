resource "aws_security_group" "master" {
  name        = "${var.project_name}-master-sg"
  description = "Jenkins master SSH and UI restricted to administrator IP"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description = "Administrator SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "Jenkins UI from administrator IP"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "Outbound internet and VPC traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-master-sg" }
}

resource "aws_security_group" "build_agent" {
  name        = "${var.project_name}-build-agent-sg"
  description = "Build agent SSH accessible only from Jenkins master security group"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description     = "SSH from Jenkins master"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.master.id]
  }

  egress {
    description = "Outbound internet and VPC traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-build-agent-sg" }
}

resource "aws_security_group" "deploy_agent" {
  name        = "${var.project_name}-deploy-agent-sg"
  description = "Deploy agent SSH accessible only from Jenkins master security group"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description     = "SSH from Jenkins master"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.master.id]
  }

  egress {
    description = "Outbound internet and VPC traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-deploy-agent-sg" }
}
