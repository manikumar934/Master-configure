resource "aws_instance" "master" {
  ami                         = data.aws_ami.ubuntu_2404.id
  instance_type               = var.master_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.master.id]
  key_name                    = data.aws_key_pair.selected.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.master_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = "jenkins-master", Role = "jenkins-controller" }
}

resource "aws_instance" "build_agent" {
  ami                         = data.aws_ami.ubuntu_2404.id
  instance_type               = var.build_agent_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.build_agent.id]
  key_name                    = data.aws_key_pair.selected.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.build_agent_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = "jenkins-build-agent", Role = "jenkins-build-agent" }
}

resource "aws_instance" "deploy_agent" {
  ami                         = data.aws_ami.ubuntu_2404.id
  instance_type               = var.deploy_agent_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.deploy_agent.id]
  key_name                    = data.aws_key_pair.selected.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.deploy_agent_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = "jenkins-deploy-agent", Role = "jenkins-deploy-agent" }
}
